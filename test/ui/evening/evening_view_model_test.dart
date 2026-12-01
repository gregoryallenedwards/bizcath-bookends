// Copyright the BizCath contributors.
import 'package:bookends/l10n/labels.dart';
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/visit.dart';
import 'package:bookends/ui/evening/evening_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  final date = DateTime(2026, 11, 26);

  Future<(TestApp, EveningViewModel)> start() async {
    final app = await TestApp.loaded(now: DateTime(2026, 11, 26, 22));
    addTearDown(app.deps.close);
    await app.deps.days.save(
      DayRecord(
        date: date,
        morning: Morning(
          completedAt: date,
          checkIn: const CheckIn(feeling: Feeling.hopeful),
        ),
      ),
    );
    return (app, open(app));
  }

  test('Cocoa looks cool, warming, warm, then cosy', () async {
    final (_, viewModel) = await start();
    final looks = <String>[viewModel.expression];
    for (var i = 0; i < 3; i++) {
      viewModel.next();
      looks.add(viewModel.expression);
    }
    expect(looks, ['cool', 'warming', 'warm', 'cosy']);
  });

  test('shows this morning, and the visit counts at the rewards', () async {
    final (app, viewModel) = await start();
    expect(viewModel.thisMorning, 'hopeful');
    viewModel
      ..next()
      ..setFeeling(Feeling.tired)
      ..next()
      ..setGoodKind(GoodKind.rest)
      ..next();
    expect(app.deps.visits.progress.eveningsCounted, 0);
    expect(app.deps.days.dayFor(date)!.evening, isNull);

    expect(await viewModel.finish(), isTrue);
    expect(viewModel.step, EveningViewModel.rewardsStep);
    final day = app.deps.days.dayFor(date)!;
    expect(day.morning!.checkIn.feeling, Feeling.hopeful);
    expect(day.evening!.checkIn.feeling, Feeling.tired);
    expect(day.evening!.goodThing, 'rest');
    expect(day.evening!.outcome, isNull);
    final progress = app.deps.visits.progress;
    expect(progress.eveningsCounted, 1);
    expect(viewModel.result!.star!.star, 1);
    expect(viewModel.result!.star!.goodThing, 'rest');
  });

  test('a good thing in the user\'s own words goes under the star', () async {
    final (app, viewModel) = await start();
    viewModel
      ..setGoodKind(GoodKind.own)
      ..setGoodText('  soup  ');
    await viewModel.finish();
    expect(viewModel.result!.star!.goodThing, 'soup');
    expect(app.deps.days.dayFor(date)!.evening!.goodText, 'soup');
  });

  test('with everything skipped, the evening still counts', () async {
    final (app, viewModel) = await start();
    viewModel
      ..next()
      ..setFeeling(Feeling.calm)
      ..skipFeeling()
      ..setGoodKind(GoodKind.own)
      ..skipGoodThing();
    expect(viewModel.step, EveningViewModel.goodnightStep);
    await viewModel.finish();
    final evening = app.deps.days.dayFor(date)!.evening!;
    expect(evening.checkIn.feeling, isNull);
    expect(evening.goodKind, isNull);
    expect(viewModel.result!.star!.goodThing, isNull);
    expect(app.deps.visits.progress.eveningsCounted, 1);
  });

  test('the 7th star completes a constellation', () async {
    final (app, viewModel) = await start();
    for (var d = 1; d <= 6; d++) {
      await app.deps.visits.record(
        Visit(
          day: DateTime(2026, 11, 26 - d),
          kind: VisitKind.evening,
          completedAt: DateTime(2026, 11, 26 - d, 21),
        ),
      );
    }
    await viewModel.finish();
    expect(viewModel.result!.star!.completesConstellation, isTrue);
  });

  test(
    'back steps back, and leaves from the first step and the rewards',
    () async {
      final (_, viewModel) = await start();
      viewModel.next();
      expect(viewModel.back(), isTrue);
      expect(viewModel.back(), isFalse);
      await viewModel.finish();
      expect(viewModel.back(), isFalse);
    },
  );

  test('an unfinished evening comes back until it is over', () async {
    final (app, viewModel) = await start();
    viewModel
      ..next()
      ..setFeeling(Feeling.low)
      ..next()
      ..setGoodKind(GoodKind.own)
      ..setGoodText('a kind word');
    await pumpEventQueue();
    await app.deps.data.loadAll();
    final again = open(app);
    expect(again.step, EveningViewModel.goodThingStep);
    expect(again.checkIn.feeling, Feeling.low);
    expect(again.goodText, 'a kind word');
  });

  test('a failed save can be tried again, and counts nothing', () async {
    final (app, viewModel) = await start();
    await app.deps.database.customStatement(
      'ALTER TABLE visits RENAME TO visits_away',
    );
    expect(await viewModel.finish(), isFalse);
    expect(viewModel.failed, isTrue);
    expect(app.deps.visits.progress.eveningsCounted, 0);
    await app.deps.database.customStatement(
      'ALTER TABLE visits_away RENAME TO visits',
    );
    expect(await viewModel.finish(), isTrue);
    expect(app.deps.visits.progress.eveningsCounted, 1);
  });
}

EveningViewModel open(TestApp app) {
  final viewModel = EveningViewModel(
    clock: app.deps.clock,
    days: app.deps.days,
    visits: app.deps.visits,
    settings: app.deps.settings,
    drafts: app.deps.drafts,
  );
  addTearDown(viewModel.dispose);
  return viewModel;
}
