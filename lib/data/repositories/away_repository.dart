// Copyright the BizCath contributors.
import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import 'clock_repository.dart';
import 'day_mapping.dart';
import 'progress_repository.dart';
import 'visit_repository.dart';

/// Being away for a while (docs/CORE_LOOP_SPEC.md section 12). After a week
/// with no visit the reminders pause by themselves and, on return, Toast or
/// Cocoa says hello once. Nothing is ever said about how long it has been.
class AwayRepository extends ChangeNotifier {
  AwayRepository({
    required this._progress,
    required this._visits,
    required this._clock,
  }) {
    _visits.addListener(notifyListeners);
    _clock.addListener(notifyListeners);
  }

  static const kind = 'away';

  /// Days with no visit after which the reminders pause and the hello shows.
  static const daysAway = 7;

  final ProgressRepository _progress;
  final VisitRepository _visits;
  final ClockRepository _clock;

  DateTime get _today => dayDateOf(_clock.now());

  DateTime? _date(String field) {
    final value = _progress.read(kind)?[field];
    return value is String ? dateFromKey(value) : null;
  }

  DateTime? get _lastVisit => _visits.storedProgress.lastVisitDay;

  /// The day the days away are counted from: the last visit, or the day the
  /// reminders were switched back on, whichever is later.
  DateTime? get _anchor {
    final last = _lastVisit;
    final resumed = _date('resumedOn');
    if (last == null) return null;
    return resumed != null && resumed.isAfter(last) ? resumed : last;
  }

  /// The first day on which the reminders stay quiet, or null if they never
  /// have. Not before anyone has visited.
  DateTime? get pausedFrom {
    final anchor = _anchor;
    return anchor == null
        ? null
        : DateTime(anchor.year, anchor.month, anchor.day + daysAway + 1);
  }

  bool get remindersPaused {
    final from = pausedFrom;
    return from != null && !_today.isBefore(from);
  }

  /// Switches the reminders back on without waiting for a visit.
  Future<void> resumeReminders() async {
    final today = _today;
    await _progress.save(kind, {
      ...?_progress.read(kind),
      'resumedOn': dateKey(today),
    });
    notifyListeners();
  }

  /// True once after a long time away, until it is acknowledged or the next
  /// visit counts.
  bool get welcomeBack {
    final last = _lastVisit;
    if (last == null) return false;
    final away = _today.difference(last).inDays;
    final seen = _date('welcomedFor');
    return away > daysAway && seen != last;
  }

  /// Said once: the hello is not shown again for this return.
  Future<void> welcomed() async {
    final last = _lastVisit;
    if (last == null || !welcomeBack) return;
    await _progress.save(kind, {
      ...?_progress.read(kind),
      'welcomedFor': dateKey(last),
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _visits.removeListener(notifyListeners);
    _clock.removeListener(notifyListeners);
    super.dispose();
  }
}
