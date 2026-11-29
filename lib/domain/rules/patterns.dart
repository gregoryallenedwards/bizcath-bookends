// Copyright the BizCath contributors.
//
// Section 9.5 of the spec: "What we've noticed". Plain words, never numbers.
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

String _word(int direction) => direction > 0 ? 'calmer' : 'heavier';

String? _compare(
  Iterable<(bool, int)> samples,
  String Function(String word) sentence,
) {
  final first = [
    for (final s in samples)
      if (s.$1) s.$2,
  ];
  final second = [
    for (final s in samples)
      if (!s.$1) s.$2,
  ];
  final direction = _clearDifference(first, second);
  return direction == null ? null : sentence(_word(direction));
}

/// At most two sentences.
List<String> noticedPatterns(List<DayRecord> days) {
  final both = [
    for (final day in days)
      if (day.morningDone && day.eveningDone) day,
  ];
  if (both.length < _daysNeeded) return const [];
  final byDate = {for (final day in days) day.date: day};

  final outside = _compare([
    for (final day in days)
      if (toneOf(day.evening?.checkIn.feeling) case final tone?)
        (day.evening!.goodKind == GoodKind.outside, tone),
  ], (word) => 'Evenings were $word on days you went outside.');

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
    (word) =>
        'Evenings were $word on days you got to your goal than on '
        'days without one.',
  );

  bool late(DateTime at) => at.hour >= 23 || at.hour < 4;
  final lateNights = _compare([
    for (final day in days)
      if (byDate[DateTime(day.date.year, day.date.month, day.date.day - 1)]
              ?.evening
          case final evening?)
        if (toneOf(day.morning?.checkIn.feeling) case final tone?)
          (late(evening.completedAt), tone),
  ], (word) => 'Mornings were $word after later evenings.');

  return [?outside, ?goal, ?lateNights].take(2).toList();
}
