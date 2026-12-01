// Copyright the BizCath contributors.
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// One row per day; [date] is "yyyy-mm-dd".
class Days extends Table {
  TextColumn get date => text()();
  TextColumn get morningFeeling => text().nullable()();
  TextColumn get morningStrength => text().nullable()();
  TextColumn get morningWhy => text().nullable()();
  TextColumn get goalText => text().nullable()();
  TextColumn get goalSource => text().nullable()();
  TextColumn get lineId => text().nullable()();

  /// The line as it was shown that day.
  TextColumn get lineText => text().nullable()();
  DateTimeColumn get morningCompletedAt => dateTime().nullable()();
  TextColumn get eveningFeeling => text().nullable()();
  TextColumn get eveningStrength => text().nullable()();
  TextColumn get eveningWhy => text().nullable()();
  TextColumn get goalOutcome => text().nullable()();
  TextColumn get goodKind => text().nullable()();
  TextColumn get goodText => text().nullable()();
  DateTimeColumn get eveningCompletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {date};
}

@DataClassName('LineRow')
class Lines extends Table {
  TextColumn get id => text()();
  TextColumn get body => text()();
  TextColumn get source => text()();
  TextColumn get author => text().nullable()();
  TextColumn get work => text().nullable()();
  TextColumn get year => text().nullable()();
  TextColumn get checkedSource => text().nullable()();
  BoolColumn get favourite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('NoteRow')
class Notes extends Table {
  TextColumn get dayDate => text()();
  TextColumn get author => text()();
  TextColumn get body => text()();

  @override
  Set<Column> get primaryKey => {dayDate, author};
}

@DataClassName('SteadyRow')
class SteadySessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  IntColumn get lengthMinutes => integer()();
  DateTimeColumn get startedAt => dateTime()();
  BoolColumn get completed => boolean()();
}

/// A single row with id 0.
class SettingsRows extends Table {
  IntColumn get id => integer()();
  IntColumn get morningMinutes => integer()();
  IntColumn get eveningMinutes => integer()();
  BoolColumn get morningReminderOn => boolean()();
  BoolColumn get eveningReminderOn => boolean()();
  BoolColumn get haptics => boolean()();
  TextColumn get reducedMotion => text()();

  /// Comma-separated feeling names.
  TextColumn get hiddenFeelings => text()();
  BoolColumn get useMyLines => boolean()();
  BoolColumn get firstRunDone => boolean()();
  TextColumn get firstName => text().nullable()();
  BoolColumn get backgroundSound =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get widgetFeelingAndGoal =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Things under way: an unfinished morning or evening, a focus session. One
/// row of JSON for each [kind].
@DataClassName('ProgressRow')
class ProgressRows extends Table {
  TextColumn get kind => text()();
  TextColumn get body => text()();

  @override
  Set<Column> get primaryKey => {kind};
}

/// A counted visit: the rewards screen of a morning or an evening was
/// reached. [day] is "yyyy-mm-dd" and [kind] is "morning" or "evening". All
/// progress is calculated from these.
@DataClassName('VisitRow')
class Visits extends Table {
  TextColumn get day => text()();
  TextColumn get kind => text()();
  DateTimeColumn get completedAt => dateTime()();
  TextColumn get goodThing => text().nullable()();

  @override
  Set<Column> get primaryKey => {day, kind};
}

@DriftDatabase(
  tables: [
    Days,
    Lines,
    Notes,
    SteadySessions,
    SettingsRows,
    ProgressRows,
    Visits,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'bookends'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // Whatever is deleted is overwritten, not just marked as free.
      await customStatement('PRAGMA secure_delete = ON');
      // Clears out what earlier builds deleted and left in the file.
      if (details.hadUpgrade) await compact();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(settingsRows, settingsRows.backgroundSound);
      }
      if (from < 3) {
        await migrator.addColumn(
          settingsRows,
          settingsRows.widgetFeelingAndGoal,
        );
      }
      if (from < 4) {
        await migrator.addColumn(days, days.lineText);
        await migrator.createTable(progressRows);
        // Earlier days take the line's text as it is now.
        await customStatement(
          'UPDATE days SET line_text = '
          '(SELECT body FROM lines WHERE lines.id = days.line_id)',
        );
      }
      if (from < 5) {
        await migrator.createTable(visits);
        // Days with a finished morning or evening count as visits, so what
        // was earned before is not lost.
        await customStatement(
          "INSERT OR IGNORE INTO visits (day, kind, completed_at, good_thing) "
          "SELECT date, 'morning', morning_completed_at, NULL FROM days "
          "WHERE morning_completed_at IS NOT NULL",
        );
        await customStatement(
          "INSERT OR IGNORE INTO visits (day, kind, completed_at, good_thing) "
          "SELECT date, 'evening', evening_completed_at, good_text FROM days "
          "WHERE evening_completed_at IS NOT NULL",
        );
      }
    },
  );

  /// Rewrites the file so that nothing deleted remains in it. Must not run
  /// inside a transaction.
  Future<void> compact() async {
    await customStatement('VACUUM');
    await customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
  }

  Future<void> wipe() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}
