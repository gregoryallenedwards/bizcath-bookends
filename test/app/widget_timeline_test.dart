// Copyright the BizCath contributors.
import 'package:bookends/app/launch_route.dart';
import 'package:bookends/app/widget_timeline.dart';
import 'package:bookends/domain/content/lines.dart';
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/today_state.dart';
import 'package:bookends/domain/models/widget_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2026, 11, 26);
  final morning = Morning(
    completedAt: date,
    checkIn: const CheckIn(feeling: Feeling.hopeful),
    goal: 'a short walk',
    lineId: 'toast-1',
  );

  List<WidgetEntry> timeline(
    DateTime now, [
    DayRecord? today,
    bool showFeelingAndGoal = true,
  ]) => widgetTimeline(
    now: now,
    showFeelingAndGoal: showFeelingAndGoal,
    eveningMinutes: 21 * 60 + 30,
    dayFor: (d) => d == date ? today : null,
    lineFor: (m) => m?.lineId == null ? null : placeholderLines.first,
  );

  test('changes at the evening time and each new day', () {
    final entries = timeline(DateTime(2026, 11, 26, 8));
    expect(entries.first.title, 'Tap to start');
    expect(entries.first.route, '/morning');
    expect(entries[1].from, DateTime(2026, 11, 26, 21, 30));
    expect(entries[1].title, 'How are you now?');
    expect(entries[1].footer, 'No check-in this morning');
    expect(entries[2].from, DateTime(2026, 11, 27, 4));
    expect(entries[2].title, 'Tap to start');
    expect(entries.last.from.isAfter(DateTime(2026, 12, 8)), isTrue);
  });

  test('shows the line, feeling and goal during the day', () {
    final entries = timeline(
      DateTime(2026, 11, 26, 9),
      DayRecord(date: date, morning: morning),
    );
    expect(entries.first.body, 'Here is a fine place to start.');
    expect(entries.first.footer, 'hopeful · a short walk');
    expect(entries.first.route, '/today');
    expect(entries[1].footer, 'This morning: hopeful');
  });

  test('keeps the feeling and goal off unless asked for', () {
    final entries = timeline(
      DateTime(2026, 11, 26, 9),
      DayRecord(date: date, morning: morning),
      false,
    );
    expect(entries.first.body, 'Here is a fine place to start.');
    expect(entries.first.footer, '');
    expect(entries[1].title, 'How are you now?');
    expect(entries[1].footer, '');
    final text = entries.map((e) => e.toJson().toString()).join();
    expect(text, isNot(contains('hopeful')));
    expect(text, isNot(contains('a short walk')));
  });

  test('says goodnight once the evening is done', () {
    final entries = timeline(
      DateTime(2026, 11, 26, 22),
      DayRecord(
        date: date,
        evening: Evening(completedAt: date),
      ),
    );
    expect(entries.first.cocoa, isTrue);
    expect(entries.first.route, '/today');
    expect(entries[1].title, 'Tap to start');
  });

  test('a tap lands on the right screen, or on Today', () {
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
      lineFor: (_) => null,
    );
    final ready = plan(done: true);
    expect(ready.coveredUntil, DateTime(2026, 12, 10, 4));
    expect(ready.laterMorning!.route, '/morning');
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
