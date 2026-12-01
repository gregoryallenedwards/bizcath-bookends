// Copyright the BizCath contributors.
import 'package:bookends/domain/models/visit.dart';
import 'package:bookends/ui/debug/debug_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  late TestApp app;
  late DebugViewModel debug;

  // Thursday 26 November 2026.
  setUp(() async {
    app = await TestApp.loaded(now: DateTime(2026, 11, 26, 9));
    debug = DebugViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
      visits: app.deps.visits,
      settings: app.deps.settings,
      data: app.deps.data,
      reminders: app.deps.reminders,
      widgets: app.deps.widgets,
    );
  });
  tearDown(() async {
    debug.dispose();
    await app.deps.close();
  });

  test('added visits are only shown, until real data is switched on', () async {
    await debug.addVisit(VisitKind.morning);
    expect(app.deps.visits.progress.morningsCounted, 1);
    expect(app.deps.visits.stored, isEmpty);
    debug.useRealClock();
    expect(app.deps.visits.progress.morningsCounted, 0);

    debug.setUseRealData(true);
    await debug.addVisit(VisitKind.evening);
    expect(app.deps.visits.stored.single.kind, VisitKind.evening);
    // A second one for the same day does not count.
    await debug.addVisit(VisitKind.evening);
    expect(app.deps.visits.stored, hasLength(1));
  });

  test('a visit can go on a chosen day', () async {
    debug.setVisitDay(DateTime(2026, 11, 20, 15));
    await debug.addVisit(VisitKind.morning);
    final visit = app.deps.visits.progress.visits.single;
    expect(visit.day, DateTime(2026, 11, 20));
    debug.setVisitDay(null);
  });

  test('days pass in each pattern, and the clock moves on', () async {
    Future<(int, int)> run(DayPattern pattern, int days) async {
      debug.useRealClock();
      await debug.simulateDays(days, pattern);
      final progress = app.deps.visits.progress;
      return (progress.morningsCounted, progress.eveningsCounted);
    }

    expect(await run(DayPattern.everyDay, 7), (7, 7));
    expect(await run(DayPattern.mornings, 7), (7, 0));
    expect(await run(DayPattern.evenings, 7), (0, 7));
    expect(await run(DayPattern.everyOtherDay, 7), (4, 4));
    expect(await run(DayPattern.none, 7), (0, 0));
    // Seven days on, at the morning reminder time.
    expect(debug.now.day, 3);
    expect(debug.now.month, 12);
    expect(app.deps.visits.stored, isEmpty);
  });

  test(
    'a simulated week gives items, a special week and a fresh Monday',
    () async {
      await debug.simulateDays(5, DayPattern.mornings);
      final progress = app.deps.visits.progress;
      expect(progress.specialWeeks, 0);
      // Thursday and Friday are in the week of Monday 23rd; Saturday onward in
      // it too. The 5 days from Thursday are 4 in one week.
      expect(progress.daysInWeekOf(DateTime(2026, 11, 26)), 4);
      expect(progress.items, hasLength(2));
      await debug.simulateDays(2, DayPattern.everyDay);
      expect(debug.now, isNot(DateTime(2026, 11, 26)));
    },
  );

  test('jumps to the next Monday', () {
    debug.jumpToNextMonday();
    expect(debug.now.weekday, DateTime.monday);
    expect(debug.now.day, 30);
    debug.jumpToNextMonday();
    expect(debug.now.day, 7);
  });

  test('shows the whole calculated state as text', () async {
    await debug.simulateDays(5, DayPattern.everyDay);
    debug.useRealClock();
    final text = debug.stateText;
    for (final part in [
      'Counted visits',
      'Next this week',
      'Next kitchen',
      'The small kitchenette (kitchen 1 of 5)',
      'Growing now',
      'On the windowsill',
      'Items (',
    ]) {
      expect(text, contains(part));
    }
  });
}
