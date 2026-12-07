// Copyright the BizCath contributors.
import 'package:bookends/domain/models/progress.dart';
import 'package:bookends/domain/models/visit.dart';
import 'package:bookends/domain/rules/progress.dart';
import 'package:flutter_test/flutter_test.dart';

// Monday 2 November 2026.
final _monday = DateTime(2026, 11, 2);

DateTime _day(int offset) =>
    DateTime(_monday.year, _monday.month, _monday.day + offset);

Visit _visit(int dayOffset, VisitKind kind, {String? good}) {
  final day = _day(dayOffset);
  return Visit(
    day: day,
    kind: kind,
    completedAt: DateTime(
      day.year,
      day.month,
      day.day,
      kind == VisitKind.morning ? 8 : 21,
    ),
    goodThing: good,
  );
}

/// Mornings on the given day offsets.
List<Visit> _mornings(Iterable<int> offsets) => [
  for (final o in offsets) _visit(o, VisitKind.morning),
];

List<Visit> _everyDay(int days, {bool mornings = true, bool evenings = true}) =>
    [
      for (var d = 0; d < days; d++) ...[
        if (mornings) _visit(d, VisitKind.morning),
        if (evenings) _visit(d, VisitKind.evening),
      ],
    ];

void main() {
  group('a week', () {
    test('items on days 2 and 4, a special week on day 5, nothing after', () {
      final progress = Progress.fromVisits(
        _mornings(List.generate(7, (i) => i)),
      );
      final r = progress.results;
      expect(r.map((e) => e.daysThisWeek), [1, 2, 3, 4, 5, 6, 7]);
      expect(r[0].item, isNull);
      expect(r[1].item?.kind, ItemKind.small);
      expect(r[1].item?.index, 0);
      expect(r[2].item, isNull);
      expect(r[3].item?.index, 1);
      expect(r[4].specialWeek, isTrue);
      expect(r[4].item?.kind, ItemKind.important);
      expect(r[5].item, isNull);
      expect(r[5].specialWeek, isFalse);
      expect(r[6].item, isNull);
      expect(progress.specialWeeks, 1);
      // Plant and star only, on days 6 and 7.
      expect(r[5].plant, isNotNull);
    });

    test('two visits in one day make one day', () {
      final progress = Progress.fromVisits(_everyDay(2));
      expect(progress.daysInWeekOf(_monday), 2);
      expect(progress.results[2].daysThisWeek, 2);
      expect(progress.results[2].item, isNotNull);
      // The evening of day 2 adds a star but no second item.
      expect(progress.results[3].item, isNull);
      expect(progress.results[3].star, isNotNull);
    });

    test('Monday starts again at 0 and keeps everything else', () {
      final progress = Progress.fromVisits([
        ..._mornings([0, 1, 2, 3, 4]),
        ..._mornings([7]),
      ]);
      expect(progress.daysInWeekOf(_day(7)), 1);
      expect(progress.daysInWeekOf(_day(14)), 0);
      expect(progress.specialWeeks, 1);
      expect(progress.items.length, 3);
      expect(progress.results.last.item, isNull);
    });

    test('fewer than 2 days gives no items; fewer than 5 no special week', () {
      final progress = Progress.fromVisits(_mornings([0, 2, 3]));
      expect(progress.items.length, 1);
      expect(progress.specialWeeks, 0);
    });

    test('a week across a year end is one week', () {
      final dec = DateTime(2026, 12, 28);
      final visits = [
        for (var d = 0; d < 5; d++)
          Visit(
            day: DateTime(dec.year, dec.month, dec.day + d),
            kind: VisitKind.morning,
            completedAt: DateTime(dec.year, dec.month, dec.day + d, 8),
          ),
      ];
      expect(Progress.fromVisits(visits).specialWeeks, 1);
    });
  });

  group('the plant and the sky', () {
    test('a plant reaches in flower on its 4th morning', () {
      final progress = Progress.fromVisits(_mornings([0, 1, 2, 3]));
      expect(progress.results.map((e) => e.plant!.stage), [2, 3, 4, 5]);
      expect(progress.results.last.plant!.completed, isTrue);
      expect(progress.plantsOnWindowsill, 1);
      expect(progress.currentPlant, 1);
      expect(progress.currentPlantStage, 1);
    });

    test('the plant waits when days are missed', () {
      final progress = Progress.fromVisits(_mornings([0, 5, 20]));
      expect(progress.currentPlantStage, 4);
      expect(progress.plantsOnWindowsill, 0);
    });

    test('7 stars make a constellation, and the good thing goes with it', () {
      final visits = [
        for (var d = 0; d < 7; d++)
          _visit(d, VisitKind.evening, good: d == 6 ? ' tea ' : null),
      ];
      final progress = Progress.fromVisits(visits);
      expect(progress.results.map((e) => e.star!.star), [1, 2, 3, 4, 5, 6, 7]);
      expect(progress.results.last.star!.completesConstellation, isTrue);
      expect(progress.results.last.star!.goodThing, 'tea');
      expect(progress.results.first.star!.goodThing, isNull);
      expect(progress.constellationsFinished, 1);
      expect(progress.starsInCurrent, 0);
      expect(progress.currentConstellation, 1);
    });

    test('mornings only give plants and no stars', () {
      final progress = Progress.fromVisits(_everyDay(3, evenings: false));
      expect(progress.eveningsCounted, 0);
      expect(progress.morningsCounted, 3);
    });
  });

  group('over months', () {
    test('the 4th special week moves to the next kitchen', () {
      final progress = Progress.fromVisits(_everyDay(7 * 4));
      expect(progress.specialWeeks, 4);
      expect(progress.kitchen, 1);
      final last = progress.results.where((r) => r.specialWeek).toList();
      expect(last.map((r) => r.moveToKitchen), [null, null, null, 1]);
      expect(last.map((r) => r.item!.index), [0, 1, 2, 3]);
      expect(last.every((r) => r.item!.kitchen == 0), isTrue);
      // Kitchen 1's items are brought with you.
      expect(progress.broughtWithYou.length, progress.items.length);
      expect(progress.inThisKitchen, isEmpty);
    });

    test('small items fall back to the extras, cycling, in each kitchen', () {
      // 5 weeks of 2 small items each and no special week: weeks of 4 days.
      final visits = <Visit>[];
      for (var w = 0; w < 6; w++) {
        for (var d = 0; d < 4; d++) {
          visits.add(_visit(w * 7 + d, VisitKind.morning));
        }
      }
      final smalls = Progress.fromVisits(visits).items;
      expect(smalls.length, 12);
      expect(smalls.take(8).every((i) => i.kind == ItemKind.small), isTrue);
      expect(smalls.take(8).map((i) => i.index), [0, 1, 2, 3, 4, 5, 6, 7]);
      expect(smalls[8].kind, ItemKind.extra);
      expect(smalls.skip(8).map((i) => i.index), [0, 1, 2, 3]);
    });

    test('kitchen 5 is the last; keepsakes follow, cycling', () {
      final progress = Progress.fromVisits(_everyDay(7 * 28, evenings: false));
      expect(progress.specialWeeks, 28);
      expect(progress.kitchen, 4);
      final specials = progress.results.where((r) => r.specialWeek).toList();
      expect(
        specials
            .where((r) => r.moveToKitchen != null)
            .map((r) => r.moveToKitchen),
        [1, 2, 3, 4],
      );
      expect(specials[19].item!.kind, ItemKind.important);
      expect(specials[19].item!.kitchen, 4);
      expect(specials[20].item!.kind, ItemKind.keepsake);
      expect(specials[20].item!.index, 0);
      expect(specials[26].item!.index, 0);
      expect(specials[27].item!.index, 1);
    });

    test('plants and constellations keep cycling', () {
      final progress = Progress.fromVisits(_everyDay(7 * 20));
      expect(progress.plantsOnWindowsill, 35);
      expect(progress.constellationsFinished, 20);
      expect(progress.currentPlant, 35);
    });
  });

  group('rebuilding', () {
    test('the same visits in any order give the same state', () {
      final visits = [..._everyDay(40), _visit(2, VisitKind.morning)];
      final a = Progress.fromVisits(visits);
      final b = Progress.fromVisits(visits.reversed);
      expect(b.specialWeeks, a.specialWeeks);
      expect(b.morningsCounted, a.morningsCounted);
      expect(b.eveningsCounted, a.eveningsCounted);
      expect(b.items.length, a.items.length);
      expect(
        [for (final r in b.results) (r.daysThisWeek, r.item?.index)],
        [for (final r in a.results) (r.daysThisWeek, r.item?.index)],
      );
    });

    test('a second morning on the same day does not count', () {
      final progress = Progress.fromVisits([
        _visit(0, VisitKind.morning),
        _visit(0, VisitKind.morning),
      ]);
      expect(progress.morningsCounted, 1);
      expect(progress.visits.length, 1);
    });

    test('no visits is an empty state', () {
      final progress = Progress.fromVisits(const []);
      expect(progress.kitchen, 0);
      expect(progress.currentPlantStage, 1);
      expect(progress.lastVisitDay, isNull);
      expect(progress.dayCounted(_monday), isFalse);
    });
  });
}
