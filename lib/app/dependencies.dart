// Copyright the BizCath contributors.
import '../data/repositories/clock_repository.dart';
import '../data/repositories/data_repository.dart';
import '../data/repositories/day_repository.dart';
import '../data/repositories/device_repository.dart';
import '../data/repositories/line_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/steady_repository.dart';
import '../data/services/clock_service.dart';
import '../data/services/database.dart';
import '../data/services/export_service.dart';
import '../data/services/haptic_service.dart';
import '../data/services/link_service.dart';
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
  }) : _database = database ?? AppDatabase(),
       clock = ClockRepository(clockService ?? ClockService()),
       device = DeviceRepository(
         hapticService ?? HapticService(),
         screenService ?? ScreenService(),
         linkService ?? LinkService(),
       ) {
    final share = shareService ?? ShareService();
    days = DayRepository(_database);
    lines = LineRepository(_database, share);
    settings = SettingsRepository(_database);
    steady = SteadyRepository(_database);
    data = DataRepository(
      db: _database,
      days: days,
      lines: lines,
      settings: settings,
      steady: steady,
      export: exportService ?? ExportService(),
      share: share,
    );
  }

  final AppDatabase _database;
  final ClockRepository clock;
  final DeviceRepository device;
  late final DayRepository days;
  late final LineRepository lines;
  late final SettingsRepository settings;
  late final SteadyRepository steady;
  late final DataRepository data;

  Future<void> load() => data.loadAll();

  Future<void> close() async {
    clock.dispose();
    days.dispose();
    lines.dispose();
    settings.dispose();
    steady.dispose();
    await _database.close();
  }
}
