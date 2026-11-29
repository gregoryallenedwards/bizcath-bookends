// Copyright the BizCath contributors.
import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/steady_repository.dart';
import '../../domain/models/steady.dart';
import 'breathe_view_model.dart';

enum RefocusStep { breathe, comingBack, offYouGo }

/// Screen F3. What is typed here is never stored.
class RefocusViewModel extends ChangeNotifier {
  RefocusViewModel({
    required this._clock,
    required this._days,
    required this._steady,
    required this.minutes,
    required BreatheViewModel Function(Duration length) createBreath,
  }) : _startedAt = _clock.now() {
    // 30, 60 or 90 seconds for 1, 3 or 5 minutes.
    breath = createBreath(
      Duration(
        seconds: switch (minutes) {
          1 => 30,
          3 => 60,
          _ => 90,
        },
      ),
    );
    breath.addListener(_breathChanged);
  }

  final ClockRepository _clock;
  final DayRepository _days;
  final SteadyRepository _steady;
  final int minutes;
  final DateTime _startedAt;
  late final BreatheViewModel breath;
  RefocusStep _step = RefocusStep.breathe;
  bool _recorded = false;

  RefocusStep get step => _step;

  String? get goal => _days.dayFor(dayDateOf(_clock.now()))?.morning?.goal;

  void toQuestion() {
    breath.removeListener(_breathChanged);
    breath.stop();
    _step = RefocusStep.comingBack;
    notifyListeners();
  }

  void finish() {
    _step = RefocusStep.offYouGo;
    _record(completed: true);
    notifyListeners();
  }

  void _breathChanged() {
    if (breath.finished) {
      toQuestion();
    } else {
      notifyListeners();
    }
  }

  void _record({required bool completed}) {
    if (_recorded) return;
    _recorded = true;
    _steady.add(
      SteadySession(
        kind: SteadyKind.refocus,
        lengthMinutes: minutes,
        startedAt: _startedAt,
        completed: completed,
      ),
    );
  }

  @override
  void dispose() {
    breath.removeListener(_breathChanged);
    breath.dispose();
    _record(completed: _step == RefocusStep.offYouGo);
    super.dispose();
  }
}
