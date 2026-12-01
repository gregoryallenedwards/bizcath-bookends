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
import '../../data/repositories/visit_repository.dart';
import '../../domain/content/suggestions.dart';
import '../../domain/content/words.dart';
import '../../domain/models/day_record.dart';
import '../../domain/models/feeling.dart';
import '../../domain/models/line.dart';
import '../../domain/models/progress.dart';
import '../../domain/models/visit.dart';
import '../../domain/rules/line_choice.dart';
import '../../l10n/strings.dart';
import '../common/check_in_draft.dart';

/// Making Toast (docs/CORE_LOOP_SPEC.md section 5): toast the bread, say how
/// you are, add butter, add jam, then see what happened. Until the rewards
/// are reached the answers are only a draft; the visit counts once they are.
class MorningViewModel extends ChangeNotifier {
  MorningViewModel({
    required this._clock,
    required this._days,
    required this._visits,
    required this._lines,
    required this._settings,
    required this._reminders,
    required this._drafts,
  }) : date = dayDateOf(_clock.now()) {
    _restore();
    _lines.addListener(notifyListeners);
  }

  /// The steps, in order.
  static const breadStep = 0;
  static const howAreYouStep = 1;
  static const butterStep = 2;
  static const jamStep = 3;
  static const rewardsStep = 4;

  /// Steps before the rewards, which count as "n of 5".
  static const stepCount = 5;

  final ClockRepository _clock;
  final DayRepository _days;
  final VisitRepository _visits;
  final LineRepository _lines;
  final SettingsRepository _settings;
  final ReminderRepository _reminders;
  final DraftRepository _drafts;
  String? _draftLineId;

  /// The day this morning belongs to, fixed when the flow opens.
  final DateTime date;

  final CheckInDraft checkIn = CheckInDraft();
  int _step = breadStep;
  bool _saving = false;
  bool _failed = false;
  VisitResult? _result;

  int get step => _step;

  /// The last try at saving did not work.
  bool get failed => _failed;

  bool get saving => _saving;

  /// What the rewards screen shows, once it is reached.
  VisitResult? get result => _result;

  List<Feeling> get feelings => _settings.current.visibleFeelings;

  String get question => wordsFor(date, toastQuestions);

  /// Toast's one encouraging sentence: the first of the reply to the feeling.
  String get encouragement => firstSentence(replyFor(checkIn.feeling).sentence);

  /// How Toast looks at this step, in words.
  String get expression => switch (_step) {
    breadStep => strings.expSleepy,
    howAreYouStep => strings.expWarm,
    butterStep => strings.expHappy,
    _ => strings.expBeaming,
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

  /// Toast the bread, add butter, add jam: on to the next step.
  void next() {
    if (_step >= jamStep) return;
    _step++;
    _changed();
  }

  /// Returns false on the first step and at the rewards, where back leaves
  /// the flow.
  bool back() {
    if (_step == breadStep || _step == rewardsStep) return false;
    _step--;
    _changed();
    return true;
  }

  void skipFeeling() {
    checkIn.clear();
    next();
  }

  Future<void> toggleSave() => _lines.toggleFavourite(_lineId);

  Future<void> share() => _lines.share(line);

  /// Keeps the morning and counts the visit, then shows what happened. False
  /// means it could not be saved and may be tried again.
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
    _result = _visits.progress.results.lastWhere(
      (r) => r.visit.day == date && r.visit.kind == VisitKind.morning,
    );
    _saving = false;
    _step = rewardsStep;
    notifyListeners();
    return true;
  }

  Future<void> _save() async {
    final at = _clock.now();
    await _days.save(
      DayRecord(
        date: date,
        morning: Morning(
          completedAt: at,
          checkIn: checkIn.toCheckIn(),
          lineId: _lineId,
          lineText: line.text,
        ),
        evening: _days.dayFor(date)?.evening,
      ),
    );
    await _visits.record(
      Visit(day: date, kind: VisitKind.morning, completedAt: at),
    );
  }

  void _changed() {
    _keep();
    notifyListeners();
  }

  /// Not on a day the debug menu is previewing, which stores nothing.
  void _keep() {
    if (_days.isPreview(date) || _visits.isPreview) return;
    _drafts.save(ProgressRepository.morning, date, {
      ...checkIn.toJson(),
      'step': _step,
      'lineId': _lineId,
    });
  }

  void _restore() {
    final draft = _drafts.read(ProgressRepository.morning, date);
    if (draft == null ||
        _visits.progress.visitCounted(date, VisitKind.morning)) {
      return;
    }
    checkIn.restore(draft);
    _step = (draft['step'] as int? ?? breadStep).clamp(breadStep, jamStep);
    _draftLineId = draft['lineId'] as String?;
  }

  @override
  void dispose() {
    _lines.removeListener(notifyListeners);
    super.dispose();
  }
}

/// Up to and including the first full stop, exclamation mark or question
/// mark.
String firstSentence(String text) {
  final end = text.indexOf(RegExp(r'[.!?]'));
  return end < 0 ? text : text.substring(0, end + 1);
}
