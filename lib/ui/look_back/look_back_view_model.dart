// Copyright the BizCath contributors.
import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../domain/models/day_record.dart';
import '../../domain/rules/patterns.dart';
import '../common/date_labels.dart';

enum LookBackPeriod {
  week('Week'),
  month('Month'),
  year('Year');

  const LookBackPeriod(this.label);

  final String label;
}

/// Screen K: the current week, month or year.
class LookBackViewModel extends ChangeNotifier {
  LookBackViewModel({required this._clock, required this._days}) {
    _clock.addListener(notifyListeners);
    _days.addListener(notifyListeners);
  }

  final ClockRepository _clock;
  final DayRepository _days;
  LookBackPeriod _period = LookBackPeriod.month;

  LookBackPeriod get period => _period;

  DateTime get today => dayDateOf(_clock.now());

  String get title => switch (_period) {
    LookBackPeriod.week => 'This week',
    LookBackPeriod.month => monthName(today.month),
    LookBackPeriod.year => '${today.year}',
  };

  DateTime get _first => switch (_period) {
    LookBackPeriod.week => DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    ),
    LookBackPeriod.month => DateTime(today.year, today.month),
    LookBackPeriod.year => DateTime(today.year),
  };

  DateTime get _afterLast => switch (_period) {
    LookBackPeriod.week => DateTime(_first.year, _first.month, _first.day + 7),
    LookBackPeriod.month => DateTime(today.year, today.month + 1),
    LookBackPeriod.year => DateTime(today.year + 1),
  };

  DayRecord? dayFor(DateTime date) => _days.dayFor(date);

  /// The days of the period that have something in them, newest first.
  List<DayRecord> get listed => [
    for (final day in _days.all)
      if (day.showedUp &&
          !day.date.isBefore(_first) &&
          day.date.isBefore(_afterLast))
        day,
  ];

  List<String> get noticed => noticedPatterns(_days.all);

  void setPeriod(LookBackPeriod period) {
    _period = period;
    notifyListeners();
  }

  @override
  void dispose() {
    _clock.removeListener(notifyListeners);
    _days.removeListener(notifyListeners);
    super.dispose();
  }
}
