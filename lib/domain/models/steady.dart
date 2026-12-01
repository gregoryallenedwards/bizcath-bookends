// Copyright the BizCath contributors.

enum SteadyKind { breathe, ground, refocus, focus }

class SteadySession {
  const SteadySession({
    required this.kind,
    required this.lengthMinutes,
    required this.startedAt,
    required this.completed,
  });

  final SteadyKind kind;
  final int lengthMinutes;
  final DateTime startedAt;
  final bool completed;
}

enum BreathPhase { breatheIn, holdIn, breatheOut, holdOut }

/// Seconds for each phase of a breath.
enum BreathPattern {
  even([4, 0, 4, 0]),
  longerOut([4, 0, 6, 0]),
  box([4, 4, 4, 4]);

  const BreathPattern(this.seconds);

  final List<int> seconds;

  Duration get cycle => Duration(seconds: seconds.fold(0, (a, b) => a + b));
}
