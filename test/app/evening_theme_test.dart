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
          morning: Morning(completedAt: DateTime(2026, 11, 26, 8)),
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

    await check('Kitchen, evening');
    await tap('Make Cocoa');
    await check('warming the milk');
    await tap('Warm the milk');
    await check('how are you now');
    await tap('calm');
    await check('with a feeling');
    await tap('Stir it in');
    await tap('outside');
    await check('one good thing');
    await tap('Add cream and a marshmallow');
    await check('cream and a marshmallow');
    await tap('Next');
    await check('what happened');
    await tap('Goodnight');
    await tester.pumpAndSettle();
    await check('Kitchen, night');

    handle.dispose();
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(app.deps.close);
  });
}
