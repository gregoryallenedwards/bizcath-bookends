// Copyright the BizCath contributors.
//
// docs/CORE_LOOP_SPEC.md sections 7 to 11. Everything is calculated from the
// list of counted visits, so nothing can drift out of step.
import '../content/kitchen_counts.dart';
import '../models/progress.dart';
import '../models/visit.dart';

DateTime _midnight(DateTime d) => DateTime(d.year, d.month, d.day);

/// The Monday of the week that [day] is in.
DateTime weekStartOf(DateTime day) =>
    DateTime(day.year, day.month, day.day - (day.weekday - 1));

int _dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

/// The state of everything earned, rebuilt from [Visit]s.
class Progress {
  Progress._({
    required this.visits,
    required this.results,
    required this.items,
    required this.specialWeeks,
    required this.morningsCounted,
    required this.eveningsCounted,
    required this._weekDays,
  });

  /// Rebuilds the state. At most one morning and one evening count per day:
  /// the first of each. Order does not matter.
  factory Progress.fromVisits(Iterable<Visit> all) {
    final sorted = [...all]
      ..sort((a, b) => a.completedAt.compareTo(b.completedAt));
    final seen = <(int, VisitKind)>{};
    final weekDays = <int, Set<int>>{};
    final counted = <Visit>[];
    final results = <VisitResult>[];
    final items = <ItemRef>[];
    final smallGiven = List.filled(kitchenCount, 0);
    var specials = 0;
    var mornings = 0;
    var evenings = 0;

    for (final visit in sorted) {
      final day = _midnight(visit.day);
      if (!seen.add((_dayKey(day), visit.kind))) continue;
      counted.add(visit);
      final week = weekStartOf(day);
      final days = weekDays.putIfAbsent(_dayKey(week), () => {});
      final newDay = days.add(_dayKey(day));
      final n = days.length;

      ItemRef? item;
      var special = false;
      int? move;
      if (newDay && smallItemDays.contains(n)) {
        final kitchen = _kitchenAfter(specials);
        final j = smallGiven[kitchen]++;
        item = ItemRef(
          kitchen: kitchen,
          kind: j < smallItemsPerKitchen ? ItemKind.small : ItemKind.extra,
          index: j < smallItemsPerKitchen
              ? j
              : (j - smallItemsPerKitchen) % littleExtrasCount,
          week: week,
          arrivedOn: day,
        );
      } else if (newDay && n == specialWeekDay) {
        special = true;
        specials++;
        item = _importantItem(specials, week, day);
        if (specials % specialWeeksPerKitchen == 0 &&
            specials ~/ specialWeeksPerKitchen < kitchenCount) {
          move = specials ~/ specialWeeksPerKitchen;
        }
      }
      if (item != null) items.add(item);

      PlantGrowth? plant;
      StarAdded? star;
      if (visit.kind == VisitKind.morning) {
        final m = mornings++;
        plant = PlantGrowth(plant: m ~/ 4, stage: 2 + m % 4);
      } else {
        final s = evenings++;
        final good = visit.goodThing?.trim();
        star = StarAdded(
          constellation: s ~/ starsPerConstellation,
          star: s % starsPerConstellation + 1,
          goodThing: good == null || good.isEmpty ? null : good,
        );
      }
      results.add(
        VisitResult(
          visit: visit,
          daysThisWeek: n,
          plant: plant,
          star: star,
          item: item,
          specialWeek: special,
          moveToKitchen: move,
        ),
      );
    }
    return Progress._(
      visits: List.unmodifiable(counted),
      results: List.unmodifiable(results),
      items: List.unmodifiable(items),
      specialWeeks: specials,
      morningsCounted: mornings,
      eveningsCounted: evenings,
      weekDays: weekDays,
    );
  }

  static int _kitchenAfter(int specials) {
    final k = specials ~/ specialWeeksPerKitchen;
    return k < kitchenCount ? k : kitchenCount - 1;
  }

  /// The important item for the [number]th special week: each kitchen's four
  /// in order, then the Keepsakes forever.
  static ItemRef _importantItem(int number, DateTime week, DateTime day) {
    final last = kitchenCount * importantItemsPerKitchen;
    if (number <= last) {
      return ItemRef(
        kitchen: (number - 1) ~/ importantItemsPerKitchen,
        kind: ItemKind.important,
        index: (number - 1) % importantItemsPerKitchen,
        week: week,
        arrivedOn: day,
      );
    }
    return ItemRef(
      kitchen: kitchenCount - 1,
      kind: ItemKind.keepsake,
      index: (number - last - 1) % keepsakesCount,
      week: week,
      arrivedOn: day,
    );
  }

  /// Counted visits, oldest first.
  final List<Visit> visits;

  /// What each counted visit's rewards screen showed, in the same order.
  final List<VisitResult> results;
  final List<ItemRef> items;

  /// Special weeks in total, not in a row.
  final int specialWeeks;
  final int morningsCounted;
  final int eveningsCounted;
  final Map<int, Set<int>> _weekDays;

  /// 0-based kitchen the person is in now.
  int get kitchen => _kitchenAfter(specialWeeks);

  /// Items from the kitchens before the current one.
  List<ItemRef> get broughtWithYou => [
    for (final item in items)
      if (item.kitchen < kitchen) item,
  ];

  List<ItemRef> get inThisKitchen => [
    for (final item in items)
      if (item.kitchen >= kitchen) item,
  ];

  /// 0-based index of the plant growing now (a plant is a seed until its
  /// first counted morning).
  int get currentPlant => morningsCounted ~/ 4;

  /// 1 (seed) to 4; a finished plant has moved to the windowsill and the
  /// next is a seed again.
  int get currentPlantStage => 1 + morningsCounted % 4;

  /// Plants fully grown, on the windowsill.
  int get plantsOnWindowsill => morningsCounted ~/ 4;

  int get currentConstellation => eveningsCounted ~/ starsPerConstellation;

  /// Stars in the constellation being made, 0 to 6.
  int get starsInCurrent => eveningsCounted % starsPerConstellation;

  int get constellationsFinished => eveningsCounted ~/ starsPerConstellation;

  /// Days counted in the week that [day] is in.
  int daysInWeekOf(DateTime day) =>
      _weekDays[_dayKey(weekStartOf(_midnight(day)))]?.length ?? 0;

  /// True if a visit has counted on [day].
  bool dayCounted(DateTime day) {
    final days = _weekDays[_dayKey(weekStartOf(_midnight(day)))];
    return days?.contains(_dayKey(_midnight(day))) ?? false;
  }

  bool visitCounted(DateTime day, VisitKind kind) => visits.any(
    (v) =>
        _dayKey(_midnight(v.day)) == _dayKey(_midnight(day)) && v.kind == kind,
  );

  /// The last day on which any visit counted, or null.
  DateTime? get lastVisitDay => visits.isEmpty
      ? null
      : visits
            .map((v) => _midnight(v.day))
            .reduce((a, b) => a.isAfter(b) ? a : b);
}
