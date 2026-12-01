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

/// A focus session as it is kept while under way.
class FocusSession {
  const FocusSession({
    required this.startedAt,
    required this.minutes,
    required this.workingOn,
    this.endsAt,
    this.held,
    this.finished = false,
  });

  factory FocusSession.fromJson(Map<String, Object?> json) => FocusSession(
    startedAt: DateTime.parse(json['startedAt']! as String),
    minutes: json['minutes']! as int,
    workingOn: json['workingOn']! as String,
    endsAt: DateTime.tryParse(json['endsAt'] as String? ?? ''),
    held: switch (json['heldMillis']) {
      final int millis => Duration(milliseconds: millis),
      _ => null,
    },
    finished: json['finished'] == true,
  );

  final DateTime startedAt;
  final int minutes;
  final String workingOn;

  /// When it ends, while running.
  final DateTime? endsAt;

  /// What is left, while paused.
  final Duration? held;
  final bool finished;

  bool get isPaused => held != null;

  Duration get length => Duration(minutes: minutes);

  Duration leftAt(DateTime now) {
    if (finished) return Duration.zero;
    final left = held ?? endsAt?.difference(now) ?? length;
    return left.isNegative ? Duration.zero : left;
  }

  FocusSession paused(Duration left) => _with(held: left);

  FocusSession resumed(DateTime endsAt) => _with(endsAt: endsAt);

  FocusSession ended() => _with(finished: true);

  FocusSession _with({DateTime? endsAt, Duration? held, bool? finished}) =>
      FocusSession(
        startedAt: startedAt,
        minutes: minutes,
        workingOn: workingOn,
        endsAt: endsAt,
        held: held,
        finished: finished ?? this.finished,
      );

  Map<String, Object?> toJson() => {
    'startedAt': startedAt.toIso8601String(),
    'minutes': minutes,
    'workingOn': workingOn,
    'endsAt': endsAt?.toIso8601String(),
    'heldMillis': held?.inMilliseconds,
    'finished': finished,
  };
}
