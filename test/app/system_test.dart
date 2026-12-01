// Copyright the BizCath contributors.
import 'package:bookends/app/app.dart';
import 'package:bookends/domain/models/app_settings.dart';
import 'package:bookends/domain/models/day_record.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  Future<TestApp> start(WidgetTester tester, {String? launchRoute}) async {
    final app = TestApp(now: DateTime(2026, 11, 26, 8));
    app.platform.launchRoute = launchRoute;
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

  testWidgets('reminders and widgets follow what is stored', (tester) async {
    final app = await start(tester);
    expect(app.platform.reminders, (450, 1290));
    expect(app.platform.widgets.first['title'], 'Tap to start');

    await tester.runAsync(
      () => app.deps.settings.save(
        const AppSettings(firstRunDone: true, eveningMinutes: 1200),
      ),
    );
    await tester.pumpAndSettle();
    expect(app.platform.reminders, (450, 1200));
    expect(app.platform.widgets[1]['from'], '2026-11-26T20:00');
    await quit(tester, app);
  });

  testWidgets('reminders are told which moments are done today', (
    tester,
  ) async {
    final app = await start(tester);
    expect(app.platform.remindersDone, (null, null));
    final date = DateTime(2026, 11, 26);
    await tester.runAsync(
      () => app.deps.days.save(
        DayRecord(
          date: date,
          morning: Morning(completedAt: date),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(app.platform.remindersDone, ('2026-11-26', null));
    await quit(tester, app);
  });

  testWidgets('a start from a reminder opens the morning', (tester) async {
    final app = await start(tester, launchRoute: '/morning');
    expect(find.text('Morning · 1 of 3'), findsOneWidget);
    await quit(tester, app);
  });

  testWidgets('a cold start from a widget keeps Today underneath', (
    tester,
  ) async {
    final app = await start(tester, launchRoute: '/steady/ground?minutes=3');
    expect(find.text('Notice five things you can see.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Start the day with Toast'), findsOneWidget);
    await quit(tester, app);
  });

  testWidgets('a widget tap while open goes to its screen', (tester) async {
    final app = await start(tester);
    app.platform.requested.add('/steady/ground?minutes=3');
    await tester.pumpAndSettle();
    expect(find.text('Notice five things you can see.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Start the day with Toast'), findsOneWidget);
    await quit(tester, app);
  });
}
