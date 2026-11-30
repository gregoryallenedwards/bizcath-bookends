// Copyright the BizCath contributors.
import 'dependencies.dart';
import 'widget_timeline.dart';

/// Keeps the reminders and widgets in step with what is stored.
class SystemSync {
  SystemSync(this._deps);

  final Dependencies _deps;

  void start() {
    _deps.settings.addListener(sync);
    _deps.days.addListener(sync);
    _deps.lines.addListener(sync);
    sync();
  }

  /// Also run when the app comes to the front, to extend the timeline.
  Future<void> sync() async {
    await _deps.reminders.apply(_deps.settings.current);
    await _deps.widgets.publish(
      widgetTimeline(
        // The real time: the debug clock does not move the home screen.
        now: _deps.clock.systemNow(),
        eveningMinutes: _deps.settings.current.eveningMinutes,
        dayFor: _deps.days.dayFor,
        lineFor: _deps.lines.byId,
      ),
    );
  }

  void stop() {
    _deps.settings.removeListener(sync);
    _deps.days.removeListener(sync);
    _deps.lines.removeListener(sync);
  }
}
