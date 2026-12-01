// Copyright the BizCath contributors.
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/device_repository.dart';
import '../../data/repositories/focus_repository.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/repositories/settings_repository.dart';
import 'breathe_view_model.dart';

enum FocusStage { setUp, running, breather, done }

/// Screen F4. The session itself is kept by [FocusRepository]; leaving this
/// screen does not end it.
class FocusViewModel extends ChangeNotifier {
  FocusViewModel({
    required ClockRepository clock,
    required DayRepository days,
    required this._settings,
    required this._focus,
    required this._device,
    required this._reminders,
    required this._createBreath,
  }) {
    workingOn = days.dayFor(dayDateOf(clock.now()))?.morning?.goal ?? '';
    _focus.addListener(_sessionChanged);
    final session = _focus.current;
    if (session == null) return;
    workingOn = session.workingOn;
    _minutes = session.minutes;
    if (session.finished) {
      _stage = FocusStage.done;
      _focus.dismiss();
    } else {
      _enterRunning();
      _focus.check();
    }
  }

  final SettingsRepository _settings;
  final FocusRepository _focus;
  final DeviceRepository _device;
  final ReminderRepository _reminders;
  final BreatheViewModel Function(Duration length) _createBreath;

  late String workingOn;
  int _minutes = 25;
  FocusStage _stage = FocusStage.setUp;
  Timer? _timer;
  BreatheViewModel? _breath;

  int get minutes => _minutes;
  FocusStage get stage => _stage;
  bool get paused => _focus.current?.isPaused ?? false;
  bool get backgroundSound => _settings.current.backgroundSound;
  BreatheViewModel? get breath => _breath;

  Duration get total => Duration(minutes: _minutes);

  Duration get left => _focus.current == null ? total : _focus.left;

  double get progress => 1 - left.inMilliseconds / total.inMilliseconds;

  void setMinutes(int minutes) {
    _minutes = minutes;
    notifyListeners();
  }

  Future<void> setBackgroundSound(bool on) async {
    await _settings.save(_settings.current.copyWith(backgroundSound: on));
    notifyListeners();
  }

  Future<void> start() async {
    final started = _focus.start(
      minutes: _minutes,
      workingOn: workingOn.trim(),
    );
    _enterRunning();
    notifyListeners();
    await started;
    // Asks only if it never has; the notification follows if allowed.
    await _reminders.requestPermission();
  }

  /// Also called when the app returns to the foreground.
  Future<void> tick() async {
    if (_stage != FocusStage.running) return;
    await _focus.check();
    notifyListeners();
  }

  Future<void> togglePause() => _focus.togglePause();

  /// Back to setting up. Stopping early is never called failing.
  Future<void> stop() async {
    if (_stage != FocusStage.running) return;
    _timer?.cancel();
    _stage = FocusStage.setUp;
    _device.keepScreenOn(false);
    await _focus.stop();
    notifyListeners();
  }

  void finishBreather() {
    _breath?.removeListener(_breathChanged);
    _breath?.stop();
    _stage = FocusStage.done;
    _device.keepScreenOn(false);
    notifyListeners();
  }

  void _enterRunning() {
    _stage = FocusStage.running;
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) => tick());
    _device.keepScreenOn(true);
  }

  void _sessionChanged() {
    if (_stage == FocusStage.running && (_focus.current?.finished ?? false)) {
      _timer?.cancel();
      _stage = FocusStage.breather;
      _breath = _createBreath(const Duration(minutes: 1))
        ..addListener(_breathChanged);
      _focus.dismiss();
    }
    notifyListeners();
  }

  void _breathChanged() {
    if (_breath!.finished) {
      finishBreather();
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_sessionChanged);
    _timer?.cancel();
    _breath?.removeListener(_breathChanged);
    _breath?.dispose();
    if (_stage == FocusStage.running || _stage == FocusStage.breather) {
      _device.keepScreenOn(false);
    }
    super.dispose();
  }
}
