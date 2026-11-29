// Copyright the BizCath contributors.
import '../models/steady.dart';

class BreathMoment {
  const BreathMoment(this.phase, this.second, this.size);

  final BreathPhase phase;

  /// Which second of the phase, counting from 1.
  final int second;

  /// How full the breath is, from 0 to 1.
  final double size;
}

BreathMoment breathAt(BreathPattern pattern, Duration sinceStart) {
  var left =
      sinceStart.inMicroseconds %
      pattern.cycle.inMicroseconds /
      Duration.microsecondsPerSecond;
  for (final phase in BreathPhase.values) {
    final length = pattern.seconds[phase.index];
    if (left < length) {
      final part = left / length;
      final size = switch (phase) {
        BreathPhase.breatheIn => part,
        BreathPhase.holdIn => 1.0,
        BreathPhase.breatheOut => 1 - part,
        BreathPhase.holdOut => 0.0,
      };
      return BreathMoment(phase, left.floor() + 1, size);
    }
    left -= length;
  }
  return const BreathMoment(BreathPhase.breatheIn, 1, 0);
}
