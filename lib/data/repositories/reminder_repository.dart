// Copyright the BizCath contributors.
import '../../domain/models/app_settings.dart';
import '../services/platform_service.dart';

enum ReminderKind { morning, evening }

/// The morning and evening reminders.
class ReminderRepository {
  ReminderRepository(this._platform);

  final PlatformService _platform;

  /// No reminders until the first run has been done. A reminder falling due
  /// on a day whose moment is already done is not shown.
  Future<void> apply(
    AppSettings settings, {
    DateTime? morningDoneOn,
    DateTime? eveningDoneOn,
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
    );
  }

  /// "yyyy-MM-dd".
  String? _day(DateTime? date) => date?.toIso8601String().substring(0, 10);

  Future<void> requestPermission() => _platform.requestNotifications();

  Future<void> fireNow(ReminderKind kind) => _platform.fireReminder(kind.name);
}
