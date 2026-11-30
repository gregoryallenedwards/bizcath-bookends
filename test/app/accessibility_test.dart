// Copyright the BizCath contributors.
import 'package:bookends/app/app.dart';
import 'package:bookends/domain/models/app_settings.dart';
import 'package:bookends/domain/models/today_state.dart';
import 'package:bookends/ui/debug/debug_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  Future<TestApp> start(WidgetTester tester) async {
    final app = TestApp(now: DateTime(2026, 11, 26, 8));
    await tester.runAsync(() async {
      await app.deps.load();
      await app.deps.settings.save(const AppSettings(firstRunDone: true));
    });
    await tester.pumpWidget(BookendsApp(dependencies: app.deps));
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> quit(WidgetTester tester, TestApp app) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(app.deps.close);
  }

  Future<void> check(WidgetTester tester, String screen) async {
    for (final guideline in [
      androidTapTargetGuideline,
      labeledTapTargetGuideline,
      textContrastGuideline,
    ]) {
      await expectLater(tester, meetsGuideline(guideline), reason: screen);
    }
  }

  /// Acts as TalkBack does: finds a control by what is read out, and
  /// activates it through the accessibility tree.
  Future<void> activate(WidgetTester tester, String label) async {
    final finder = find.semantics.byPredicate(
      (node) =>
          node.label.startsWith(label) &&
          node.getSemanticsData().hasAction(SemanticsAction.tap),
      describeMatch: (_) => 'control "$label"',
    );
    tester.semantics.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('a morning can be done through the accessibility tree', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await start(tester);
    expect(
      find.bySemanticsLabel(RegExp('Toast, the morning character')),
      findsWidgets,
    );
    await check(tester, 'A');
    await activate(tester, 'Start the day with Toast');
    await check(tester, 'B');
    await activate(tester, 'calm');
    await activate(tester, 'Next');
    await check(tester, 'C');
    await activate(tester, 'Use this');
    await activate(tester, 'Next');
    await check(tester, 'D');
    await activate(tester, 'Have a good day');
    await check(tester, 'E');
    expect(app.deps.days.daysShownUp, 1);
    handle.dispose();
    await quit(tester, app);
  });

  testWidgets('the other main screens meet the guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await start(tester);
    final debug = DebugViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
      settings: app.deps.settings,
      data: app.deps.data,
      reminders: app.deps.reminders,
      widgets: app.deps.widgets,
    );
    for (final state in [TodayState.evening, TodayState.night]) {
      await tester.runAsync(() => debug.jumpTo(state));
      await tester.pumpAndSettle();
      await check(tester, state.name);
    }
    for (final tab in ['Look back', 'Lines', 'Settings']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      await check(tester, tab);
    }
    await tester.tap(find.text('Today').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Steady'));
    await tester.pumpAndSettle();
    await check(tester, 'Steady');
    debug.dispose();
    handle.dispose();
    await quit(tester, app);
  });
}
