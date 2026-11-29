// Copyright the BizCath contributors.
import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../domain/models/steady.dart';
import '../services/database.dart';

class SteadyRepository extends ChangeNotifier {
  SteadyRepository(this._db);

  final AppDatabase _db;
  final List<SteadySession> _sessions = [];

  List<SteadySession> get all => List.unmodifiable(_sessions);

  Future<void> load() async {
    final rows = await _db.select(_db.steadySessions).get();
    _sessions
      ..clear()
      ..addAll([
        for (final row in rows)
          SteadySession(
            kind: SteadyKind.values.byName(row.kind),
            lengthMinutes: row.lengthMinutes,
            startedAt: row.startedAt,
            completed: row.completed,
          ),
      ]);
    notifyListeners();
  }

  /// The sessions that belong to the day starting on [date].
  List<SteadySession> on(DateTime date) => [
    for (final session in _sessions)
      if (dayDateOf(session.startedAt) == date) session,
  ];

  Future<void> add(SteadySession session) async {
    await _db
        .into(_db.steadySessions)
        .insert(
          SteadySessionsCompanion.insert(
            kind: session.kind.name,
            lengthMinutes: session.lengthMinutes,
            startedAt: session.startedAt,
            completed: session.completed,
          ),
        );
    _sessions.add(session);
    notifyListeners();
  }
}
