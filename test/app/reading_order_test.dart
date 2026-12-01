// Copyright the BizCath contributors.
//
// What TalkBack on the emulator got wrong once, so that it stays right.
import 'package:bookends/app/app.dart';
import 'package:bookends/domain/models/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  Future<TestApp> start(WidgetTester tester) async {
    // A narrow phone, where the feeling chips take two rows.
    tester.view.physicalSize = const Size(411, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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

  List<String> spoken(WidgetTester tester) => [
    for (final node in tester.semantics.simulatedAccessibilityTraversal())
      node.getSemanticsData().label,
  ];

  testWidgets('feelings are read in order, before how strongly', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await start(tester);
    await tester.tap(find.text('Make Toast'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Toast the bread'));
    await tester.pumpAndSettle();
    const expected = [
      'calm',
      'hopeful',
      'content',
      'tired',
      'anxious',
      'low',
      'wired',
      'not sure',
      'How strongly? (optional)',
    ];
    expect(spoken(tester).where(expected.contains).toList(), expected);
    handle.dispose();
    await quit(tester, app);
  });

  testWidgets('the breath words are announced apart from the countdown', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await start(tester);
    await tester.tap(find.text('Breathe & focus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Breathe'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final words = tester.getSemantics(find.text('breathe in'));
    expect(words.label, 'breathe in');
    expect(words.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
    await quit(tester, app);
  });
}
