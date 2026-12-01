// Copyright the BizCath contributors.
import 'package:bookends/app/launch_route.dart';
import 'package:bookends/app/widget_timeline.dart';
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/today_state.dart';
import 'package:bookends/domain/models/visit.dart';
import 'package:bookends/domain/models/widget_entry.dart';
import 'package:bookends/domain/rules/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2026, 11, 26);
  final morning = Morning(
    completedAt: date,
    checkIn: const CheckIn(feeling: Feeling.hopeful),
  );

  Progress progressWith(Iterable<Visit> visits) => Progress.fromVisits(visits);

  Visit visit(int day, VisitKind kind) => Visit(
    day: DateTime(2026, 11, day),
    kind: kind,
    completedAt: DateTime(2026, 11, day, kind == VisitKind.morning ? 8 : 21),
  );

  List<WidgetEntry> timeline(
    DateTime now, {
    DayRecord? today,
    Progress? progress,
    bool showFeeling = true,
  }) => widgetTimeline(
    now: now,
    showFeeling: showFeeling,
    eveningMinutes: 21 * 60 + 30,
    dayFor: (d) => d == date ? today : null,
    progress: progress ?? progressWith(const []),
  );

  test('changes at the evening time and each new day, in words', () {
    final entries = timeline(DateTime(2026, 11, 26, 8));
    expect(entries.first.title, 'Make Toast');
    expect(entries.first.body, 'Growing now: Basil, seed (stage 1 of 5)');
    expect(entries.first.footer, 'A fresh week with Toast and Cocoa');
    expect(entries.first.route, '/morning');
    expect(entries[1].from, DateTime(2026, 11, 26, 21, 30));
    expect(entries[1].title, 'Make Cocoa');
    expect(entries[1].cocoa, isTrue);
    expect(entries[1].body, 'The Teaspoon: 0 of 7 stars');
    expect(entries[1].route, '/evening');
    expect(entries[2].from, DateTime(2026, 11, 27, 4));
    expect(entries[2].title, 'Make Toast');
    expect(entries.last.from.isAfter(DateTime(2026, 12, 8)), isTrue);
  });

  test('shows what has been earned, and the week for each day', () {
    final progress = progressWith([
      visit(23, VisitKind.morning),
      visit(24, VisitKind.morning),
      visit(24, VisitKind.evening),
      visit(26, VisitKind.morning),
    ]);
    final entries = timeline(
      DateTime(2026, 11, 26, 9),
      today: DayRecord(date: date, morning: morning),
      progress: progress,
    );
    expect(entries.first.title, "Toast's done for today.");
    expect(entries.first.body, 'Growing now: Basil, budding (stage 4 of 5)');
    expect(entries.first.footer, 'hopeful · 3 days with Toast and Cocoa');
    expect(entries.first.route, '/today');
    expect(entries[1].body, 'The Teaspoon: 1 of 7 stars');
    expect(
      entries[1].footer,
      'This morning: hopeful · 3 days with Toast and Cocoa',
    );
    // The next Monday begins a fresh week.
    final monday = entries.firstWhere((e) => e.from.day == 30);
    expect(monday.footer, 'A fresh week with Toast and Cocoa');
  });

  test('keeps the feeling off unless asked for', () {
    final entries = timeline(
      DateTime(2026, 11, 26, 9),
      today: DayRecord(date: date, morning: morning),
      showFeeling: false,
    );
    final text = entries.map((e) => e.toJson().toString()).join();
    expect(text, isNot(contains('hopeful')));
  });

  test('says goodnight once the evening is done', () {
    final entries = timeline(
      DateTime(2026, 11, 26, 22),
      today: DayRecord(
        date: date,
        evening: Evening(completedAt: date),
      ),
    );
    expect(entries.first.cocoa, isTrue);
    expect(entries.first.title, "Cocoa's done for today. Sleep well.");
    expect(entries.first.route, '/today');
    expect(entries[1].title, 'Make Toast');
  });

  test('a tap lands on the right screen, or on the Kitchen', () {
    String route(String requested, TodayState state, [DayRecord? today]) =>
        launchRouteFor(requested, today: today, state: state);
    final closed = DayRecord(
      date: date,
      evening: Evening(completedAt: date),
    );

    expect(route('/morning', TodayState.beforeMorning), '/morning');
    expect(route('/morning', TodayState.duringDay), '/today');
    expect(route('/evening', TodayState.duringDay), '/evening');
    expect(route('/evening', TodayState.night, closed), '/today');
    expect(
      route('/steady/ground?minutes=3', TodayState.night),
      '/steady/ground?minutes=3',
    );
    expect(route('/debug', TodayState.duringDay), '/today');
  });

  test('says what later days say, and nothing before the first run', () {
    WidgetPlan plan({required bool done}) => widgetPlan(
      now: DateTime(2026, 11, 26, 8),
      firstRunDone: done,
      eveningMinutes: 21 * 60 + 30,
      dayFor: (_) => null,
      progress: progressWith(const []),
    );
    final ready = plan(done: true);
    expect(ready.coveredUntil, DateTime(2026, 12, 10, 4));
    expect(ready.laterMorning!.route, '/morning');
    expect(ready.laterMorning!.title, 'Make Toast');
    expect(ready.laterEvening!.route, '/evening');
    expect(ready.entries.last.from.isBefore(ready.coveredUntil!), isTrue);
    final before = plan(done: false);
    expect(before.entries.single.title, 'Tap to start');
    expect(
      before.entries.single.from.isBefore(DateTime(2026, 11, 26, 8)),
      true,
    );
    expect(before.coveredUntil, isNull);
  });
}
