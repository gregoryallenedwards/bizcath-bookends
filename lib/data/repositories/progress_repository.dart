// Copyright the BizCath contributors.
import 'dart:convert';

import '../services/database.dart';

/// Things under way, kept so that closing the app loses nothing: an
/// unfinished morning or evening, and a focus session.
class ProgressRepository {
  ProgressRepository(this._db);

  static const morning = 'morning';
  static const evening = 'evening';
  static const focus = 'focus';

  final AppDatabase _db;
  final Map<String, Map<String, Object?>> _held = {};

  Future<void> load() async {
    _held.clear();
    for (final row in await _db.select(_db.progressRows).get()) {
      _held[row.kind] = jsonDecode(row.body) as Map<String, Object?>;
    }
  }

  Map<String, Object?>? read(String kind) => _held[kind];

  Map<String, Map<String, Object?>> get all => Map.unmodifiable(_held);

  /// Unlike other repositories this remembers first and writes after, so that
  /// the next read is right while the write is still on its way.
  Future<void> save(String kind, Map<String, Object?> body) {
    _held[kind] = body;
    return _db
        .into(_db.progressRows)
        .insertOnConflictUpdate(
          ProgressRowsCompanion.insert(kind: kind, body: jsonEncode(body)),
        );
  }

  Future<void> clear(String kind) async {
    if (_held.remove(kind) == null) return;
    await (_db.delete(
      _db.progressRows,
    )..where((t) => t.kind.equals(kind))).go();
  }
}
