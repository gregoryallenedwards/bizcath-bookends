// Copyright the BizCath contributors.
import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/draft_repository.dart';
import '../../data/repositories/line_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/content/suggestions.dart';
import '../../domain/content/words.dart';
import '../../domain/models/day_record.dart';
import '../../domain/models/feeling.dart';
import '../../domain/models/line.dart';
import '../../domain/models/note.dart';
import '../../domain/rules/line_choice.dart';
import '../../domain/rules/note_templates.dart';
import '../common/check_in_draft.dart';

/// The suggestion showing is the goal unless the user chooses otherwise.
enum GoalChoice { suggestion, own, none }

/// Screens B, C and D. Until [finish] the answers are only a draft, kept so
/// that leaving the flow loses nothing.
class MorningViewModel extends ChangeNotifier {
  MorningViewModel({
    required this._clock,
    required this._days,
    required this._lines,
    required this._settings,
    required this._reminders,
    required this._drafts,
  }) : date = dayDateOf(_clock.now()) {
    _restore();
    _lines.addListener(notifyListeners);
  }

  final ClockRepository _clock;
  final DayRepository _days;
  final LineRepository _lines;
  final SettingsRepository _settings;
  final ReminderRepository _reminders;
  final DraftRepository _drafts;
  String? _draftLineId;

  /// The day this morning belongs to, fixed when the flow opens.
  final DateTime date;

  final CheckInDraft checkIn = CheckInDraft();
  int _step = 0;
  int _suggestion = 0;
  GoalChoice _choice = GoalChoice.suggestion;
  String _ownGoal = '';
  bool _saving = false;
  bool _failed = false;

  /// The last try at saving did not work.
  bool get failed => _failed;

  int get step => _step;
  GoalChoice get choice => _choice;
  String get ownGoal => _ownGoal;
  bool get saving => _saving;

  List<Feeling> get feelings => _settings.current.visibleFeelings;

  String get question => wordsFor(date, toastQuestions);

  String? get noteFromCocoa => _days
      .noteFor(DateTime(date.year, date.month, date.day - 1), NoteAuthor.cocoa)
      ?.text;

  FeelingReply get reply => replyFor(checkIn.feeling);

  String get suggestion =>
      reply.suggestions[_suggestion % reply.suggestions.length];

  String? get goal => switch (_choice) {
    GoalChoice.none => null,
    GoalChoice.suggestion => suggestion,
    GoalChoice.own => _ownGoal.trim().isEmpty ? null : _ownGoal.trim(),
  };

  late final String _lineId = _lines.byId(_draftLineId) != null
      ? _draftLineId!
      : chooseLine(
          date: date,
          lines: _lines.all,
          recentIds: _days.lineIdsBefore(date),
          useMyLines: _settings.current.useMyLines,
        ).id;

  Line get line => _lines.byId(_lineId)!;

  void setFeeling(Feeling? feeling) {
    if (feeling == checkIn.feeling) return;
    checkIn.feeling = feeling;
    // A different feeling brings different suggestions.
    _suggestion = 0;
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

  void next() {
    // "Next" with the suggestion showing takes it, even after "No goal today"
    // and back again.
    if (_step == 1 && _choice == GoalChoice.none) {
      _choice = GoalChoice.suggestion;
    }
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
    setFeeling(null);
    checkIn.clear();
    next();
  }

  void useSuggestion() => _choose(GoalChoice.suggestion);

  void writeOwn() => _choose(GoalChoice.own);

  /// Replaces the suggestion.
  void another() {
    _suggestion++;
    _choice = GoalChoice.suggestion;
    _changed();
  }

  void setOwnGoal(String text) {
    _ownGoal = text;
    _keep();
  }

  void noGoal() {
    _choice = GoalChoice.none;
    _step++;
    _changed();
  }

  Future<void> toggleSave() => _lines.toggleFavourite(_lineId);

  Future<void> share() => _lines.share(line);

  /// Saves the morning and the note Toast leaves for Cocoa. False means it
  /// could not be saved and may be tried again.
  Future<bool> finish() async {
    if (_saving) return false;
    _saving = true;
    _failed = false;
    notifyListeners();
    try {
      await _save();
    } on Exception {
      _saving = false;
      _failed = true;
      notifyListeners();
      return false;
    }
    await _drafts.clear(ProgressRepository.morning);
    // Only after a morning, never before. Android asks the user just once, so
    // calling this every time also covers an upgrade from an earlier build.
    await _reminders.requestPermission();
    return true;
  }

  Future<void> _save() async {
    final chosen = goal;
    await _days.save(
      DayRecord(
        date: date,
        morning: Morning(
          completedAt: _clock.now(),
          checkIn: checkIn.toCheckIn(),
          goal: chosen,
          goalSource: chosen == null
              ? GoalSource.none
              : _choice == GoalChoice.own
              ? GoalSource.own
              : GoalSource.suggested,
          lineId: _lineId,
          lineText: line.text,
        ),
        evening: _days.dayFor(date)?.evening,
      ),
      note: Note(
        date: date,
        from: NoteAuthor.toast,
        text: toastNote(
          firstName: _settings.current.firstName,
          feeling: checkIn.feeling,
          goal: chosen,
        ),
      ),
    );
  }

  void _choose(GoalChoice choice) {
    _choice = choice;
    _changed();
  }

  void _changed() {
    _keep();
    notifyListeners();
  }

  /// Not on a day the debug menu is previewing, which stores nothing.
  void _keep() {
    if (_days.isPreview(date)) return;
    _drafts.save(ProgressRepository.morning, date, {
      ...checkIn.toJson(),
      'step': _step,
      'suggestion': _suggestion,
      'choice': _choice.name,
      'ownGoal': _ownGoal,
      'lineId': _lineId,
    });
  }

  void _restore() {
    final draft = _drafts.read(ProgressRepository.morning, date);
    if (draft == null || (_days.dayFor(date)?.morningDone ?? false)) return;
    checkIn.restore(draft);
    _step = draft['step'] as int? ?? 0;
    _suggestion = draft['suggestion'] as int? ?? 0;
    _choice =
        GoalChoice.values.asNameMap()[draft['choice']] ?? GoalChoice.suggestion;
    _ownGoal = draft['ownGoal'] as String? ?? '';
    _draftLineId = draft['lineId'] as String?;
  }

  @override
  void dispose() {
    _lines.removeListener(notifyListeners);
    super.dispose();
  }
}
