// Copyright the BizCath contributors.
import 'package:bookends/data/repositories/reminder_repository.dart';
import 'package:bookends/domain/models/app_settings.dart';
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/today_state.dart';
import 'package:bookends/ui/debug/debug_view_model.dart';
import 'package:bookends/ui/kitchen/kitchen_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  for (final hour in [2, 12, 23]) {
    test('each jump shows its Today state (real time $hour:00)', () async {
      final app = await TestApp.loaded(now: DateTime(2026, 11, 26, hour));
      addTearDown(app.deps.close);
      final debug = DebugViewModel(
        clock: app.deps.clock,
        days: app.deps.days,
        visits: app.deps.visits,
        settings: app.deps.settings,
        data: app.deps.data,
        reminders: app.deps.reminders,
        widgets: app.deps.widgets,
      );
      final today = KitchenViewModel(
        clock: app.deps.clock,
        days: app.deps.days,
        visits: app.deps.visits,
        away: app.deps.away,
        settings: app.deps.settings,
        focus: app.deps.focus,
      );
      addTearDown(debug.dispose);
      addTearDown(today.dispose);

      // A real morning, which no jump may touch.
      await app.deps.days.save(
        DayRecord(
          date: DateTime(2026, 11, hour < 4 ? 25 : 26),
          morning: Morning(completedAt: app.time, goal: 'mine'),
        ),
      );
      await app.deps.settings.save(
        const AppSettings(morningMinutes: 6 * 60, eveningMinutes: 19 * 60),
      );
      final stored = app.deps.data.exportJson(app.time);
      for (final state in [...TodayState.values, TodayState.beforeMorning]) {
        debug.jumpTo(state);
        expect(today.state, state);
      }
      debug.jumpTo(TodayState.evening);
      expect((debug.now.hour, debug.now.minute), (19, 0));
      expect(app.deps.data.exportJson(app.time), stored);
      debug.jumpTo(TodayState.beforeMorning);
      expect((debug.now.hour, debug.now.minute), (6, 0));
      debug.moveToThisEvening();
      expect((debug.now.hour, debug.now.minute), (19, 0));
      expect(today.state, TodayState.evening);
      debug.moveToNextMorning();
      expect(today.state, TodayState.beforeMorning);
      debug.useRealClock();
      expect(debug.now, app.time);
      expect(today.today?.morning?.goal, 'mine');
      await debug.fireReminder(ReminderKind.evening);
      await debug.refreshWidgets();
      expect(app.platform.fired, ['evening']);
      expect(app.platform.refreshes, 1);
      await debug.resetFirstRun();
      expect(app.deps.settings.current.eveningMinutes, 19 * 60);
      await debug.seedThirtyDays();
      expect(today.today?.morning?.goal, 'mine');
      await debug.clearAll();
      expect(today.daysThisWeek, 0);
    });
  }
}
