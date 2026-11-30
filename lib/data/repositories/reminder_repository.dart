// Copyright the BizCath contributors.
import '../../domain/models/app_settings.dart';
import '../services/platform_service.dart';

enum ReminderKind { morning, evening }

/// Everything that appears as a notification.
class ReminderRepository {
  ReminderRepository(this._platform);

  final PlatformService _platform;

  /// No reminders until the first run has been done.
  Future<void> apply(AppSettings settings) {
    final ready = settings.firstRunDone;
    return _platform.scheduleReminders(
      morningMinutes: ready && settings.morningReminderOn
          ? settings.morningMinutes
          : null,
      eveningMinutes: ready && settings.eveningReminderOn
          ? settings.eveningMinutes
          : null,
    );
  }

  Future<void> requestPermission() => _platform.requestNotifications();

  Future<void> fireNow(ReminderKind kind) => _platform.fireReminder(kind.name);

  Future<void> showFocus(Duration left, {required bool paused}) =>
      _platform.showFocus(left, paused: paused);

  Future<void> hideFocus() => _platform.hideFocus();
}
