// Copyright the BizCath contributors.
import 'dart:io';

import 'package:bookends/app/app.dart';
import 'package:bookends/domain/models/app_settings.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../cut_off.dart';
import '../support.dart';

void main() {
  /// Scrolls to [finder] if need be, taps it and waits.
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text));

  /// Starts the app as the phone would: from what is in the database file.
  Future<TestApp> launch(WidgetTester tester, File file, DateTime now) async {
    final app = TestApp(now: now, executor: NativeDatabase(file));
    await tester.runAsync(app.deps.load);
    await tester.pumpWidget(
      BookendsApp(key: UniqueKey(), dependencies: app.deps),
    );
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> quit(WidgetTester tester, TestApp app) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(app.deps.close);
  }

  testWidgets('first run, a morning, an evening and the note next morning', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('bookends');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/test.sqlite');

    var app = await launch(tester, file, DateTime(2026, 11, 26, 8));
    await tapText(tester, 'Next');
    await tester.enterText(find.byType(TextFormField), 'Sam');
    await tapText(tester, 'Next');
    await tapText(tester, 'Go to the kitchen');

    // Morning: Toast, step by step.
    expect(find.text('Make Toast', skipOffstage: false), findsOneWidget);
    await tapText(tester, 'Make Toast');
    expect(find.text('Morning · 1 of 5'), findsOneWidget);
    await tapText(tester, 'Toast the bread');
    await tapText(tester, 'tired');
    await tapText(tester, 'Add butter');
    expect(find.text('Tired is allowed.'), findsOneWidget);
    await tapText(tester, 'Add jam');
    await tapText(tester, 'Save');
    await tapText(tester, 'Share');
    expect(app.share.shared, hasLength(1));
    await tapText(tester, 'Next');
    expect(
      find.text('Your Basil grew: now sprout (stage 2 of 5).'),
      findsOneWidget,
    );
    await tapText(tester, 'Have a good day');
    expect(
      find.text("Toast's done for today.", skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text(
        'Growing now: Basil, sprout (stage 2 of 5)',
        skipOffstage: false,
      ),
      findsOneWidget,
    );

    // Restart: the morning still counts.
    await quit(tester, app);
    app = await launch(tester, file, DateTime(2026, 11, 26, 22));
    expect(find.text('COCOA · cool', skipOffstage: false), findsOneWidget);

    // Evening: Cocoa, step by step.
    await tapText(tester, 'Make Cocoa');
    await tapText(tester, 'Warm the milk');
    expect(find.text('tired'), findsNWidgets(2));
    await tapText(tester, 'calm');
    await tapText(tester, 'Stir it in');
    await tapText(tester, 'outside');
    await tapText(tester, 'Add cream and a marshmallow');
    await tapText(tester, 'Next');
    expect(find.text('A new star in The Teaspoon (1 of 7).'), findsOneWidget);
    expect(find.text('This star: outside.'), findsOneWidget);
    await tapText(tester, 'Goodnight');
    expect(
      find.text("Cocoa's done for today. Sleep well.", skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('The Teaspoon: 1 of 7 stars', skipOffstage: false),
      findsOneWidget,
    );

    // Next morning, after another restart.
    await quit(tester, app);
    app = await launch(tester, file, DateTime(2026, 11, 27, 8));
    expect(find.text('Make Toast', skipOffstage: false), findsOneWidget);
    expect(
      find.text('1 day with Toast and Cocoa', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text(
        'Growing now: Basil, sprout (stage 2 of 5)',
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(
      find.text('The Teaspoon: 1 of 7 stars', skipOffstage: false),
      findsOneWidget,
    );
    await quit(tester, app);
  });

  testWidgets('the debug menu moves the Kitchen through all four states', (
    tester,
  ) async {
    final app = TestApp(now: DateTime(2026, 11, 26, 10));
    await tester.runAsync(() async {
      await app.deps.load();
      await app.deps.settings.save(const AppSettings(firstRunDone: true));
    });
    await tester.pumpWidget(BookendsApp(dependencies: app.deps));
    await tester.pumpAndSettle();

    // Evening is not the default time: the jumps follow the settings.
    await tester.runAsync(
      () => app.deps.settings.save(
        const AppSettings(firstRunDone: true, eveningMinutes: 19 * 60),
      ),
    );
    const expected = {
      'During the day': "Toast's done for today.",
      'Evening': 'Make Cocoa',
      'Night': "Cocoa's done for today. Sleep well.",
      'Before the morning': 'Make Toast',
    };
    for (final jump in expected.entries) {
      await tap(tester, find.text('Settings').last);
      await tester.scrollUntilVisible(
        find.text('About Bookends'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tapText(tester, 'About Bookends');
      await tester.longPress(find.text('Version 1.0.0 (build 8)'));
      await tester.pumpAndSettle();
      await tap(tester, find.widgetWithText(OutlinedButton, jump.key));
      expect(find.text(jump.value, skipOffstage: false), findsOneWidget);
      expect(find.text('Breathe & focus', skipOffstage: false), findsOneWidget);
    }
    await quit(tester, app);
  });

  testWidgets('both flows fit at 200% text size', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final app = TestApp(now: DateTime(2026, 11, 26, 8));
    await tester.runAsync(app.deps.load);
    await tester.pumpWidget(BookendsApp(dependencies: app.deps));
    await tester.pumpAndSettle();

    final cutOff = <String>{};
    Future<void> scrollTap(String text) async {
      cutOff.addAll(cutOffText(tester));
      await tester.scrollUntilVisible(
        find.text(text),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tapText(tester, text);
    }

    await scrollTap('Next');
    await scrollTap('Next');
    await scrollTap('Go to the kitchen');
    await scrollTap('Make Toast');
    await scrollTap('Toast the bread');
    await scrollTap('Add butter');
    await scrollTap('Add jam');
    await scrollTap('Next');
    await scrollTap('Have a good day');
    app.time = DateTime(2026, 11, 26, 22);
    app.deps.clock.clearOverride();
    await tester.pumpAndSettle();
    await scrollTap('Make Cocoa');
    await scrollTap('Warm the milk');
    await scrollTap('Stir it in');
    await scrollTap('Add cream and a marshmallow');
    await scrollTap('Next');
    await scrollTap('Goodnight');
    cutOff.addAll(cutOffText(tester));
    expect(tester.takeException(), isNull);
    expect(cutOff, isEmpty);
    await quit(tester, app);
  });
}
