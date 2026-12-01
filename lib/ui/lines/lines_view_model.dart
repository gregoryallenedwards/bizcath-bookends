// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/foundation.dart';

import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/line_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/models/line.dart';
import '../../domain/models/note.dart';

enum LinesTab {
  saved,
  own,
  notes;

  String get label => switch (this) {
    saved => strings.linesSavedTab,
    own => strings.linesOwnTab,
    notes => strings.linesNotesTab,
  };
}

/// Screen L.
class LinesViewModel extends ChangeNotifier {
  LinesViewModel({
    required this._clock,
    required this._days,
    required this._lines,
    required this._settings,
  }) {
    for (final source in _sources) {
      source.addListener(notifyListeners);
    }
  }

  final ClockRepository _clock;
  final DayRepository _days;
  final LineRepository _lines;
  final SettingsRepository _settings;
  LinesTab _tab = LinesTab.saved;

  List<Listenable> get _sources => [_days, _lines, _settings];

  LinesTab get tab => _tab;

  List<Line> get saved => [
    for (final line in _lines.all)
      if (line.favourite) line,
  ];

  List<Line> get own => [
    for (final line in _lines.all)
      if (line.source == LineSource.own) line,
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  bool get useMyLines => _settings.current.useMyLines;

  /// Notes grouped by day, newest first.
  Map<DateTime, List<Note>> get notes {
    final grouped = <DateTime, List<Note>>{};
    for (final note in _days.notes) {
      grouped.putIfAbsent(note.date, () => []).add(note);
    }
    return grouped;
  }

  void setTab(LinesTab tab) {
    _tab = tab;
    notifyListeners();
  }

  Future<void> addOwn(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _lines.addOwn(trimmed, _clock.now());
  }

  /// An empty text changes nothing; deleting is its own action.
  Future<void> editOwn(Line line, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _lines.editOwn(line.id, trimmed);
  }

  Future<void> deleteOwn(Line line) => _lines.deleteOwn(line.id);

  Future<void> toggleSave(Line line) => _lines.toggleFavourite(line.id);

  Future<void> share(Line line) => _lines.share(line);

  Future<void> setUseMyLines(bool on) =>
      _settings.save(_settings.current.copyWith(useMyLines: on));

  @override
  void dispose() {
    for (final source in _sources) {
      source.removeListener(notifyListeners);
    }
    super.dispose();
  }
}
