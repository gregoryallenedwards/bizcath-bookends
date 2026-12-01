// Copyright the BizCath contributors.
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/line.dart';
import 'package:bookends/domain/models/visit.dart';
import 'package:bookends/ui/morning/morning_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  late TestApp app;
  late MorningViewModel viewModel;
  final date = DateTime(2026, 11, 26);

  MorningViewModel open() {
    final next = MorningViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
      visits: app.deps.visits,
      lines: app.deps.lines,
      settings: app.deps.settings,
      reminders: app.deps.reminders,
      drafts: app.deps.drafts,
    );
    addTearDown(next.dispose);
    return next;
  }

  setUp(() async {
    app = await TestApp.loaded();
    viewModel = open();
  });
  tearDown(() async {
    await app.deps.close();
  });

  test('Toast looks sleepy, warm, happy, then beaming', () {
    final looks = <String>[viewModel.expression];
    for (var i = 0; i < 3; i++) {
      viewModel.next();
      looks.add(viewModel.expression);
    }
    expect(looks, ['sleepy', 'warm', 'happy', 'beaming']);
  });

  test('Toast says one encouraging sentence for the feeling', () {
    viewModel.setFeeling(Feeling.tired);
    expect(viewModel.encouragement, 'Tired is allowed.');
    viewModel.setFeeling(null);
    expect(viewModel.encouragement, isNotEmpty);
    expect(viewModel.encouragement.contains('\n'), isFalse);
  });

  test('the visit counts only when the rewards are reached', () async {
    viewModel
      ..next()
      ..setFeeling(Feeling.hopeful)
      ..setStrength(Strength.aLot)
      ..next()
      ..next();
    final line = viewModel.line.id;
    expect(viewModel.step, MorningViewModel.jamStep);
    expect(app.deps.visits.progress.morningsCounted, 0);
    expect(app.deps.days.dayFor(date), isNull);

    expect(await viewModel.finish(), isTrue);
    expect(viewModel.step, MorningViewModel.rewardsStep);
    expect(app.deps.visits.progress.morningsCounted, 1);
    final morning = app.deps.days.dayFor(date)!.morning!;
    expect(morning.checkIn.feeling, Feeling.hopeful);
    expect(morning.checkIn.strength, Strength.aLot);
    expect(morning.lineId, line);
    expect(morning.lineText, viewModel.line.text);
    // There is no goal.
    expect(morning.goal, isNull);
    expect(morning.goalSource, GoalSource.none);
  });

  test('the rewards are the plant growing, on a first morning', () async {
    await viewModel.finish();
    final result = viewModel.result!;
    expect(result.plant!.stage, 2);
    expect(result.plant!.plant, 0);
    expect(result.item, isNull);
    expect(result.daysThisWeek, 1);
  });

  test('skipping stores no feeling', () async {
    viewModel
      ..next()
      ..setFeeling(Feeling.calm)
      ..skipFeeling();
    expect(viewModel.step, MorningViewModel.butterStep);
    await viewModel.finish();
    expect(app.deps.days.dayFor(date)!.morning!.checkIn.feeling, isNull);
  });

  test('the evening already done is kept', () async {
    final evening = Evening(completedAt: DateTime(2026, 11, 26, 21));
    await app.deps.days.save(DayRecord(date: date, evening: evening));
    await viewModel.finish();
    expect(app.deps.days.dayFor(date)!.evening, isNotNull);
    expect(app.deps.days.dayFor(date)!.morning, isNotNull);
  });

  // Android itself makes sure the user is only asked once.
  test('asks to notify after any morning, never before', () async {
    expect(app.platform.permissionAsks, 0);
    await viewModel.finish();
    expect(app.platform.permissionAsks, 1);
    app.pass(const Duration(days: 1));
    await open().finish();
    expect(app.platform.permissionAsks, 2);
  });

  test(
    'back steps back, and leaves from the first step and the rewards',
    () async {
      viewModel.next();
      expect(viewModel.back(), isTrue);
      expect(viewModel.back(), isFalse);
      await viewModel.finish();
      expect(viewModel.back(), isFalse);
      expect(viewModel.step, MorningViewModel.rewardsStep);
    },
  );

  test('an unfinished morning comes back until the evening time', () async {
    viewModel
      ..next()
      ..setFeeling(Feeling.hopeful)
      ..next();
    final line = viewModel.line.id;
    await pumpEventQueue();
    await app.deps.data.loadAll();

    final again = open();
    expect(again.step, MorningViewModel.butterStep);
    expect(again.checkIn.feeling, Feeling.hopeful);
    expect(again.line.id, line);

    app.time = DateTime(2026, 11, 26, 21, 30);
    await app.deps.drafts.purge(now: app.time, eveningMinutes: 21 * 60 + 30);
    expect(open().step, MorningViewModel.breadStep);
  });

  test('a counted morning leaves no draft to come back to', () async {
    viewModel
      ..next()
      ..next()
      ..next();
    await viewModel.finish();
    await pumpEventQueue();
    await app.deps.data.loadAll();
    expect(open().step, MorningViewModel.breadStep);
  });

  test('a failed save can be tried again, and counts nothing', () async {
    await app.deps.database.customStatement(
      'ALTER TABLE visits RENAME TO visits_away',
    );
    expect(await viewModel.finish(), isFalse);
    expect(viewModel.failed, isTrue);
    expect(viewModel.saving, isFalse);
    expect(viewModel.step, isNot(MorningViewModel.rewardsStep));
    expect(app.platform.permissionAsks, 0);
    expect(app.deps.visits.progress.morningsCounted, 0);
    await app.deps.database.customStatement(
      'ALTER TABLE visits_away RENAME TO visits',
    );
    expect(await viewModel.finish(), isTrue);
    expect(viewModel.failed, isFalse);
    expect(app.deps.visits.progress.morningsCounted, 1);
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
  });

  test('a second morning on a day does not count again', () async {
    await viewModel.finish();
    await app.deps.visits.record(
      Visit(day: date, kind: VisitKind.morning, completedAt: app.time),
    );
    expect(app.deps.visits.progress.morningsCounted, 1);
  });
}
