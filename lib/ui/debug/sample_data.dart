// Copyright the BizCath contributors.
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/visit_repository.dart';
import '../../domain/models/day_record.dart';
import '../../domain/models/feeling.dart';
import '../../domain/models/note.dart';
import '../../domain/models/visit.dart';

/// Thirty varied days before [today], for the debug menu. Days outside end
/// lighter, so "What we've noticed" has something to say. A day that already
/// has something stored is left alone.
Future<void> seedSampleDays(
  DayRepository days,
  VisitRepository visits,
  DateTime today,
) async {
  const mornings = Feeling.values;
  for (var back = 1; back <= 30; back++) {
    final date = DateTime(today.year, today.month, today.day - back);
    if (days.storedDayFor(date) != null) continue;
    final outside = back.isEven;
    final goal = back % 3 == 0 ? null : 'a ten-minute walk';
    DateTime at(int hour) =>
        DateTime(date.year, date.month, date.day, hour, 15);
    await days.save(
      DayRecord(
        date: date,
        morning: back % 9 == 0
            ? null
            : Morning(
                completedAt: at(7),
                checkIn: CheckIn(
                  feeling: mornings[back % mornings.length],
                  strength: Strength.values[back % 3],
                ),
                goal: goal,
                goalSource: goal == null
                    ? GoalSource.none
                    : GoalSource.suggested,
                lineId: 'toast-${back % 20 + 1}',
              ),
        evening: back % 11 == 0
            ? null
            : Evening(
                completedAt: at(back % 5 == 0 ? 23 : 21),
                checkIn: CheckIn(
                  feeling: outside ? Feeling.calm : Feeling.anxious,
                ),
                outcome: goal == null ? null : GoalOutcome.partly,
                goodKind: outside ? GoodKind.outside : GoodKind.people,
              ),
      ),
      note: Note(
        date: date,
        from: NoteAuthor.cocoa,
        text: 'A sample note. Be gentle with them in the morning.',
      ),
    );
    // What the sample days finished counts as visits.
    if (back % 9 != 0) {
      await visits.record(
        Visit(day: date, kind: VisitKind.morning, completedAt: at(7)),
      );
    }
    if (back % 11 != 0) {
      await visits.record(
        Visit(
          day: date,
          kind: VisitKind.evening,
          completedAt: at(back % 5 == 0 ? 23 : 21),
        ),
      );
    }
  }
}
