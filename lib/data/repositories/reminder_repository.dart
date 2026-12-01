// Copyright the BizCath contributors.
import '../../domain/models/app_settings.dart';
import '../services/platform_service.dart';

enum ReminderKind { morning, evening }

/// The morning and evening reminders.
class ReminderRepository {
  ReminderRepository(this._platform);

  final PlatformService _platform;

  /// No reminders until the first run has been done. A reminder falling due
  /// on a day whose moment is already done is not shown, nor any from
  /// [pausedFrom] on, which a visit or the Settings switch moves.
  Future<void> apply(
    AppSettings settings, {
    DateTime? morningDoneOn,
    DateTime? eveningDoneOn,
    DateTime? pausedFrom,
  }) {
    final ready = settings.firstRunDone;
    return _platform.scheduleReminders(
      morningMinutes: ready && settings.morningReminderOn
          ? settings.morningMinutes
          : null,
      eveningMinutes: ready && settings.eveningReminderOn
          ? settings.eveningMinutes
          : null,
      morningDoneOn: _day(morningDoneOn),
      eveningDoneOn: _day(eveningDoneOn),
      pausedFrom: _day(pausedFrom),
    );
  }

  /// "yyyy-MM-dd".
  String? _day(DateTime? date) => date?.toIso8601String().substring(0, 10);

  Future<void> requestPermission() => _platform.requestNotifications();

  Future<void> fireNow(ReminderKind kind) => _platform.fireReminder(kind.name);

  /// False if the user has switched the app's notifications off.
  Future<bool> notificationsOn() => _platform.notificationsOn();

  Future<void> openNotificationSettings() =>
      _platform.openNotificationSettings();

  /// Cancels every alarm and notification, and forgets that permission was
  /// ever asked for.
  Future<void> reset() => _platform.reset();
}
