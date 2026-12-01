// Copyright the BizCath contributors.
import '../l10n/labels.dart';
import '../l10n/strings.dart';
import '../domain/content/words.dart';
import '../domain/models/day_record.dart';
import '../domain/models/line.dart';
import '../domain/models/today_state.dart';
import '../domain/models/widget_entry.dart';
import 'day_clock.dart';
import 'routes.dart';
import 'today_state_machine.dart';

/// What the main widget will say from [now] on, so that it can change at the
/// evening time and each new day without the app running.
List<WidgetEntry> widgetTimeline({
  required DateTime now,
  required int eveningMinutes,
  required DayRecord? Function(DateTime date) dayFor,
  required Line? Function(Morning? morning) lineFor,
  bool showFeelingAndGoal = false,
  int days = 14,
}) {
  final first = dayDateOf(now);
  final moments = <DateTime>[now];
  for (var i = 0; i < days; i++) {
    final date = DateTime(first.year, first.month, first.day + i);
    final start = DateTime(date.year, date.month, date.day, dayStartHour);
    final evening = DateTime(
      date.year,
      date.month,
      date.day,
      dayStartHour,
      minutesIntoDay(eveningMinutes),
    );
    moments.addAll([
      for (final moment in [start, evening])
        if (moment.isAfter(now)) moment,
    ]);
  }
  moments.sort();

  return [
    for (final moment in moments)
      _entry(
        moment,
        eveningMinutes,
        dayFor(dayDateOf(moment)),
        lineFor,
        showFeelingAndGoal,
      ),
  ];
}

/// The whole plan for the main widget. Before the first run there is nothing
/// to change to, so nothing is ever woken for.
WidgetPlan widgetPlan({
  required DateTime now,
  required bool firstRunDone,
  required int eveningMinutes,
  required DayRecord? Function(DateTime date) dayFor,
  required Line? Function(Morning? morning) lineFor,
  bool showFeelingAndGoal = false,
  int days = 14,
}) {
  WidgetEntry nothingDone(DateTime moment) =>
      _entry(moment, eveningMinutes, null, lineFor, showFeelingAndGoal);
  final today = dayDateOf(now);
  if (!firstRunDone) {
    return WidgetPlan(
      entries: [nothingDone(momentOn(today, dayStartHour * 60))],
    );
  }
  final after = DateTime(today.year, today.month, today.day + days);
  return WidgetPlan(
    entries: widgetTimeline(
      now: now,
      eveningMinutes: eveningMinutes,
      dayFor: dayFor,
      lineFor: lineFor,
      showFeelingAndGoal: showFeelingAndGoal,
      days: days,
    ),
    coveredUntil: momentOn(after, dayStartHour * 60),
    eveningMinutes: eveningMinutes,
    laterMorning: nothingDone(momentOn(after, dayStartHour * 60)),
    laterEvening: nothingDone(momentOn(after, eveningMinutes)),
  );
}

WidgetEntry _entry(
  DateTime moment,
  int eveningMinutes,
  DayRecord? day,
  Line? Function(Morning? morning) lineFor,
  bool showFeelingAndGoal,
) {
  final morning = day?.morning;
  final feeling = morning?.checkIn.feeling?.label;
  final state = todayStateFor(
    now: moment,
    eveningMinutes: eveningMinutes,
    today: day,
  );
  return switch (state) {
    TodayState.beforeMorning => WidgetEntry(
      from: moment,
      title: strings.widgetTapToStart,
      footer: strings.widgetMorning,
      route: Routes.morning,
    ),
    TodayState.duringDay => WidgetEntry(
      from: moment,
      title: strings.tabToday,
      body: lineFor(morning)?.text ?? '',
      footer: showFeelingAndGoal
          ? [?feeling, morning?.goal ?? strings.widgetNoGoalToday].join(' · ')
          : '',
      route: Routes.today,
    ),
    TodayState.evening => WidgetEntry(
      from: moment,
      cocoa: true,
      title: strings.widgetHowNow,
      body: strings.talkToCocoa,
      footer: !showFeelingAndGoal
          ? ''
          : feeling == null
          ? strings.widgetNoCheckIn
          : strings.widgetThisMorning(feeling),
      route: Routes.evening,
    ),
    TodayState.night => WidgetEntry(
      from: moment,
      cocoa: true,
      title: wordsFor(dayDateOf(moment), goodnightWords),
      route: Routes.today,
    ),
  };
}
