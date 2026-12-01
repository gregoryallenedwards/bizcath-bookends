// Copyright the BizCath contributors.
import 'package:bookends/app/app.dart';
import 'package:bookends/domain/models/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  testWidgets('a running session is never cancelled by moving around', (
    tester,
  ) async {
    final app = TestApp(now: DateTime(2026, 11, 26, 10));
    await tester.runAsync(() async {
      await app.deps.load();
      await app.deps.settings.save(const AppSettings(firstRunDone: true));
    });
    await tester.pumpWidget(BookendsApp(dependencies: app.deps));
    await tester.pumpAndSettle();

    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tap('Breathe & focus');
    await tap('Focus session');
    await tap('Start');

    // Back asks first.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Stop the session?'), findsOneWidget);
    await tap('Keep going');
    expect(app.deps.focus.current, isNotNull);

    // A reminder tap leaves the screen but not the session.
    app.platform.requested.add('/morning');
    await tester.pumpAndSettle();
    expect(app.deps.focus.current, isNotNull);
    expect(app.platform.focus, isNotNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap('Back to your session');
    expect(find.text('25:00'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Stop'));
    await tester.pumpAndSettle();
    expect(app.deps.focus.current, isNull);
    expect(app.platform.focus, isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(app.deps.close);
  });
}
