// Copyright the BizCath contributors.
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/steady.dart';
import 'package:bookends/domain/rules/breathing.dart';
import 'package:bookends/domain/rules/patterns.dart';
import 'package:flutter_test/flutter_test.dart';

DayRecord day(
  int index, {
  required Feeling evening,
  GoodKind? good,
  Feeling morning = Feeling.tired,
}) {
  final date = DateTime(2026, 1, 1 + index);
  return DayRecord(
    date: date,
    morning: Morning(
      completedAt: date,
      checkIn: CheckIn(feeling: morning),
      goal: 'x',
    ),
    evening: Evening(
      completedAt: DateTime(2026, 1, 1 + index, 21),
      checkIn: CheckIn(feeling: evening),
      goodKind: good,
    ),
  );
}

void main() {
  List<DayRecord> days(int count, {Feeling other = Feeling.anxious}) => [
    for (var i = 0; i < count; i++)
      i.isEven
          ? day(i, evening: Feeling.calm, good: GoodKind.outside)
          : day(i, evening: other),
  ];

  test('says nothing before 14 days with both moments', () {
    expect(noticedPatterns(days(13)), isEmpty);
  });

  test('names a clear difference in plain words, with no numbers', () {
    expect(noticedPatterns(days(14)), [
      'Evenings were calmer on days you went outside.',
    ]);
  });

  test('names the better side, never the worse one', () {
    final worseOutside = [
      for (var i = 0; i < 14; i++)
        i.isEven
            ? day(i, evening: Feeling.anxious, good: GoodKind.outside)
            : day(i, evening: Feeling.calm),
    ];
    expect(noticedPatterns(worseOutside), [
      'Evenings were calmer on days without time outside.',
    ]);

    final afterLate = [
      for (var i = 0; i < 28; i++)
        DayRecord(
          date: DateTime(2026, 1, 1 + i),
          morning: Morning(
            completedAt: DateTime(2026, 1, 1 + i, 8),
            checkIn: CheckIn(
              feeling: i.isEven ? Feeling.calm : Feeling.anxious,
            ),
            goal: 'x',
          ),
          evening: Evening(
            completedAt: DateTime(2026, 1, 1 + i, i.isOdd ? 23 : 21),
          ),
        ),
    ];
    expect(noticedPatterns(afterLate), [
      'Mornings started brighter after later evenings.',
    ]);
  });

  test('says nothing when the difference is not clear', () {
    expect(noticedPatterns(days(20, other: Feeling.content)), isEmpty);
  });

  test('breathing follows the pattern', () {
    BreathPhase at(BreathPattern pattern, int second) =>
        breathAt(pattern, Duration(seconds: second)).phase;
    expect(at(BreathPattern.even, 3), BreathPhase.breatheIn);
    expect(at(BreathPattern.even, 4), BreathPhase.breatheOut);
    expect(at(BreathPattern.even, 8), BreathPhase.breatheIn);
    expect(at(BreathPattern.longerOut, 9), BreathPhase.breatheOut);
    expect(at(BreathPattern.box, 4), BreathPhase.holdIn);
    expect(at(BreathPattern.box, 12), BreathPhase.holdOut);
  });
}
