// Copyright the BizCath contributors.
import 'package:bookends/app/app.dart';
import 'package:bookends/domain/models/app_settings.dart';
import 'package:bookends/ui/steady/breathe_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  // The circle is the only thing in Breathe that grows and shrinks.
  final circle = find.descendant(
    of: find.byType(BreatheView),
    matching: find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).shape == BoxShape.circle,
    ),
  );

  Future<void> breathe(
    WidgetTester tester, {
    required bool system,
    required ReducedMotion setting,
    required bool still,
  }) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: system);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final app = TestApp(now: DateTime(2026, 11, 26, 10));
    await tester.runAsync(() async {
      await app.deps.load();
      await app.deps.settings.save(
        AppSettings(firstRunDone: true, reducedMotion: setting),
      );
    });
    await tester.pumpWidget(BookendsApp(dependencies: app.deps));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Breathe & focus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Breathe'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(circle, still ? findsNothing : findsOneWidget);
    // Without the circle there are the words and a count.
    expect(find.text('breathe in'), findsOneWidget);
    expect(find.text('1'), still ? findsOneWidget : findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(app.deps.close);
  }

  for (final (system, setting, still) in [
    (false, ReducedMotion.system, false),
    (true, ReducedMotion.system, true),
    (false, ReducedMotion.on, true),
    (true, ReducedMotion.off, false),
  ]) {
    testWidgets(
      'phone reduces motion: $system, setting: ${setting.name}',
      (tester) =>
          breathe(tester, system: system, setting: setting, still: still),
    );
  }
}
