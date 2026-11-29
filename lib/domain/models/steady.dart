// Copyright the BizCath contributors.

enum SteadyKind {
  breathe('Breathe'),
  ground('Ground yourself'),
  refocus('Refocus'),
  focus('Focus session');

  const SteadyKind(this.label);

  final String label;
}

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

enum BreathPhase {
  breatheIn('breathe in'),
  holdIn('hold'),
  breatheOut('breathe out'),
  holdOut('hold');

  const BreathPhase(this.words);

  final String words;
}

/// Seconds for each phase of a breath.
enum BreathPattern {
  even('Even', [4, 0, 4, 0]),
  longerOut('Longer out', [4, 0, 6, 0]),
  box('Box', [4, 4, 4, 4]);

  const BreathPattern(this.label, this.seconds);

  final String label;
  final List<int> seconds;

  Duration get cycle => Duration(seconds: seconds.fold(0, (a, b) => a + b));
}
