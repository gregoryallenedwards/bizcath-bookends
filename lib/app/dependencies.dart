// Copyright the BizCath contributors.
import '../data/repositories/away_repository.dart';
import '../data/repositories/clock_repository.dart';
import '../data/repositories/data_repository.dart';
import '../data/repositories/day_repository.dart';
import '../data/repositories/device_repository.dart';
import '../data/repositories/draft_repository.dart';
import '../data/repositories/focus_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../data/repositories/line_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/steady_repository.dart';
import '../data/repositories/visit_repository.dart';
import '../data/repositories/widget_repository.dart';
import '../data/services/clock_service.dart';
import '../data/services/database.dart';
import '../data/services/export_service.dart';
import '../data/services/haptic_service.dart';
import '../data/services/link_service.dart';
import '../data/services/platform_service.dart';
import '../data/services/screen_service.dart';
import '../data/services/share_service.dart';

/// The repositories the app is built from.
class Dependencies {
  Dependencies({
    AppDatabase? database,
    ClockService? clockService,
    ShareService? shareService,
    ExportService? exportService,
    HapticService? hapticService,
    ScreenService? screenService,
    LinkService? linkService,
    PlatformService? platformService,
  }) : _database = database ?? AppDatabase(),
       clock = ClockRepository(clockService ?? ClockService()),
       device = DeviceRepository(
         hapticService ?? HapticService(),
         screenService ?? ScreenService(),
         linkService ?? LinkService(),
       ) {
    final share = shareService ?? ShareService();
    final platform = platformService ?? PlatformService();
    reminders = ReminderRepository(platform);
    widgets = WidgetRepository(platform);
    days = DayRepository(_database);
    visits = VisitRepository(_database);
    lines = LineRepository(_database, share);
    settings = SettingsRepository(_database);
    steady = SteadyRepository(_database);
    progress = ProgressRepository(_database);
    drafts = DraftRepository(progress);
    away = AwayRepository(progress: progress, visits: visits, clock: clock);
    focus = FocusRepository(
      clock: clock,
      progress: progress,
      steady: steady,
      platform: platform,
    );
    data = DataRepository(
      db: _database,
      days: days,
      visits: visits,
      lines: lines,
      settings: settings,
      steady: steady,
      progress: progress,
      focus: focus,
      export: exportService ?? ExportService(),
      share: share,
      reminders: reminders,
    );
  }

  final AppDatabase _database;
  final ClockRepository clock;
  final DeviceRepository device;
  late final DayRepository days;
  late final VisitRepository visits;
  late final LineRepository lines;
  late final SettingsRepository settings;
  late final SteadyRepository steady;
  late final ProgressRepository progress;
  late final DraftRepository drafts;
  late final AwayRepository away;
  late final FocusRepository focus;
  late final ReminderRepository reminders;
  late final WidgetRepository widgets;
  late final DataRepository data;

  /// For tests that need to break or inspect the storage.
  AppDatabase get database => _database;

  /// At the start of the app.
  Future<void> load() async {
    await data.clearExports();
    await data.loadAll();
  }

  Future<void> close() async {
    focus.dispose();
    clock.dispose();
    days.dispose();
    visits.dispose();
    away.dispose();
    lines.dispose();
    settings.dispose();
    steady.dispose();
    await _database.close();
  }
}
