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
    expect(find.bySemanticsLabel('Make Toast'), findsWidgets);
    await check(tester, 'Kitchen');
    await activate(tester, 'Make Toast');
    await check(tester, 'bread');
    await activate(tester, 'Toast the bread');
    await check(tester, 'how are you');
    await activate(tester, 'calm');
    await activate(tester, 'Add butter');
    await check(tester, 'butter');
    await activate(tester, 'Add jam');
    await check(tester, 'jam');
    await activate(tester, 'Next');
    await check(tester, 'what happened');
    await activate(tester, 'Have a good day');
    await check(tester, 'Kitchen');
    expect(app.deps.visits.progress.morningsCounted, 1);
    handle.dispose();
    await quit(tester, app);
  });

  testWidgets('the other main screens meet the guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await start(tester);
    final debug = DebugViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
      visits: app.deps.visits,
      settings: app.deps.settings,
      data: app.deps.data,
      reminders: app.deps.reminders,
      widgets: app.deps.widgets,
    );
    for (final state in [TodayState.evening, TodayState.night]) {
      debug.jumpTo(state);
      await tester.pumpAndSettle();
      await check(tester, state.name);
    }
    for (final tab in ['Look back', 'Lines', 'Settings']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      await check(tester, tab);
    }
    await tester.tap(find.text('Kitchen').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Breathe & focus'));
    await tester.pumpAndSettle();
    await check(tester, 'Steady');
    debug.dispose();
    handle.dispose();
    await quit(tester, app);
  });
}
