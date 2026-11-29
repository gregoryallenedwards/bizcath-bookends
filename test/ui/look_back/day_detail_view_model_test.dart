// Copyright the BizCath contributors.
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/note.dart';
import 'package:bookends/domain/models/steady.dart';
import 'package:bookends/ui/look_back/day_detail_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('shows everything about a day, without counting Steady', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    final date = DateTime(2026, 11, 26);
    await app.deps.days.save(
      DayRecord(
        date: date,
        morning: Morning(
          completedAt: date,
          checkIn: const CheckIn(
            feeling: Feeling.tired,
            strength: Strength.some,
            why: 'rain',
          ),
          goal: 'one easy meal',
          lineId: 'toast-1',
        ),
        evening: Evening(
          completedAt: date,
          outcome: GoalOutcome.did,
          goodKind: GoodKind.rest,
        ),
      ),
      note: Note(date: date, from: NoteAuthor.cocoa, text: 'Hello.'),
    );
    for (var i = 0; i < 2; i++) {
      await app.deps.steady.add(
        SteadySession(
          kind: SteadyKind.breathe,
          lengthMinutes: 1,
          startedAt: DateTime(2026, 11, 26, 12),
          completed: true,
        ),
      );
    }
    final viewModel = DayDetailViewModel(
      days: app.deps.days,
      lines: app.deps.lines,
      steady: app.deps.steady,
      date: date,
    );
    final text = {
      for (final s in viewModel.sections) s.title: s.lines.join('|'),
    };
    expect(text['Morning'], 'tired · some|Why: rain');
    expect(text['Goal'], 'one easy meal|Did it');
    expect(text['One good thing'], 'rest');
    expect(text['The line'], startsWith('Here is a fine place'));
    expect(text['Notes'], 'Cocoa to Toast: Hello.');
    expect(text['Steady'], 'Breathe');
  });
}
