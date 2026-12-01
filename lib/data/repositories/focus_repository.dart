// Copyright the BizCath contributors.
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/steady.dart';
import '../services/platform_service.dart';
import 'clock_repository.dart';
import 'progress_repository.dart';
import 'steady_repository.dart';

/// The running focus session. It is stored, so it goes on whatever screen is
/// showing, and is still there if the app is closed or the phone restarts.
class FocusRepository extends ChangeNotifier {
  FocusRepository({
    required this._clock,
    required this._progress,
    required this._steady,
    required this._platform,
  });

  final ClockRepository _clock;
  final ProgressRepository _progress;
  final SteadyRepository _steady;
  final PlatformService _platform;

  FocusSession? _current;
  Timer? _timer;

  /// Running, paused, or ended and not yet seen. Null if there is none.
  FocusSession? get current => _current;

  Duration get left => _current?.leftAt(_clock.systemNow()) ?? Duration.zero;

  /// After the progress repository has loaded.
  Future<void> load() async {
    _timer?.cancel();
    final stored = _progress.read(ProgressRepository.focus);
    _current = stored == null ? null : FocusSession.fromJson(stored);
    // It may have ended while the app was closed. The alarm has said so.
    if (_isDue) await _complete();
    _schedule();
    notifyListeners();
  }

  Future<void> start({required int minutes, required String workingOn}) async {
    final session = FocusSession(
      startedAt: _clock.now(),
      minutes: minutes,
      workingOn: workingOn,
      endsAt: _clock.systemNow().add(Duration(minutes: minutes)),
    );
    await _keep(session);
    await _platform.showFocus(left, paused: false);
  }

  Future<void> togglePause() async {
    final session = _current;
    if (session == null || session.finished) return;
    final held = session.held;
    await _keep(
      held == null
          ? session.paused(left)
          : session.resumed(_clock.systemNow().add(held)),
    );
    await _platform.showFocus(left, paused: _current!.isPaused);
  }

  /// Stopped early: no notification, now or later.
  Future<void> stop() async {
    final session = _current;
    if (session == null || session.finished) return;
    await _forget();
    await _record(session, completed: false);
    await _platform.hideFocus();
  }

  /// The end has been seen on screen.
  Future<void> dismiss() async {
    if (_current?.finished ?? false) await _forget();
  }

  /// Ends the session if its time is up.
  Future<void> check() async {
    if (!_isDue) return;
    await _complete();
    // Says so if the app is not on screen.
    await _platform.finishFocus();
  }

  bool get _isDue {
    final session = _current;
    return session != null &&
        !session.finished &&
        !session.isPaused &&
        left == Duration.zero;
  }

  Future<void> _complete() async {
    final session = _current!;
    await _keep(session.ended());
    await _record(session, completed: true);
  }

  Future<void> _keep(FocusSession session) async {
    _current = session;
    _schedule();
    final saved = _progress.save(ProgressRepository.focus, session.toJson());
    notifyListeners();
    await saved;
  }

  Future<void> _forget() async {
    _current = null;
    _timer?.cancel();
    final cleared = _progress.clear(ProgressRepository.focus);
    notifyListeners();
    await cleared;
  }

  void _schedule() {
    _timer?.cancel();
    final session = _current;
    if (session == null || session.finished || session.isPaused) return;
    _timer = Timer(left, check);
  }

  Future<void> _record(FocusSession session, {required bool completed}) =>
      _steady.add(
        SteadySession(
          kind: SteadyKind.focus,
          lengthMinutes: session.minutes,
          startedAt: session.startedAt,
          completed: completed,
        ),
      );

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
