// Copyright the BizCath contributors.
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/line.dart';
import 'package:bookends/domain/models/note.dart';
import 'package:bookends/ui/morning/morning_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  late TestApp app;
  late MorningViewModel viewModel;
  final date = DateTime(2026, 11, 26);

  setUp(() async {
    app = await TestApp.loaded();
    viewModel = MorningViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
      lines: app.deps.lines,
      settings: app.deps.settings,
      reminders: app.deps.reminders,
      drafts: app.deps.drafts,
    );
  });
  tearDown(() async {
    viewModel.dispose();
    await app.deps.close();
  });

  test('suggestions follow the feeling, one at a time', () {
    viewModel.setFeeling(Feeling.low);
    expect(viewModel.suggestion, 'open a window');
    expect(viewModel.goal, 'open a window');
    viewModel.another();
    expect(viewModel.suggestion, 'one shower');
    expect(viewModel.goal, 'one shower');
    viewModel.setFeeling(Feeling.tired);
    expect(viewModel.goal, 'one early night');
  });

  test('"Next" takes the suggestion, "No goal today" takes none', () async {
    viewModel
      ..next()
      ..next();
    expect(viewModel.goal, viewModel.suggestion);
    viewModel
      ..back()
      ..noGoal();
    expect(viewModel.goal, isNull);
    // Back again, and "Next" takes the suggestion that is showing.
    viewModel
      ..back()
      ..next();
    expect(viewModel.goal, viewModel.suggestion);
    await viewModel.finish();
    expect(
      app.deps.days.dayFor(date)!.morning!.goalSource,
      GoalSource.suggested,
    );
  });

  test('a strength can be cleared and is not kept without a feeling', () async {
    viewModel
      ..setFeeling(Feeling.calm)
      ..setStrength(Strength.aLot)
      ..setStrength(null);
    expect(viewModel.checkIn.strength, isNull);
    viewModel
      ..setStrength(Strength.aLot)
      ..setFeeling(null);
    await viewModel.finish();
    expect(app.deps.days.dayFor(date)!.morning!.checkIn.strength, isNull);
  });

  test('a failed save can be tried again', () async {
    await app.deps.database.customStatement(
      'ALTER TABLE days RENAME TO days_away',
    );
    expect(await viewModel.finish(), isFalse);
    expect(viewModel.failed, isTrue);
    expect(viewModel.saving, isFalse);
    expect(app.platform.permissionAsks, 0);
    await app.deps.database.customStatement(
      'ALTER TABLE days_away RENAME TO days',
    );
    expect(await viewModel.finish(), isTrue);
    expect(viewModel.failed, isFalse);
  });

  test('saves the morning, the line and the note for Cocoa', () async {
    viewModel
      ..setFeeling(Feeling.hopeful)
      ..setStrength(Strength.aLot)
      ..next()
      ..writeOwn()
      ..setOwnGoal(' ring the plumber ')
      ..next();
    final line = viewModel.line.id;
    expect(app.deps.days.dayFor(date), isNull);

    await viewModel.finish();
    final morning = app.deps.days.dayFor(date)!.morning!;
    expect(morning.checkIn.strength, Strength.aLot);
    expect(morning.goal, 'ring the plumber');
    expect(morning.goalSource, GoalSource.own);
    expect(morning.lineId, line);
    expect(
      app.deps.days.noteFor(date, NoteAuthor.toast)!.text,
      contains('carrying ring the plumber'),
    );
  });

  test('skipping stores no feeling and no goal', () async {
    viewModel
      ..setFeeling(Feeling.calm)
      ..skipFeeling()
      ..noGoal();
    expect(viewModel.step, 2);
    await viewModel.finish();
    final morning = app.deps.days.dayFor(date)!.morning!;
    expect(morning.checkIn.feeling, isNull);
    expect(morning.goalSource, GoalSource.none);
  });

  // Android itself makes sure the user is only asked once.
  test('asks to notify after any morning, never before', () async {
    expect(app.platform.permissionAsks, 0);
    await viewModel.finish();
    expect(app.platform.permissionAsks, 1);
    app.pass(const Duration(days: 1));
    final next = MorningViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
      lines: app.deps.lines,
      settings: app.deps.settings,
      reminders: app.deps.reminders,
      drafts: app.deps.drafts,
    );
    addTearDown(next.dispose);
    await next.finish();
    expect(app.platform.permissionAsks, 2);
  });

  test('back steps back and then leaves', () {
    viewModel.next();
    expect(viewModel.back(), isTrue);
    expect(viewModel.back(), isFalse);
  });

  test('an unfinished morning comes back until the evening time', () async {
    viewModel
      ..setFeeling(Feeling.hopeful)
      ..next()
      ..writeOwn()
      ..setOwnGoal('ring the plumber');
    final line = viewModel.line.id;
    await pumpEventQueue();
    await app.deps.data.loadAll();

    MorningViewModel open() {
      final next = MorningViewModel(
        clock: app.deps.clock,
        days: app.deps.days,
        lines: app.deps.lines,
        settings: app.deps.settings,
        reminders: app.deps.reminders,
        drafts: app.deps.drafts,
      );
      addTearDown(next.dispose);
      return next;
    }

    final again = open();
    expect(again.step, 1);
    expect(again.checkIn.feeling, Feeling.hopeful);
    expect(again.goal, 'ring the plumber');
    expect(again.line.id, line);

    app.time = DateTime(2026, 11, 26, 21, 30);
    await app.deps.drafts.purge(now: app.time, eveningMinutes: 21 * 60 + 30);
    expect(open().step, 0);
  });

  test('each day keeps the line as it was shown', () async {
    await app.deps.lines.addOwn('My line.', app.time);
    final own = app.deps.lines.all.last;
    await app.deps.days.save(
      DayRecord(
        date: date,
        morning: Morning(
          completedAt: app.time,
          lineId: own.id,
          lineText: own.text,
        ),
      ),
    );
    Morning? stored() => app.deps.days.dayFor(date)!.morning;
    await app.deps.lines.editOwn(own.id, 'Changed.');
    expect(app.deps.lines.shownOn(stored())!.text, 'My line.');
    await app.deps.lines.deleteOwn(own.id);
    expect(app.deps.lines.shownOn(stored())!.text, 'My line.');
    expect(app.deps.lines.shownOn(stored())!.source, LineSource.own);

    // A morning stores the words it showed.
    await viewModel.finish();
    expect(stored()!.lineText, viewModel.line.text);
  });
}
