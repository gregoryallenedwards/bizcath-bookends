// Copyright the BizCath contributors.
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/device_repository.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/steady_repository.dart';
import '../../domain/models/steady.dart';
import 'breathe_view_model.dart';

enum FocusStage { setUp, running, breather, done }

/// Screen F4. Time left comes from the clock, so it stays right while the app
/// is in the background.
class FocusViewModel extends ChangeNotifier {
  FocusViewModel({
    required this._clock,
    required this._days,
    required this._settings,
    required this._steady,
    required this._device,
    required this._reminders,
    required this._createBreath,
  }) {
    workingOn = _days.dayFor(dayDateOf(_clock.now()))?.morning?.goal ?? '';
  }

  final ClockRepository _clock;
  final DayRepository _days;
  final SettingsRepository _settings;
  final SteadyRepository _steady;
  final DeviceRepository _device;
  final ReminderRepository _reminders;
  final BreatheViewModel Function(Duration length) _createBreath;

  late String workingOn;
  int _minutes = 25;
  FocusStage _stage = FocusStage.setUp;
  DateTime? _startedAt;
  DateTime? _endsAt;
  Duration? _pausedWith;
  Timer? _timer;
  BreatheViewModel? _breath;

  int get minutes => _minutes;
  FocusStage get stage => _stage;
  bool get paused => _pausedWith != null;
  bool get backgroundSound => _settings.current.backgroundSound;
  BreatheViewModel? get breath => _breath;

  Duration get total => Duration(minutes: _minutes);

  Duration get left {
    final held = _pausedWith;
    if (held != null) return held;
    final end = _endsAt;
    if (end == null) return total;
    final left = end.difference(_clock.systemNow());
    return left.isNegative ? Duration.zero : left;
  }

  double get progress => 1 - left.inMilliseconds / total.inMilliseconds;

  void setMinutes(int minutes) {
    _minutes = minutes;
    notifyListeners();
  }

  Future<void> setBackgroundSound(bool on) async {
    await _settings.save(_settings.current.copyWith(backgroundSound: on));
    notifyListeners();
  }

  void start() {
    _startedAt = _clock.now();
    _endsAt = _clock.systemNow().add(total);
    _stage = FocusStage.running;
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) => tick());
    _device.keepScreenOn(true);
    // Asks only if it never has; the notification follows if allowed.
    _reminders.requestPermission();
    _reminders.showFocus(left, paused: false);
    notifyListeners();
  }

  /// Also called when the app returns to the foreground.
  void tick() {
    if (_stage != FocusStage.running) return;
    if (left == Duration.zero) {
      _timer?.cancel();
      _record(completed: true);
      _reminders.finishFocus();
      _stage = FocusStage.breather;
      _breath = _createBreath(const Duration(minutes: 1))
        ..addListener(_breathChanged);
    }
    notifyListeners();
  }

  void togglePause() {
    final held = _pausedWith;
    if (held == null) {
      _pausedWith = left;
    } else {
      _endsAt = _clock.systemNow().add(held);
      _pausedWith = null;
    }
    _reminders.showFocus(left, paused: paused);
    notifyListeners();
  }

  /// Back to setting up. Stopping early is never called failing.
  void stop() {
    if (_stage != FocusStage.running) return;
    _timer?.cancel();
    _record(completed: false);
    _pausedWith = null;
    _endsAt = null;
    _stage = FocusStage.setUp;
    _device.keepScreenOn(false);
    _reminders.hideFocus();
    notifyListeners();
  }

  void finishBreather() {
    _breath?.removeListener(_breathChanged);
    _breath?.stop();
    _stage = FocusStage.done;
    _device.keepScreenOn(false);
    notifyListeners();
  }

  void _breathChanged() {
    if (_breath!.finished) {
      finishBreather();
    } else {
      notifyListeners();
    }
  }

  void _record({required bool completed}) {
    final startedAt = _startedAt;
    if (startedAt == null) return;
    _startedAt = null;
    _steady.add(
      SteadySession(
        kind: SteadyKind.focus,
        lengthMinutes: _minutes,
        startedAt: startedAt,
        completed: completed,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_stage == FocusStage.running) _reminders.hideFocus();
    _record(completed: false);
    _breath?.removeListener(_breathChanged);
    _breath?.dispose();
    if (_stage == FocusStage.running || _stage == FocusStage.breather) {
      _device.keepScreenOn(false);
    }
    super.dispose();
  }
}
