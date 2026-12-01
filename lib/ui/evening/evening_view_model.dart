// Copyright the BizCath contributors.
import '../../l10n/labels.dart';

import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/draft_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/visit_repository.dart';
import '../../domain/content/words.dart';
import '../../domain/models/day_record.dart';
import '../../domain/models/feeling.dart';
import '../../domain/models/progress.dart';
import '../../domain/models/visit.dart';
import '../../l10n/strings.dart';
import '../common/check_in_draft.dart';

/// Making Cocoa (docs/CORE_LOOP_SPEC.md section 6): warm the milk, say how you
/// are now, stir it in, add one good thing, then cream and a marshmallow.
/// Until the rewards are reached the answers are only a draft; the visit
/// counts once they are.
class EveningViewModel extends ChangeNotifier {
  EveningViewModel({
    required this._clock,
    required this._days,
    required this._visits,
    required this._settings,
    required this._drafts,
  }) : date = dayDateOf(_clock.now()) {
    _restore();
  }

  /// The steps, in order.
  static const milkStep = 0;
  static const howNowStep = 1;
  static const goodThingStep = 2;
  static const goodnightStep = 3;
  static const rewardsStep = 4;

  static const stepCount = 5;

  final ClockRepository _clock;
  final DayRepository _days;
  final VisitRepository _visits;
  final SettingsRepository _settings;
  final DraftRepository _drafts;

  /// The day this evening belongs to, fixed when the flow opens.
  final DateTime date;

  final CheckInDraft checkIn = CheckInDraft();
  int _step = milkStep;
  GoodKind? _goodKind;
  String _goodText = '';
  bool _saving = false;
  bool _failed = false;
  VisitResult? _result;

  int get step => _step;

  /// The last try at saving did not work.
  bool get failed => _failed;

  bool get saving => _saving;

  GoodKind? get goodKind => _goodKind;

  String get goodText => _goodText;

  /// What the rewards screen shows, once it is reached.
  VisitResult? get result => _result;

  List<Feeling> get feelings => _settings.current.visibleFeelings;

  String get question => wordsFor(date, cocoaQuestions);

  String get goodnight => wordsFor(date, goodnightWords);

  /// How Cocoa looks at this step, in words.
  String get expression => switch (_step) {
    milkStep => strings.expCool,
    howNowStep => strings.expWarming,
    goodThingStep => strings.expWarm,
    _ => strings.expCosy,
  };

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

  void setGoodKind(GoodKind? kind) {
    _goodKind = kind;
    _changed();
  }

  void setGoodText(String text) {
    _goodText = text;
    _keep();
  }

  /// Warm the milk, stir it in, add cream: on to the next step.
  void next() {
    if (_step >= goodnightStep) return;
    _step++;
    _changed();
  }

  /// Returns false on the first step and at the rewards, where back leaves
  /// the flow.
  bool back() {
    if (_step == milkStep || _step == rewardsStep) return false;
    _step--;
    _changed();
    return true;
  }

  void skipFeeling() {
    checkIn.clear();
    next();
  }

  void skipGoodThing() {
    _goodKind = null;
    _goodText = '';
    next();
  }

  /// Keeps the evening and counts the visit, then shows what happened. False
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
    await _drafts.clear(ProgressRepository.evening);
    _result = _visits.progress.results.lastWhere(
      (r) => r.visit.day == date && r.visit.kind == VisitKind.evening,
    );
    _saving = false;
    _step = rewardsStep;
    notifyListeners();
    return true;
  }

  Future<void> _save() async {
    final at = _clock.now();
    final goodThing = _goodThing;
    await _days.save(
      DayRecord(
        date: date,
        morning: _days.dayFor(date)?.morning,
        evening: Evening(
          completedAt: at,
          checkIn: checkIn.toCheckIn(),
          goodKind: goodThing == null ? null : _goodKind,
          goodText: _goodKind == GoodKind.own ? goodThing : null,
        ),
      ),
    );
    await _visits.record(
      Visit(
        day: date,
        kind: VisitKind.evening,
        completedAt: at,
        goodThing: goodThing,
      ),
    );
  }

  void _changed() {
    _keep();
    notifyListeners();
  }

  /// Not on a day the debug menu is previewing, which stores nothing.
  void _keep() {
    if (_days.isPreview(date) || _visits.isPreview) return;
    _drafts.save(ProgressRepository.evening, date, {
      ...checkIn.toJson(),
      'step': _step,
      'goodKind': _goodKind?.name,
      'goodText': _goodText,
    });
  }

  void _restore() {
    final draft = _drafts.read(ProgressRepository.evening, date);
    if (draft == null ||
        _visits.progress.visitCounted(date, VisitKind.evening)) {
      return;
    }
    checkIn.restore(draft);
    _step = (draft['step'] as int? ?? milkStep).clamp(milkStep, goodnightStep);
    _goodKind = GoodKind.values.asNameMap()[draft['goodKind']];
    _goodText = draft['goodText'] as String? ?? '';
  }
}
