// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../app/today_state_machine.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/focus_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/visit_repository.dart';
import '../../domain/content/kitchen_counts.dart';
import '../../domain/models/day_record.dart';
import '../../domain/models/today_state.dart';
import '../../domain/models/visit.dart';
import '../../domain/rules/progress.dart';
import '../../l10n/kitchen_labels.dart';

/// The Kitchen tab (docs/CORE_LOOP_SPEC.md section 4): whose turn it is, and
/// what has been earned, all in words.
class KitchenViewModel extends ChangeNotifier {
  KitchenViewModel({
    required this._clock,
    required this._days,
    required this._visits,
    required this._settings,
    required this._focus,
    Duration tick = const Duration(seconds: 10),
  }) {
    for (final source in _sources) {
      source.addListener(notifyListeners);
    }
    _timer = Timer.periodic(tick, (_) => notifyListeners());
  }

  final ClockRepository _clock;
  final DayRepository _days;
  final VisitRepository _visits;
  final SettingsRepository _settings;
  final FocusRepository _focus;
  late final Timer _timer;

  List<Listenable> get _sources => [_clock, _days, _visits, _settings, _focus];

  DateTime get now => _clock.now();

  DateTime get _date => dayDateOf(now);

  DayRecord? get today => _days.dayFor(_date);

  /// For the widgets, which still follow the days.
  TodayState get state => todayStateFor(
    now: now,
    eveningMinutes: _settings.current.eveningMinutes,
    today: today,
  );

  Progress get _progress => _visits.progress;

  /// A focus session is under way, or has ended without being seen.
  bool get hasFocusSession => _focus.current != null;

  /// From the user's evening time until 03:59.
  bool get inEveningWindow =>
      minutesIntoDay(now.hour * 60 + now.minute) >=
      minutesIntoDay(_settings.current.eveningMinutes);

  bool get isDark => inEveningWindow;

  bool get morningDone => _progress.visitCounted(_date, VisitKind.morning);

  bool get eveningDone => _progress.visitCounted(_date, VisitKind.evening);

  /// "Make Toast" is offered in the morning window until the visit counts.
  bool get makeToastOffered => !inEveningWindow && !morningDone;

  /// "Make Cocoa" is offered in the evening window until the visit counts.
  bool get makeCocoaOffered => inEveningWindow && !eveningDone;

  String get greeting => switch (now.hour) {
    < 12 => strings.greetingMorning,
    < 17 => strings.greetingAfternoon,
    _ => strings.greetingEvening,
  };

  String get toastExpression => strings.expSleepy;

  String get cocoaExpression => strings.expCool;

  static String _list(Iterable<String> names) =>
      names.isEmpty ? strings.noneYet : names.join(', ');

  int get _kitchen => _progress.kitchen;

  String get kitchenLine =>
      strings.kitchenOf(kitchenName(_kitchen), _kitchen + 1, kitchenCount);

  String get kitchenDescriptionLine => kitchenDescription(_kitchen);

  String get shelvesLine =>
      strings.onTheShelves(_list(_progress.inThisKitchen.map(itemName)));

  String get broughtLine =>
      strings.broughtWithYou(_list(_progress.broughtWithYou.map(itemName)));

  String get growingLine => strings.growingNow(
    plantName(_progress.currentPlant),
    stageName(_progress.currentPlantStage),
    _progress.currentPlantStage,
    plantStages,
  );

  String get windowsillLine => strings.onTheWindowsill(
    _list([
      for (var i = 0; i < _progress.plantsOnWindowsill; i++) plantName(i),
    ]),
  );

  String get skyLine => strings.constellationStars(
    constellationName(_progress.currentConstellation),
    _progress.starsInCurrent,
    starsPerConstellation,
  );

  String get finishedLine => strings.constellationsFinished(
    _list([
      for (var i = 0; i < _progress.constellationsFinished; i++)
        constellationName(i),
    ]),
  );

  int get daysThisWeek => _progress.daysInWeekOf(_date);

  String get daysLine => strings.daysThisWeek(daysThisWeek);

  /// What comes next this week, and never anything about days not visited.
  String get nextLine => switch (daysThisWeek) {
    < 2 => strings.nextItemDay2,
    < 4 => strings.nextItemDay4,
    < specialWeekDay => strings.nextSpecial,
    _ => strings.weekSpecial,
  };

  /// Re-reads the clock, for example when the app returns to the foreground.
  void refresh() => notifyListeners();

  @override
  void dispose() {
    _timer.cancel();
    for (final source in _sources) {
      source.removeListener(notifyListeners);
    }
    super.dispose();
  }
}
