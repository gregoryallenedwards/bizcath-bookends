// Copyright the BizCath contributors.
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/device_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/steady_repository.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/steady.dart';
import '../../domain/rules/breathing.dart';

/// A guided breath (screen G), for a length of time or one single breath.
class BreatheViewModel extends ChangeNotifier {
  BreatheViewModel({
    required this._clock,
    required this._settings,
    required this._device,
    this._steady,
    this.length,
    this.pattern = BreathPattern.even,
  }) : _startedAt = _clock.now(),
       _resumedAt = _clock.systemNow() {
    _phase = moment.phase;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => tick());
  }

  final ClockRepository _clock;
  final SettingsRepository _settings;
  final DeviceRepository _device;

  /// Given when the session should be kept for the day's record.
  final SteadyRepository? _steady;

  /// Null means one breath.
  final Duration? length;
  BreathPattern pattern;

  final DateTime _startedAt;
  DateTime? _resumedAt;
  Duration _before = Duration.zero;
  Duration _patternStart = Duration.zero;
  late BreathPhase _phase;
  late final Timer _timer;
  bool _recorded = false;
  bool _finished = false;

  Duration get total => length ?? pattern.cycle;

  /// Time breathed, not counting pauses.
  Duration get elapsed {
    final resumed = _resumedAt;
    final running = resumed == null
        ? Duration.zero
        : _clock.systemNow().difference(resumed);
    final sum = _before + running;
    return sum > total ? total : sum;
  }

  Duration get left => total - elapsed;
  bool get paused => _resumedAt == null && !_finished;
  bool get finished => _finished;
  BreathMoment get moment => breathAt(pattern, elapsed - _patternStart);
  bool get haptics => _settings.current.haptics;
  ReducedMotion get reducedMotion => _settings.current.reducedMotion;

  @visibleForTesting
  void tick() {
    if (_finished || _resumedAt == null) return;
    if (elapsed >= total) {
      _finished = true;
      _timer.cancel();
      _record(completed: true);
    } else if (moment.phase != _phase) {
      _phase = moment.phase;
      if (haptics) _device.gentleTap();
    }
    notifyListeners();
  }

  /// Starts the new pattern from the in-breath; the time left carries on.
  void setPattern(BreathPattern value) {
    pattern = value;
    _patternStart = elapsed;
    _phase = moment.phase;
    notifyListeners();
  }

  void togglePause() {
    if (_finished) return;
    if (_resumedAt == null) {
      _resumedAt = _clock.systemNow();
    } else {
      _before = elapsed;
      _resumedAt = null;
    }
    notifyListeners();
  }

  Future<void> setHaptics(bool on) async {
    await _settings.save(_settings.current.copyWith(haptics: on));
    notifyListeners();
  }

  /// Ends the session. Stopping early is simply recorded as not completed.
  void stop() {
    _timer.cancel();
    _record(completed: _finished);
  }

  void _record({required bool completed}) {
    if (_recorded) return;
    _recorded = true;
    _steady?.add(
      SteadySession(
        kind: SteadyKind.breathe,
        lengthMinutes: total.inMinutes,
        startedAt: _startedAt,
        completed: completed,
      ),
    );
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
