// Copyright the BizCath contributors.

enum VisitKind { morning, evening }

/// One counted visit: the rewards screen of a morning or an evening was
/// reached. All progress is calculated from a list of these.
class Visit {
  const Visit({
    required this.day,
    required this.kind,
    required this.completedAt,
    this.goodThing,
  });

  /// Calendar date (midnight) of the day, which runs from 04:00 to 03:59.
  final DateTime day;
  final VisitKind kind;
  final DateTime completedAt;

  /// What the person wrote under "One good thing?", for evenings.
  final String? goodThing;
}
