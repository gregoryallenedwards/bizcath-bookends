// Copyright the BizCath contributors.
import '../domain/models/day_record.dart';
import '../domain/models/today_state.dart';
import 'routes.dart';

/// Where a tap on a reminder or widget should land. A moment that is already
/// done, or a route that is not one of ours, lands on Today.
String launchRouteFor(
  String requested, {
  required DayRecord? today,
  required TodayState state,
}) {
  final allowed = {Routes.breathe(1), Routes.ground(3), Routes.refocus(3)};
  if (requested == Routes.morning) {
    return state == TodayState.beforeMorning ? requested : Routes.today;
  }
  if (requested == Routes.evening) {
    return (today?.eveningDone ?? false) ? Routes.today : requested;
  }
  return allowed.contains(requested) ? requested : Routes.today;
}
