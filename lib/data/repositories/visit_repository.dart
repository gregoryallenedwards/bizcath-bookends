// Copyright the BizCath contributors.
import 'package:drift/drift.dart' show InsertMode, Value;
import 'package:flutter/foundation.dart';

import '../../domain/models/visit.dart';
import '../../domain/rules/progress.dart';
import '../services/database.dart';
import 'day_mapping.dart';

/// Source of truth for counted visits, and so for all progress: the kitchen,
/// the windowsill and the night sky are rebuilt from them.
class VisitRepository extends ChangeNotifier {
  VisitRepository(this._db);

  final AppDatabase _db;
  final List<Visit> _visits = [];

  // The debug menu's sample visits: kept in memory, standing in for the
  // stored ones while they last.
  List<Visit>? _preview;
  Progress? _progress;

  Future<void> load() async {
    _visits.clear();
    _preview = null;
    for (final row in await _db.select(_db.visits).get()) {
      _visits.add(
        Visit(
          day: dateFromKey(row.day),
          kind: VisitKind.values.byName(row.kind),
          completedAt: row.completedAt,
          goodThing: row.goodThing,
        ),
      );
    }
    _progress = null;
    notifyListeners();
  }

  /// Everything earned, as it stands, or as the preview shows it.
  Progress get progress =>
      _progress ??= Progress.fromVisits(_preview ?? _visits);

  bool get isPreview => _preview != null;

  /// The visits being used: the preview's while there is one.
  List<Visit> get shown => List.unmodifiable(_preview ?? _visits);

  /// What is really stored, whatever is being previewed.
  Progress get storedProgress => Progress.fromVisits(_visits);

  /// Counts a visit. Only the first morning and the first evening of a day
  /// count; a second is ignored. Returns whether it counted.
  Future<bool> record(Visit visit) async {
    final target = _preview;
    if (target != null) {
      if (_has(target, visit)) return false;
      _preview = [...target, visit];
    } else {
      if (_has(_visits, visit)) return false;
      await _db
          .into(_db.visits)
          .insert(
            VisitsCompanion.insert(
              day: dateKey(visit.day),
              kind: visit.kind.name,
              completedAt: visit.completedAt,
              goodThing: Value(visit.goodThing),
            ),
            mode: InsertMode.insertOrIgnore,
          );
      _visits.add(visit);
    }
    _progress = null;
    notifyListeners();
    return true;
  }

  static bool _has(List<Visit> visits, Visit visit) => visits.any(
    (v) => dateKey(v.day) == dateKey(visit.day) && v.kind == visit.kind,
  );

  /// Shows [visits] in place of what is stored. Nothing is written.
  void preview(List<Visit> visits) {
    _preview = List.of(visits);
    _progress = null;
    notifyListeners();
  }

  void endPreview() {
    _preview = null;
    _progress = null;
    notifyListeners();
  }

  List<Visit> get stored => List.unmodifiable(_visits);
}
