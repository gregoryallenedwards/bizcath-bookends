// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../domain/models/day_record.dart';
import '../../domain/rules/patterns.dart';
import '../common/date_labels.dart';

enum LookBackPeriod {
  week,
  month,
  year;

  String get label => switch (this) {
    week => strings.periodWeek,
    month => strings.periodMonth,
    year => strings.periodYear,
  };

  String get previousLabel => switch (this) {
    week => strings.previousWeek,
    month => strings.previousMonth,
    year => strings.previousYear,
  };

  String get nextLabel => switch (this) {
    week => strings.nextWeek,
    month => strings.nextMonth,
    year => strings.nextYear,
  };
}

/// Screen K: a week, month or year, back to the first stored day.
class LookBackViewModel extends ChangeNotifier {
  LookBackViewModel({required this._clock, required this._days}) {
    _clock.addListener(notifyListeners);
    _days.addListener(notifyListeners);
  }

  final ClockRepository _clock;
  final DayRepository _days;
  LookBackPeriod _period = LookBackPeriod.month;

  LookBackPeriod get period => _period;

  /// How many periods before the current one is showing.
  int _back = 0;

  DateTime get today => dayDateOf(_clock.now());

  String get title => switch (_period) {
    LookBackPeriod.week when _back == 0 => strings.thisWeek,
    LookBackPeriod.week => _weekTitle,
    LookBackPeriod.month when first.year == today.year => monthName(
      first.month,
    ),
    LookBackPeriod.month => strings.titleAndYear(
      monthName(first.month),
      first.year,
    ),
    LookBackPeriod.year => '${first.year}',
  };

  /// "16–22 November", or "29 December – 4 January" across a year end.
  String get _weekTitle {
    final last = DateTime(first.year, first.month, first.day + 6);
    final range = first.month == last.month
        ? strings.weekSameMonth(first.day, last.day, monthName(last.month))
        : strings.weekTwoMonths(
            first.day,
            monthName(first.month),
            last.day,
            monthName(last.month),
          );
    return last.year == today.year || first.year != last.year
        ? range
        : strings.titleAndYear(range, last.year);
  }

  /// The first date of the period showing.
  DateTime get first => switch (_period) {
    LookBackPeriod.week => DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1) - 7 * _back,
    ),
    LookBackPeriod.month => DateTime(today.year, today.month - _back),
    LookBackPeriod.year => DateTime(today.year - _back),
  };

  DateTime get _afterLast => switch (_period) {
    LookBackPeriod.week => DateTime(first.year, first.month, first.day + 7),
    LookBackPeriod.month => DateTime(first.year, first.month + 1),
    LookBackPeriod.year => DateTime(first.year + 1),
  };

  /// True while there is something stored before the period showing.
  bool get canGoBack =>
      _days.all.any((day) => day.showedUp && day.date.isBefore(first));

  bool get canGoForward => _back > 0;

  void previous() {
    if (!canGoBack) return;
    _back++;
    notifyListeners();
  }

  void next() {
    if (!canGoForward) return;
    _back--;
    notifyListeners();
  }

  DayRecord? dayFor(DateTime date) => _days.dayFor(date);

  /// The days of the period that have something in them, newest first.
  List<DayRecord> get listed => [
    for (final day in _days.all)
      if (day.showedUp &&
          !day.date.isBefore(first) &&
          day.date.isBefore(_afterLast))
        day,
  ];

  List<String> get noticed => noticedPatterns(_days.all);

  void setPeriod(LookBackPeriod period) {
    _period = period;
    _back = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _clock.removeListener(notifyListeners);
    _days.removeListener(notifyListeners);
    super.dispose();
  }
}
