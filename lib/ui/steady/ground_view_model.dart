// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/steady_repository.dart';
import '../../domain/models/steady.dart';

List<String> get groundPrompts => [
  strings.groundPrompt1,
  strings.groundPrompt2,
  strings.groundPrompt3,
  strings.groundPrompt4,
  strings.groundPrompt5,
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
  String get prompt => done ? strings.groundDone : groundPrompts[_index];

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

  /// To the prompt before. False on the first, where back leaves.
  bool back() {
    if (_index == 0) return false;
    _index--;
    _timer?.cancel();
    _schedule();
    notifyListeners();
    return true;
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
