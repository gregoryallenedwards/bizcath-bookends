// Copyright the BizCath contributors.
import '../../l10n/labels.dart';

import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/draft_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/content/words.dart';
import '../../domain/models/day_record.dart';
import '../../domain/models/feeling.dart';
import '../../domain/models/note.dart';
import '../../domain/rules/note_templates.dart';
import '../common/check_in_draft.dart';

/// Screens H, I and J. Until [closeDay] the answers are only a draft, kept so
/// that leaving the flow loses nothing.
class EveningViewModel extends ChangeNotifier {
  EveningViewModel({
    required this._clock,
    required this._days,
    required this._settings,
    required this._drafts,
  }) : date = dayDateOf(_clock.now()) {
    _restore();
  }

  final ClockRepository _clock;
  final DayRepository _days;
  final SettingsRepository _settings;
  final DraftRepository _drafts;

  /// The day this evening belongs to, fixed when the flow opens.
  final DateTime date;

  final CheckInDraft checkIn = CheckInDraft();
  int _step = 0;
  GoalOutcome? _outcome;
  GoodKind? _goodKind;
  String _goodText = '';
  String? _editedNote;
  bool _saving = false;
  bool _failed = false;

  /// The last try at saving did not work.
  bool get failed => _failed;

  int get step => _step;
  GoalOutcome? get outcome => _outcome;
  GoodKind? get goodKind => _goodKind;
  String get goodText => _goodText;
  bool get saving => _saving;

  List<Feeling> get feelings => _settings.current.visibleFeelings;

  String get question => wordsFor(date, cocoaQuestions);

  String get goodnight => wordsFor(date, goodnightWords);

  String? get goal => _days.dayFor(date)?.morning?.goal;

  /// "hopeful · a little", or null with no morning check-in.
  String? get thisMorning {
    final checkIn = _days.dayFor(date)?.morning?.checkIn;
    return feelingLabel(checkIn?.feeling, checkIn?.strength);
  }

  String? get _goodThing {
    final text = _goodText.trim();
    return switch (_goodKind) {
      null => null,
      GoodKind.own => text.isEmpty ? null : text,
      final kind => kind.label,
    };
  }

  /// The note for Toast: the user's wording if they changed it.
  String get note =>
      _editedNote ??
      cocoaNote(
        firstName: _settings.current.firstName,
        feeling: checkIn.feeling,
        goal: goal,
        outcome: _outcome,
        goodThing: _goodThing,
      );

  void setFeeling(Feeling? feeling) {
    checkIn.feeling = feeling;
    _changed();
  }

  void setStrength(Strength? strength) {
    checkIn.strength = strength;
    _changed();
  }

  void setWhy(String why) {
    checkIn.why = why;
    _keep();
  }

  void setOutcome(GoalOutcome? outcome) {
    _outcome = outcome;
    _changed();
  }

  void setGoodKind(GoodKind? kind) {
    _goodKind = kind;
    _changed();
  }

  void setGoodText(String text) {
    _goodText = text;
    _keep();
  }

  /// Once edited, the note stays as the user wrote it.
  void editNote(String text) {
    _editedNote = text;
    _keep();
  }

  void next() {
    _step++;
    _changed();
  }

  /// Returns false on the first step, where back leaves the flow.
  bool back() {
    if (_step == 0) return false;
    _step--;
    _changed();
    return true;
  }

  void skipFeeling() {
    checkIn.clear();
    next();
  }

  void skipDay() {
    _outcome = null;
    _goodKind = null;
    _goodText = '';
    next();
  }

  /// Saves the evening and the note Cocoa leaves for Toast. False means it
  /// could not be saved and may be tried again.
  Future<bool> closeDay() async {
    if (_saving) return false;
    _saving = true;
    _failed = false;
    notifyListeners();
    try {
      await _save();
      await _drafts.clear(ProgressRepository.evening);
      return true;
    } on Exception {
      _saving = false;
      _failed = true;
      notifyListeners();
      return false;
    }
  }

  Future<void> _save() async {
    final text = note.trim();
    final goodThing = _goodThing;
    await _days.save(
      DayRecord(
        date: date,
        morning: _days.dayFor(date)?.morning,
        evening: Evening(
          completedAt: _clock.now(),
          checkIn: checkIn.toCheckIn(),
          outcome: goal == null ? null : _outcome,
          goodKind: goodThing == null ? null : _goodKind,
          goodText: _goodKind == GoodKind.own ? goodThing : null,
        ),
      ),
      note: text.isEmpty
          ? null
          : Note(date: date, from: NoteAuthor.cocoa, text: text),
      // A note the user cleared is not kept.
      removeNoteFrom: text.isEmpty ? NoteAuthor.cocoa : null,
    );
  }

  /// Keeps the draft. A note not yet edited is rebuilt from the answers.
  void _changed() {
    _keep();
    notifyListeners();
  }

  /// Not on a day the debug menu is previewing, which stores nothing.
  void _keep() {
    if (_days.isPreview(date)) return;
    _drafts.save(ProgressRepository.evening, date, {
      ...checkIn.toJson(),
      'step': _step,
      'outcome': _outcome?.name,
      'goodKind': _goodKind?.name,
      'goodText': _goodText,
      'note': _editedNote,
    });
  }

  void _restore() {
    final draft = _drafts.read(ProgressRepository.evening, date);
    if (draft == null || (_days.dayFor(date)?.eveningDone ?? false)) return;
    checkIn.restore(draft);
    _step = draft['step'] as int? ?? 0;
    _outcome = GoalOutcome.values.asNameMap()[draft['outcome']];
    _goodKind = GoodKind.values.asNameMap()[draft['goodKind']];
    _goodText = draft['goodText'] as String? ?? '';
    _editedNote = draft['note'] as String?;
  }
}
