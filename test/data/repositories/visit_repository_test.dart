// Copyright the BizCath contributors.
import 'package:bookends/data/repositories/visit_repository.dart';
import 'package:bookends/data/services/database.dart';
import 'package:bookends/domain/models/visit.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

Visit _visit(int day, VisitKind kind, {String? good}) => Visit(
  day: DateTime(2026, 11, day),
  kind: kind,
  completedAt: DateTime(2026, 11, day, kind == VisitKind.morning ? 8 : 21),
  goodThing: good,
);

void main() {
  late AppDatabase db;
  late VisitRepository visits;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    visits = VisitRepository(db);
  });
  tearDown(() => db.close());

  test('counted visits come back from the database', () async {
    expect(await visits.record(_visit(2, VisitKind.morning)), isTrue);
    expect(
      await visits.record(_visit(2, VisitKind.evening, good: 'tea')),
      isTrue,
    );

    final fresh = VisitRepository(db);
    await fresh.load();
    expect(fresh.stored.length, 2);
    expect(fresh.progress.morningsCounted, 1);
    expect(fresh.progress.eveningsCounted, 1);
    expect(fresh.progress.results.last.star!.goodThing, 'tea');
  });

  test('only the first morning and evening of a day count', () async {
    expect(await visits.record(_visit(2, VisitKind.morning)), isTrue);
    expect(await visits.record(_visit(2, VisitKind.morning)), isFalse);
    expect(visits.stored.length, 1);
  });

  test('progress follows what is recorded and tells listeners', () async {
    var told = 0;
    visits.addListener(() => told++);
    await visits.record(_visit(2, VisitKind.morning));
    await visits.record(_visit(3, VisitKind.morning));
    expect(visits.progress.daysInWeekOf(DateTime(2026, 11, 2)), 2);
    expect(visits.progress.items.length, 1);
    expect(told, 2);
  });

  test('a preview stands in for stored visits and writes nothing', () async {
    await visits.record(_visit(2, VisitKind.morning));
    visits.preview([for (var d = 2; d < 7; d++) _visit(d, VisitKind.morning)]);
    expect(visits.isPreview, isTrue);
    expect(visits.progress.specialWeeks, 1);
    await visits.record(_visit(8, VisitKind.morning));
    expect(visits.progress.morningsCounted, 6);

    final fresh = VisitRepository(db);
    await fresh.load();
    expect(fresh.stored.length, 1);

    visits.endPreview();
    expect(visits.progress.morningsCounted, 1);
    expect(visits.storedProgress.morningsCounted, 1);
  });

  test(
    'delete everything removes every visit, and export lists them',
    () async {
      final app = TestApp();
      addTearDown(app.deps.close);
      await app.deps.load();
      await app.deps.visits.record(_visit(2, VisitKind.morning));
      await app.deps.visits.record(_visit(2, VisitKind.evening, good: 'tea'));
      final exported = app.deps.data.exportJson(DateTime(2026, 11, 3));
      expect(exported, contains('"visits"'));
      expect(exported, contains('"goodThing": "tea"'));

      await app.deps.data.deleteEverything();
      expect(app.deps.visits.stored, isEmpty);
      expect(app.deps.visits.progress.morningsCounted, 0);
    },
  );
}
