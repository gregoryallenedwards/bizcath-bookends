// Copyright the BizCath contributors.
import '../content/kitchen_counts.dart';
import 'visit.dart';

enum ItemKind { small, extra, important, keepsake }

/// Something that arrived in the kitchen. Its name comes from the content
/// lists: [kitchen] and [index] find it.
class ItemRef {
  const ItemRef({
    required this.kitchen,
    required this.kind,
    required this.index,
    required this.week,
    required this.arrivedOn,
  });

  /// 0-based kitchen it arrived in.
  final int kitchen;
  final ItemKind kind;

  /// Position in the kitchen's list (small, important), or in the Little
  /// extras or Keepsakes list.
  final int index;

  /// The Monday of the week it arrived in, and the day it arrived.
  final DateTime week;
  final DateTime arrivedOn;
}

/// Toast's plant after a morning.
class PlantGrowth {
  const PlantGrowth({required this.plant, required this.stage});

  /// 0-based, counting every plant ever planted; names cycle.
  final int plant;

  /// 2 to 5 (a seed is stage 1).
  final int stage;

  bool get completed => stage == plantStages;
}

/// Cocoa's star after an evening.
class StarAdded {
  const StarAdded({
    required this.constellation,
    required this.star,
    this.goodThing,
  });

  /// 0-based, counting every constellation ever begun; names cycle.
  final int constellation;

  /// 1 to 7.
  final int star;
  final String? goodThing;

  bool get completesConstellation => star == starsPerConstellation;
}

/// What the rewards screen of one counted visit shows.
class VisitResult {
  const VisitResult({
    required this.visit,
    required this.daysThisWeek,
    this.plant,
    this.star,
    this.item,
    this.specialWeek = false,
    this.moveToKitchen,
  });

  final Visit visit;

  /// Days counted in the week, after this visit.
  final int daysThisWeek;
  final PlantGrowth? plant;
  final StarAdded? star;

  /// The small item (days 2 and 4) or important item (day 5).
  final ItemRef? item;

  /// This visit made day 5: the celebration shows.
  final bool specialWeek;

  /// 0-based kitchen moved to, when this visit completed a kitchen's
  /// special weeks.
  final int? moveToKitchen;
}
