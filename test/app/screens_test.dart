// Copyright the BizCath contributors.
import 'dart:io';

import 'package:bookends/app/app.dart';
import 'package:bookends/domain/models/app_settings.dart';
import 'package:bookends/ui/debug/sample_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../cut_off.dart';
import '../support.dart';

void main() {
  // Filled as each screen is passed.
  final cutOff = <String>{};
  final faint = <String>{};
  var checkContrast = false;

  Future<void> check(WidgetTester tester) async {
    cutOff.addAll(cutOffText(tester));
    if (!checkContrast) return;
    final result = await textContrastGuideline.evaluate(tester);
    if (!result.passed) faint.add(result.reason!);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final finder = find.text(text);
    if (finder.evaluate().isEmpty) {
      // It may be above or below: go to the top, then look downwards.
      final list = find.byType(Scrollable).first;
      await tester.drag(list, const Offset(0, 20000));
      await tester.pump(const Duration(seconds: 1));
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(finder, 150, scrollable: list);
      }
    }
    await tester.ensureVisible(finder.last);
    await tester.pump(const Duration(milliseconds: 400));
    await check(tester);
    await tester.tap(finder.last);
    // Breathing screens never settle, so wait a fixed time.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> back(WidgetTester tester) async {
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<TestApp> start(WidgetTester tester) async {
    final cache = Directory.systemTemp.createTempSync('bookends');
    addTearDown(() => cache.deleteSync(recursive: true));
    final app = TestApp(now: DateTime(2026, 11, 26, 10), cache: cache);
    await tester.runAsync(() async {
      await app.deps.load();
      await app.deps.settings.save(const AppSettings(firstRunDone: true));
      await seedSampleDays(
        app.deps.days,
        app.deps.visits,
        DateTime(2026, 11, 26),
      );
    });
    await tester.pumpWidget(BookendsApp(dependencies: app.deps));
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> quit(WidgetTester tester, TestApp app) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(app.deps.close);
  }

  Future<void> visitEverything(WidgetTester tester, TestApp app) async {
    await tap(tester, 'Breathe & focus');
    await tap(tester, 'Breathe');
    expect(find.text('breathe in'), findsOneWidget);
    await tap(tester, 'Box');
    await tap(tester, 'Stop');
    await tap(tester, 'Ground yourself');
    await tap(tester, 'Next');
    expect(find.text('2 of 5', skipOffstage: false), findsOneWidget);
    // Back to the first prompt, then out.
    await back(tester);
    expect(find.text('1 of 5', skipOffstage: false), findsOneWidget);
    await back(tester);
    await tap(tester, 'Refocus');
    await tap(tester, 'Skip');
    expect(find.text('What are you coming back to?'), findsOneWidget);
    await tap(tester, 'Next');
    expect(find.text('Off you go.'), findsOneWidget);
    expect(find.text('3 of 3', skipOffstage: false), findsOneWidget);
    await back(tester);
    await back(tester);
    await back(tester);
    await tap(tester, 'Focus session');
    await tap(tester, 'Start');
    app.pass(const Duration(minutes: 26));
    await tester.pump(const Duration(seconds: 1));
    await tap(tester, 'Skip');
    expect(find.text("Nice work. That's done."), findsOneWidget);
    await tap(tester, 'Back to the kitchen');
    await tester.pumpAndSettle();

    await tap(tester, 'Look back');
    await tap(tester, 'Year');
    // A day in the year view opens it.
    // The recent days list has the same day; the calendar's comes first.
    final inYear = find
        .bySemanticsLabel(RegExp('^Tuesday 24 November: morning'))
        .first;
    await tester.scrollUntilVisible(
      inYear,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(inYear);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(inYear);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Evening'), findsOneWidget);
    await back(tester);
    await tap(tester, 'Week');
    // Back a week and forward again; the sample days go back 30.
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byTooltip('Previous week'),
      -150,
      scrollable: list,
    );
    await tester.ensureVisible(find.byTooltip('Previous week'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Previous week'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('16–22 November', skipOffstage: false), findsWidgets);
    await tester.ensureVisible(find.byTooltip('Next week'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Next week'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('This week', skipOffstage: false), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("What we've noticed"),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, 'Tuesday 24 November');
    expect(find.text('Evening'), findsOneWidget);
    await back(tester);

    await tap(tester, 'Lines');
    await tap(tester, 'My own');
    await tap(tester, '+ Write a line of my own');
    await tester.enterText(find.byType(TextField), 'My own words.');
    await tap(tester, 'Add');
    await tester.scrollUntilVisible(
      find.text('My own words.'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, 'My own words.');
    await tap(tester, 'Edit');
    await tester.enterText(find.byType(TextFormField), 'New words.');
    await tap(tester, 'Save');
    expect(find.text('New words.'), findsOneWidget);
    await tap(tester, 'New words.');
    await tap(tester, 'Delete');
    await tap(tester, 'Keep it');
    expect(find.text('New words.'), findsOneWidget);
    await tap(tester, 'New words.');
    await tap(tester, 'Delete');
    await tap(tester, 'Delete line');
    expect(find.text('New words.'), findsNothing);
    await tap(tester, 'Notes');
    await tap(tester, 'Saved');

    await tap(tester, 'Settings');
    // With notifications off, Settings says so; a failed link says so.
    app.platform.notifications = false;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Notifications are off for Bookends'), findsOneWidget);
    expect(find.textContaining("won't arrive"), findsWidgets);
    await tap(tester, 'Open settings');
    expect(app.platform.settingsOpened, 1);
    app.links.works = false;
    await tap(tester, 'Help now');
    expect(find.text("Couldn't open the link."), findsOneWidget);
    app.links
      ..works = true
      ..opened.clear();
    // Let the message go.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    await tap(tester, 'Show feeling and goal on widgets');
    expect(app.deps.settings.current.widgetFeelingAndGoal, isTrue);
    await tap(tester, 'Feelings');
    await tap(tester, 'About Bookends');
    await tap(tester, 'Made by Gregory Allen Edwards');
    await tap(tester, 'Watch the channel');
    await tap(tester, 'More free apps');
    expect(app.links.opened, hasLength(3));
    await tap(tester, 'Open-source licences');
    await back(tester);
    await back(tester);
  }

  testWidgets('every screen is reachable', (tester) async {
    final app = await start(tester);
    await visitEverything(tester, app);

    await tap(tester, 'Delete everything');
    await tap(tester, 'Continue');
    await tap(tester, 'Delete');
    // Removing the exported files is real file work, outside the fake clock.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Welcome · 1 of 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await quit(tester, app);
  });

  testWidgets('every screen fits at 200% text size', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final app = await start(tester);
    cutOff.clear();
    await visitEverything(tester, app);
    expect(tester.takeException(), isNull);
    expect(cutOff, isEmpty);
    await quit(tester, app);
  });

  testWidgets('every screen has enough contrast, by day', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await start(tester);
    faint.clear();
    checkContrast = true;
    addTearDown(() => checkContrast = false);
    await visitEverything(tester, app);
    expect(faint, isEmpty);
    handle.dispose();
    await quit(tester, app);
  });
}
