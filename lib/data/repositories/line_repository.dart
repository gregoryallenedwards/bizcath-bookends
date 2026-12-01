// Copyright the BizCath contributors.
import '../../l10n/labels.dart';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../domain/content/lines.dart';
import '../../domain/models/day_record.dart' show Morning;
import '../../domain/models/line.dart' as model;
import '../services/database.dart';
import '../services/share_service.dart';

/// Source of truth for lines. The placeholder lines are added on first load.
class LineRepository extends ChangeNotifier {
  LineRepository(this._db, this._share);

  final AppDatabase _db;
  final ShareService _share;
  final Map<String, model.Line> _lines = {};

  Future<void> load() async {
    await _db.batch(
      (batch) => batch.insertAll(
        _db.lines,
        placeholderLines.map(_row),
        mode: InsertMode.insertOrIgnore,
      ),
    );
    // The app's own lines take their current wording, not what an earlier
    // build stored.
    final builtIn = {for (final line in placeholderLines) line.id: line};
    _lines.clear();
    for (final row in await _db.select(_db.lines).get()) {
      _lines[row.id] = model.Line(
        id: row.id,
        text: builtIn[row.id]?.text ?? row.body,
        source: model.LineSource.values.byName(row.source),
        author: row.author,
        work: row.work,
        year: row.year,
        checkedSource: row.checkedSource,
        favourite: row.favourite,
        createdAt: row.createdAt,
      );
    }
    notifyListeners();
  }

  List<model.Line> get all => List.unmodifiable(_lines.values);

  model.Line? byId(String? id) => id == null ? null : _lines[id];

  /// The line as it was shown that morning. Editing or deleting an own line
  /// later does not change it.
  model.Line? shownOn(Morning? morning) {
    final id = morning?.lineId;
    if (id == null) return null;
    final current = _lines[id];
    final text = morning!.lineText;
    if (text == null) return current;
    return current?.withText(text) ??
        // Only the user's own lines can be deleted.
        model.Line(
          id: id,
          text: text,
          source: model.LineSource.own,
          createdAt: morning.completedAt,
        );
  }

  Future<void> toggleFavourite(String id) async {
    final line = _lines[id];
    if (line == null) return;
    final changed = line.withFavourite(!line.favourite);
    await _db.into(_db.lines).insertOnConflictUpdate(_row(changed));
    _lines[id] = changed;
    notifyListeners();
  }

  Future<void> addOwn(String text, DateTime createdAt) async {
    final line = model.Line(
      id: 'own-${createdAt.microsecondsSinceEpoch}',
      text: text,
      source: model.LineSource.own,
      createdAt: createdAt,
    );
    await _db.into(_db.lines).insertOnConflictUpdate(_row(line));
    _lines[line.id] = line;
    notifyListeners();
  }

  /// Only the user's own lines can be changed or removed.
  Future<void> editOwn(String id, String text) async {
    final line = _lines[id];
    if (line == null || line.source != model.LineSource.own) return;
    final changed = line.withText(text);
    await _db.into(_db.lines).insertOnConflictUpdate(_row(changed));
    _lines[id] = changed;
    notifyListeners();
  }

  Future<void> deleteOwn(String id) async {
    if (_lines[id]?.source != model.LineSource.own) return;
    await (_db.delete(_db.lines)..where((row) => row.id.equals(id))).go();
    _lines.remove(id);
    notifyListeners();
  }

  Future<void> share(model.Line line) => _share.shareText(line.shareText);

  LinesCompanion _row(model.Line line) => LinesCompanion.insert(
    id: line.id,
    body: line.text,
    source: line.source.name,
    author: Value(line.author),
    work: Value(line.work),
    year: Value(line.year),
    checkedSource: Value(line.checkedSource),
    favourite: Value(line.favourite),
    createdAt: line.createdAt,
  );
}
