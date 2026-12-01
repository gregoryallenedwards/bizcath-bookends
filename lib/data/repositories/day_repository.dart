// Copyright the BizCath contributors.
import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/foundation.dart';

import '../../domain/models/day_record.dart';
import '../../domain/models/note.dart';
import '../services/database.dart';
import 'day_mapping.dart';

/// Source of truth for days and the notes left on them. Everything is read
/// into memory by [load]; writes go to the database first.
class DayRepository extends ChangeNotifier {
  DayRepository(this._db);

  final AppDatabase _db;
  final Map<DateTime, DayRecord> _days = {};
  final Map<(DateTime, NoteAuthor), Note> _notes = {};

  // A preview is the debug menu's sample data: held in memory only, standing
  // in front of the stored data for its dates.
  final Map<DateTime, DayRecord?> _previewDays = {};
  final Map<(DateTime, NoteAuthor), Note> _previewNotes = {};

  Future<void> load() async {
    _days.clear();
    _notes.clear();
    _previewDays.clear();
    _previewNotes.clear();
    for (final row in await _db.select(_db.days).get()) {
      final record = dayFromRow(row);
      _days[record.date] = record;
    }
    for (final row in await _db.select(_db.notes).get()) {
      final note = Note(
        date: dateFromKey(row.dayDate),
        from: NoteAuthor.values.byName(row.author),
        text: row.body,
      );
      _notes[(note.date, note.from)] = note;
    }
    notifyListeners();
  }

  DayRecord? dayFor(DateTime date) =>
      _previewDays.containsKey(date) ? _previewDays[date] : _days[date];

  bool isPreview(DateTime date) => _previewDays.containsKey(date);

  /// What is really stored, whatever is being previewed.
  DayRecord? storedDayFor(DateTime date) => _days[date];

  Note? noteFor(DateTime date, NoteAuthor from) =>
      _previewDays.containsKey(date)
      ? _previewNotes[(date, from)]
      : _notes[(date, from)];

  /// Shows [days] in place of what is stored for those dates. Nothing is
  /// written, and saving to one of them stays in memory too.
  void preview(Map<DateTime, DayRecord?> days) {
    _previewDays
      ..clear()
      ..addAll(days);
    _previewNotes.clear();
    notifyListeners();
  }

  void endPreview() => preview(const {});

  /// Every recorded day, newest first.
  List<DayRecord> get all =>
      _days.values.toList()..sort((a, b) => b.date.compareTo(a.date));

  /// Every note, newest day first, Toast before Cocoa within a day.
  List<Note> get notes => _notes.values.toList()
    ..sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : a.from.index.compareTo(b.from.index);
    });

  /// Days with the morning or the evening done.
  int get daysShownUp => _days.values.where((day) => day.showedUp).length;

  /// Line ids used on the [days] days before [date].
  Set<String> lineIdsBefore(DateTime date, {int days = 14}) => {
    for (var back = 1; back <= days; back++)
      ?_days[DateTime(date.year, date.month, date.day - back)]?.morning?.lineId,
  };

  /// Saves a day and, with it, any note written at the same moment.
  /// [removeNoteFrom] deletes that day's note from that character.
  Future<void> save(
    DayRecord record, {
    Note? note,
    NoteAuthor? removeNoteFrom,
  }) async {
    final removed = removeNoteFrom == null
        ? null
        : (record.date, removeNoteFrom);
    if (_previewDays.containsKey(record.date)) {
      _previewDays[record.date] = record;
      if (removed != null) _previewNotes.remove(removed);
      if (note != null) _previewNotes[(note.date, note.from)] = note;
      notifyListeners();
      return;
    }
    await _db.transaction(() async {
      await _db.into(_db.days).insertOnConflictUpdate(rowFromDay(record));
      if (note != null) {
        await _db
            .into(_db.notes)
            .insertOnConflictUpdate(
              NotesCompanion.insert(
                dayDate: dateKey(note.date),
                author: note.from.name,
                body: note.text,
              ),
            );
      }
      if (removeNoteFrom != null) {
        await (_db.delete(_db.notes)..where(
              (t) =>
                  t.dayDate.equals(dateKey(record.date)) &
                  t.author.equals(removeNoteFrom.name),
            ))
            .go();
      }
    });
    _days[record.date] = record;
    if (removed != null) _notes.remove(removed);
    if (note != null) _notes[(note.date, note.from)] = note;
    notifyListeners();
  }

  Future<void> remove(DateTime date) async {
    await _db.transaction(() async {
      final key = dateKey(date);
      await (_db.delete(_db.days)..where((t) => t.date.equals(key))).go();
      await (_db.delete(_db.notes)..where((t) => t.dayDate.equals(key))).go();
    });
    _days.remove(date);
    _notes.removeWhere((key, _) => key.$1 == date);
    notifyListeners();
  }
}
