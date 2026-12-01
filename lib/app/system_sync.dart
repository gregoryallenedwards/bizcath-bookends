// Copyright the BizCath contributors.
import 'day_clock.dart';
import 'dependencies.dart';
import 'widget_timeline.dart';

/// Keeps the reminders and widgets in step with what is stored.
class SystemSync {
  SystemSync(this._deps);

  final Dependencies _deps;

  void start() {
    _deps.settings.addListener(sync);
    _deps.days.addListener(sync);
    _deps.visits.addListener(sync);
    _deps.away.addListener(sync);
    _deps.lines.addListener(sync);
    sync();
  }

  /// Also run when the app comes to the front, to extend the timeline.
  Future<void> sync() async {
    // The real time: the debug clock does not move reminders or widgets.
    final now = _deps.clock.systemNow();
    final date = dayDateOf(now);
    await _deps.drafts.purge(
      now: _deps.clock.now(),
      eveningMinutes: _deps.settings.current.eveningMinutes,
    );
    final today = _deps.days.storedDayFor(date);
    await _deps.reminders.apply(
      _deps.settings.current,
      morningDoneOn: today?.morningDone ?? false ? date : null,
      eveningDoneOn: today?.eveningDone ?? false ? date : null,
      pausedFrom: _deps.away.pausedFrom,
    );
    await _deps.widgets.publish(
      widgetPlan(
        now: now,
        firstRunDone: _deps.settings.current.firstRunDone,
        showFeeling: _deps.settings.current.widgetFeelingAndGoal,
        eveningMinutes: _deps.settings.current.eveningMinutes,
        dayFor: _deps.days.storedDayFor,
        progress: _deps.visits.storedProgress,
      ),
    );
  }

  void stop() {
    _deps.settings.removeListener(sync);
    _deps.days.removeListener(sync);
    _deps.visits.removeListener(sync);
    _deps.away.removeListener(sync);
    _deps.lines.removeListener(sync);
  }
}
