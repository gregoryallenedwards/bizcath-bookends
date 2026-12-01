// Copyright the BizCath contributors.
import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/away_repository.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/data_repository.dart';
import '../../data/repositories/device_repository.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/feeling.dart';
import '../steady/steady_view_model.dart' show helplineAddress;

/// Screen M.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required this._clock,
    required this._away,
    required this._settings,
    required this._data,
    required this._device,
    required this._reminders,
  }) {
    _settings.addListener(notifyListeners);
    _away.addListener(notifyListeners);
    checkNotifications();
  }

  final ReminderRepository _reminders;
  final AwayRepository _away;
  bool _notificationsOff = false;
  bool _disposed = false;

  /// The reminders cannot arrive.
  bool get notificationsOff => _notificationsOff;

  /// Also called when the app returns, as from the system's settings.
  Future<void> checkNotifications() async {
    final off = !await _reminders.notificationsOn();
    if (_disposed || off == _notificationsOff) return;
    _notificationsOff = off;
    notifyListeners();
  }

  Future<void> openNotificationSettings() =>
      _reminders.openNotificationSettings();

  /// A week with no visit has paused the reminders.
  bool get remindersPaused => _away.remindersPaused;

  Future<void> resumeReminders() => _away.resumeReminders();

  final ClockRepository _clock;
  final SettingsRepository _settings;
  final DataRepository _data;
  final DeviceRepository _device;

  AppSettings get settings => _settings.current;

  /// "not sure" is always offered, so it cannot be hidden.
  List<Feeling> get hideable => [
    for (final feeling in Feeling.values)
      if (feeling != Feeling.notSure) feeling,
  ];

  Future<void> change(AppSettings changed) => _settings.save(changed);

  /// Returns false, changing nothing, if the evening would not be later than
  /// the morning reminder.
  Future<bool> setTimes({int? morningMinutes, int? eveningMinutes}) async {
    final changed = settings.copyWith(
      morningMinutes: morningMinutes,
      eveningMinutes: eveningMinutes,
    );
    if (!eveningIsAfterMorning(
      changed.morningMinutes,
      changed.eveningMinutes,
    )) {
      return false;
    }
    await change(changed);
    return true;
  }

  Future<void> setFeelingShown(Feeling feeling, bool shown) {
    final hidden = {...settings.hiddenFeelings};
    shown ? hidden.remove(feeling) : hidden.add(feeling);
    return change(settings.copyWith(hiddenFeelings: hidden));
  }

  Future<void> export() => _data.shareExport(_clock.now());

  Future<void> deleteEverything() => _data.deleteEverything();

  Future<bool> openHelpline() => _device.openLink(helplineAddress);

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(notifyListeners);
    _away.removeListener(notifyListeners);
    super.dispose();
  }
}
