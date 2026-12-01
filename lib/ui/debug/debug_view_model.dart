// Copyright the BizCath contributors.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/data_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/visit_repository.dart';
import '../../data/repositories/widget_repository.dart';
import '../../domain/models/day_record.dart';
import '../../domain/models/feeling.dart';
import '../../domain/models/today_state.dart';
import '../../domain/models/visit.dart';
import 'sample_data.dart';
import 'state_text.dart';

/// Which days get visits when days are simulated.
enum DayPattern {
  everyDay('Every day'),
  mornings('Mornings only'),
  evenings('Evenings only'),
  everyOtherDay('Every other day'),
  none('None');

  const DayPattern(this.label);

  final String label;
}

/// Debug builds only.
class DebugViewModel extends ChangeNotifier {
  DebugViewModel({
    required this._clock,
    required this._days,
    required this._visits,
    required this._settings,
    required this._data,
    required this._reminders,
    required this._widgets,
  }) {
    _clock.addListener(notifyListeners);
  }

  final ClockRepository _clock;
  final DayRepository _days;
  final VisitRepository _visits;
  final SettingsRepository _settings;
  final DataRepository _data;
  final ReminderRepository _reminders;
  final WidgetRepository _widgets;

  /// With this on, added and simulated visits are stored for real. Off, they
  /// only change what is shown, until the real clock is used again.
  bool useRealData = false;

  /// The day the next added visit is for, or null for the clock's day.
  DateTime? visitDay;

  void setUseRealData(bool on) {
    useRealData = on;
    notifyListeners();
  }

  void setVisitDay(DateTime? day) {
    visitDay = day == null ? null : DateTime(day.year, day.month, day.day);
    notifyListeners();
  }

  /// A counted visit on [visitDay], or on the clock's day.
  Future<void> addVisit(VisitKind kind) =>
      _add(visitDay ?? dayDateOf(now), kind);

  Future<void> _add(DateTime day, VisitKind kind) async {
    final minutes = kind == VisitKind.morning
        ? _settings.current.morningMinutes
        : _settings.current.eveningMinutes;
    final visit = Visit(
      day: day,
      kind: kind,
      completedAt: momentOn(day, minutes),
    );
    if (useRealData) {
      await _visits.record(visit);
    } else if (!_visits.shown.any((v) => v.day == day && v.kind == kind)) {
      _visits.preview([..._visits.shown, visit]);
    }
  }

  /// [days] days pass from the clock's day: visits on the days the pattern
  /// gives, then the clock moves to the morning after the last of them.
  Future<void> simulateDays(int days, DayPattern pattern) async {
    final first = dayDateOf(now);
    for (var i = 0; i < days; i++) {
      final day = DateTime(first.year, first.month, first.day + i);
      final both =
          pattern == DayPattern.everyDay ||
          (pattern == DayPattern.everyOtherDay && i.isEven);
      if (both || pattern == DayPattern.mornings) {
        await _add(day, VisitKind.morning);
      }
      if (both || pattern == DayPattern.evenings) {
        await _add(day, VisitKind.evening);
      }
    }
    _moveTo(days, _settings.current.morningMinutes);
  }

  /// The morning of the next Monday.
  void jumpToNextMonday() {
    final date = dayDateOf(now);
    _moveTo(8 - date.weekday, _settings.current.morningMinutes);
  }

  /// Everything calculated from the visits being shown, as text.
  String get stateText => progressStateText(_visits.progress, dayDateOf(now));

  DateTime get now => _clock.now();

  bool get isOverridden => _clock.isOverridden;

  void overrideClock(DateTime moment) => _clock.override(moment);

  /// Back to the real clock and the stored data.
  void useRealClock() {
    _days.endPreview();
    _visits.endPreview();
    _clock.clearOverride();
  }

  /// Moves the clock and leaves the data alone.
  void moveToThisEvening() => _moveTo(0, _settings.current.eveningMinutes);

  void moveToNextMorning() => _moveTo(1, _settings.current.morningMinutes);

  Future<void> fireReminder(ReminderKind kind) => _reminders.fireNow(kind);

  Future<void> refreshWidgets() => _widgets.refresh();

  Future<void> clearAll() => _data.deleteEverything();

  /// Fills only days that have nothing stored.
  Future<void> seedThirtyDays() =>
      seedSampleDays(_days, _visits, dayDateOf(now));

  /// Shows the first run again. The other settings stay as they are.
  Future<void> resetFirstRun() =>
      _settings.save(_settings.current.copyWith(firstRunDone: false));

  /// Moves the clock, and puts sample data in front of today's so that Today
  /// shows [state]. Nothing stored is read over or changed.
  void jumpTo(TodayState state) {
    final date = dayDateOf(_clock.systemNow());
    final settings = _settings.current;
    final morning = minutesIntoDay(settings.morningMinutes);
    final evening = minutesIntoDay(settings.eveningMinutes);
    final into = switch (state) {
      TodayState.beforeMorning => morning,
      TodayState.duringDay => (morning + evening) ~/ 2,
      TodayState.evening => evening,
      // An hour into the evening, still on the same day.
      TodayState.night => math.min(evening + 60, 24 * 60 - 1),
    };
    DateTime at(int minutesIn) =>
        DateTime(date.year, date.month, date.day, dayStartHour, minutesIn);

    final yesterday = DateTime(date.year, date.month, date.day - 1);
    _days.preview({
      // Yesterday evening, so "Last night you said" can be seen.
      if (_days.storedDayFor(yesterday) == null)
        yesterday: DayRecord(
          date: yesterday,
          evening: Evening(
            completedAt: yesterday,
            checkIn: const CheckIn(
              feeling: Feeling.calm,
              strength: Strength.aLittle,
            ),
          ),
        ),
      date: state == TodayState.beforeMorning
          ? null
          : DayRecord(
              date: date,
              morning: Morning(
                completedAt: at(morning),
                checkIn: const CheckIn(feeling: Feeling.hopeful),
                goal: 'a ten-minute walk',
                goalSource: GoalSource.suggested,
                lineId: 'toast-1',
              ),
              evening: state != TodayState.night
                  ? null
                  : Evening(
                      completedAt: at(into),
                      checkIn: const CheckIn(feeling: Feeling.tired),
                      outcome: GoalOutcome.partly,
                      goodKind: GoodKind.outside,
                    ),
            ),
    });
    _visits.preview([
      if (state != TodayState.beforeMorning)
        Visit(day: date, kind: VisitKind.morning, completedAt: at(morning)),
      if (state == TodayState.night)
        Visit(day: date, kind: VisitKind.evening, completedAt: at(into)),
    ]);
    _clock.override(at(into));
  }

  void _moveTo(int daysAhead, int minutesAfterMidnight) {
    final date = dayDateOf(now);
    _clock.override(
      momentOn(
        DateTime(date.year, date.month, date.day + daysAhead),
        minutesAfterMidnight,
      ),
    );
  }

  @override
  void dispose() {
    _clock.removeListener(notifyListeners);
    super.dispose();
  }
}
