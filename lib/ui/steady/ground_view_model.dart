// Copyright the BizCath contributors.
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/steady_repository.dart';
import '../../domain/models/steady.dart';

const groundPrompts = [
  'Notice five things you can see.',
  'Notice four things you can feel.',
  'Notice three things you can hear.',
  'Notice two things you can smell.',
  'Notice one thing you can taste.',
];

/// Screen F2. The chosen length sets how long each prompt stays.
class GroundViewModel extends ChangeNotifier {
  GroundViewModel({
    required ClockRepository clock,
    required this._steady,
    required this.minutes,
  }) : _startedAt = clock.now() {
    _schedule();
  }

  final SteadyRepository _steady;
  final int minutes;
  final DateTime _startedAt;
  Timer? _timer;
  int _index = 0;
  bool _recorded = false;

  Duration get pace => Duration(seconds: minutes * 60 ~/ groundPrompts.length);
  int get index => _index;
  bool get done => _index >= groundPrompts.length;
  String get prompt => done ? 'That was all five.' : groundPrompts[_index];

  void next() {
    if (done) return;
    _index++;
    _timer?.cancel();
    if (done) {
      _record(completed: true);
    } else {
      _schedule();
    }
    notifyListeners();
  }

  void _schedule() => _timer = Timer(pace, next);

  void _record({required bool completed}) {
    if (_recorded) return;
    _recorded = true;
    _steady.add(
      SteadySession(
        kind: SteadyKind.ground,
        lengthMinutes: minutes,
        startedAt: _startedAt,
        completed: completed,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _record(completed: done);
    super.dispose();
  }
}
