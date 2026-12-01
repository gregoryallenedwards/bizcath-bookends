// Copyright the BizCath contributors.
import 'package:bookends/domain/models/visit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.loaded(now: DateTime(2026, 11, 30, 9));
  });
  tearDown(() => app.deps.close());

  Visit visit(int day) => Visit(
    day: DateTime(2026, 11, day),
    kind: VisitKind.morning,
    completedAt: DateTime(2026, 11, day, 8),
  );

  test('never visited: nothing is paused and nothing is said', () {
    expect(app.deps.away.pausedFrom, isNull);
    expect(app.deps.away.remindersPaused, isFalse);
    expect(app.deps.away.welcomeBack, isFalse);
  });

  test(
    'reminders pause after 7 days with no visit, and a visit lifts it',
    () async {
      await app.deps.visits.record(visit(20));
      expect(app.deps.away.pausedFrom, DateTime(2026, 11, 28));
      app.time = DateTime(2026, 11, 27, 9);
      expect(app.deps.away.remindersPaused, isFalse);
      app.time = DateTime(2026, 11, 28, 9);
      expect(app.deps.away.remindersPaused, isTrue);

      await app.deps.visits.record(visit(28));
      expect(app.deps.away.remindersPaused, isFalse);
      expect(app.deps.away.pausedFrom, DateTime(2026, 12, 6));
    },
  );

  test('the Settings switch resumes them without a visit', () async {
    await app.deps.visits.record(visit(10));
    expect(app.deps.away.remindersPaused, isTrue);
    await app.deps.away.resumeReminders();
    expect(app.deps.away.remindersPaused, isFalse);
    expect(app.deps.away.pausedFrom, DateTime(2026, 12, 8));
    // It lasts across a restart.
    await app.deps.data.loadAll();
    expect(app.deps.away.remindersPaused, isFalse);
  });

  test('a hello once after a long time away, never how long', () async {
    await app.deps.visits.record(visit(20));
    expect(app.deps.away.welcomeBack, isTrue);
    await app.deps.away.welcomed();
    expect(app.deps.away.welcomeBack, isFalse);
    await app.deps.data.loadAll();
    expect(app.deps.away.welcomeBack, isFalse);
    // Another long absence brings another hello.
    await app.deps.visits.record(visit(21));
    app.time = DateTime(2026, 12, 20, 9);
    expect(app.deps.away.welcomeBack, isTrue);
  });

  test('no hello for a short time away', () async {
    await app.deps.visits.record(visit(23));
    expect(app.deps.away.welcomeBack, isFalse);
    await app.deps.visits.record(visit(30));
    expect(app.deps.away.welcomeBack, isFalse);
  });

  test('a debug preview does not pause the real reminders', () async {
    await app.deps.visits.record(visit(29));
    app.deps.visits.preview([visit(1)]);
    expect(app.deps.away.pausedFrom, DateTime(2026, 12, 7));
  });

  test('Android is told when the reminders pause', () async {
    await app.deps.visits.record(visit(20));
    await app.deps.reminders.apply(
      app.deps.settings.current,
      pausedFrom: app.deps.away.pausedFrom,
    );
    expect(app.platform.reminderPausedFrom, '2026-11-28');
  });
}
