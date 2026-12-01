// Copyright the BizCath contributors.
import 'package:bookends/app/app.dart';
import 'package:bookends/domain/models/app_settings.dart';
import 'package:bookends/domain/models/day_record.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  testWidgets('the evening is dark and readable all the way through', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = TestApp(now: DateTime(2026, 11, 26, 22));
    await tester.runAsync(() async {
      await app.deps.load();
      await app.deps.settings.save(const AppSettings(firstRunDone: true));
      await app.deps.days.save(
        DayRecord(
          date: DateTime(2026, 11, 26),
          morning: Morning(
            completedAt: DateTime(2026, 11, 26, 8),
            goal: 'a short walk',
          ),
        ),
      );
    });
    await tester.pumpWidget(BookendsApp(dependencies: app.deps));
    await tester.pumpAndSettle();

    Future<void> check(String screen) async {
      // The screen on top, by the theme its own contents get.
      final theme = Theme.of(tester.element(find.byType(ListView).last));
      expect(theme.brightness, Brightness.dark, reason: screen);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    Future<void> tap(String text) async {
      await tester.ensureVisible(find.text(text).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(text).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }

    await check('Today, evening');
    await tap('Talk to Cocoa');
    await check('H');
    await tap('calm');
    await check('H with a feeling');
    await tap('Next');
    await tap('Partly');
    await check('I');
    await tap('Next');
    await check('J');
    await tap('One slow breath');
    await check('the single breath');
    await tap('Stop');
    await tester.pumpAndSettle();
    await tap('Close the day');
    await tester.pumpAndSettle();
    await check('Today, night');

    handle.dispose();
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(app.deps.close);
  });
}
