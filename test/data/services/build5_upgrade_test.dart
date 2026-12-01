// Copyright the BizCath contributors.
import 'dart:io';

import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/note.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('a build 5 database file opens with everything in it', () async {
    final folder = Directory.systemTemp.createTempSync('bookends');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/build5.sqlite');
    final statements = File('test/fixtures/build5.sql')
        .readAsLinesSync()
        .where((line) => line.isNotEmpty && !line.startsWith('--'));
    // Made before the app's own database code touches the file.
    final app = TestApp(
      executor: NativeDatabase(
        file,
        setup: (raw) {
          if (raw.userVersion == 0) statements.forEach(raw.execute);
        },
      ),
      cache: folder,
    );
    addTearDown(app.deps.close);
    await app.deps.load();

    final settings = app.deps.settings.current;
    expect(settings.firstName, 'Sam');
    expect(settings.eveningMinutes, 20 * 60);
    expect(settings.backgroundSound, isTrue);
    expect(settings.widgetFeelingAndGoal, isFalse);
    expect(settings.hiddenFeelings, {Feeling.wired});

    final date = DateTime(2026, 11, 19);
    final day = app.deps.days.dayFor(date)!;
    expect(day.morning!.goal, 'a made-up goal');
    expect(day.evening!.outcome, GoalOutcome.partly);
    // The day takes the line's words as they are at the upgrade.
    expect(day.morning!.lineText, 'A made-up line of my own.');
    expect(
      app.deps.days.noteFor(date, NoteAuthor.cocoa)!.text,
      'A made-up note.',
    );
    expect(app.deps.steady.all.single.completed, isTrue);
    expect(app.deps.lines.byId('toast-2')!.favourite, isTrue);
    expect(app.deps.progress.all, isEmpty);
    expect(app.deps.database.schemaVersion, 5);
    // The finished morning and evening count as visits.
    final progress = app.deps.visits.progress;
    expect(progress.morningsCounted, 1);
    expect(progress.eveningsCounted, 1);
    expect(progress.dayCounted(date), isTrue);
    expect(progress.lastVisitDay, date);
  });
}
