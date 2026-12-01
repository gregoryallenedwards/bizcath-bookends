// Copyright the BizCath contributors.
//
// Section 9.5 of the spec: "What we've noticed". Plain words, never numbers.
import '../../l10n/strings.dart';
import '../models/day_record.dart';
import 'tones.dart';

const _daysNeeded = 14;
const _groupNeeded = 6;

/// A positive result means the first group felt lighter; null means the
/// difference is not clear enough to mention.
int? _clearDifference(List<int> first, List<int> second) {
  if (first.length < _groupNeeded || second.length < _groupNeeded) return null;
  double mean(List<int> tones) => tones.reduce((a, b) => a + b) / tones.length;
  final difference = mean(second) - mean(first);
  return difference.abs() >= 1 ? difference.sign.toInt() : null;
}

/// Only ever names what went with the better days: [first] describes the
/// samples marked true, [second] the others.
String? _compare(
  Iterable<(bool, int)> samples, {
  required String Function(Object) sentence,
  required String first,
  required String second,
}) {
  final direction = _clearDifference(
    [
      for (final s in samples)
        if (s.$1) s.$2,
    ],
    [
      for (final s in samples)
        if (!s.$1) s.$2,
    ],
  );
  if (direction == null) return null;
  return sentence(direction > 0 ? first : second);
}

/// At most two sentences.
List<String> noticedPatterns(List<DayRecord> days) {
  final both = [
    for (final day in days)
      if (day.morningDone && day.eveningDone) day,
  ];
  if (both.length < _daysNeeded) return const [];
  final byDate = {for (final day in days) day.date: day};

  final outside = _compare(
    [
      for (final day in days)
        if (toneOf(day.evening?.checkIn.feeling) case final tone?)
          (day.evening!.goodKind == GoodKind.outside, tone),
    ],
    sentence: strings.eveningsCalmer,
    first: strings.patternOutside,
    second: strings.patternStayedIn,
  );

  final goal = _compare(
    [
      for (final day in days)
        if (toneOf(day.evening?.checkIn.feeling) case final tone?)
          if (day.evening!.outcome == GoalOutcome.did ||
              day.evening!.outcome == GoalOutcome.partly)
            (true, tone)
          else if (day.morning != null && day.morning!.goal == null)
            (false, tone),
    ],
    sentence: strings.eveningsCalmer,
    first: strings.patternGoal,
    second: strings.patternNoGoal,
  );

  bool late(DateTime at) => at.hour >= 23 || at.hour < 4;
  final lateNights = _compare(
    [
      for (final day in days)
        if (byDate[DateTime(day.date.year, day.date.month, day.date.day - 1)]
                ?.evening
            case final evening?)
          if (toneOf(day.morning?.checkIn.feeling) case final tone?)
            (late(evening.completedAt), tone),
    ],
    sentence: strings.morningsBrighter,
    first: strings.patternLater,
    second: strings.patternEarlier,
  );

  return [?outside, ?goal, ?lateNights].take(2).toList();
}
