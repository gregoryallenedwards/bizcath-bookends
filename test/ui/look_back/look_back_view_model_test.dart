// Copyright the BizCath contributors.
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/ui/debug/sample_data.dart';
import 'package:bookends/ui/look_back/look_back_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('lists the days of the week, month or year', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    for (final date in [
      DateTime(2026, 1, 5),
      DateTime(2026, 11, 2),
      DateTime(2026, 11, 23),
    ]) {
      await app.deps.days.save(
        DayRecord(
          date: date,
          evening: Evening(completedAt: date),
        ),
      );
    }
    final viewModel = LookBackViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
    );
    addTearDown(viewModel.dispose);
    expect(viewModel.period, LookBackPeriod.month);
    expect(viewModel.title, 'November');
    expect(viewModel.listed.map((d) => d.date.day), [23, 2]);
    viewModel.setPeriod(LookBackPeriod.week);
    expect(viewModel.listed.single.date.day, 23);
    viewModel.setPeriod(LookBackPeriod.year);
    expect(viewModel.listed, hasLength(3));
    expect(viewModel.noticed, isEmpty);

    await seedSampleDays(app.deps.days, DateTime(2026, 11, 26));
    expect(viewModel.noticed, isNotEmpty);
    expect(viewModel.noticed.length, lessThanOrEqualTo(2));
  });

  test('steps back to the first stored day and no further', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    final viewModel = LookBackViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
    );
    addTearDown(viewModel.dispose);
    expect(viewModel.canGoBack, isFalse);
    expect(viewModel.canGoForward, isFalse);

    final old = DateTime(2025, 12, 30);
    await app.deps.days.save(
      DayRecord(
        date: old,
        evening: Evening(completedAt: old),
      ),
    );
    var steps = 0;
    while (viewModel.canGoBack) {
      viewModel.previous();
      steps++;
    }
    expect(steps, 11);
    expect(viewModel.title, 'December 2025');
    expect(viewModel.listed.single.date, old);
    viewModel.next();
    expect(viewModel.title, 'January');

    viewModel.setPeriod(LookBackPeriod.year);
    expect(viewModel.title, '2026');
    viewModel.previous();
    expect(viewModel.title, '2025');
    expect(viewModel.canGoBack, isFalse);
    viewModel.next();
    viewModel.next();
    expect(viewModel.title, '2026');

    viewModel.setPeriod(LookBackPeriod.week);
    viewModel.previous();
    expect(viewModel.title, '16–22 November');
  });

  test('week titles name the month, or both months', () async {
    final app = await TestApp.loaded(now: DateTime(2027, 1, 2, 12));
    addTearDown(app.deps.close);
    final viewModel = LookBackViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
    );
    addTearDown(viewModel.dispose);
    final stored = DateTime(2026, 11, 16);
    await app.deps.days.save(
      DayRecord(
        date: stored,
        evening: Evening(completedAt: stored),
      ),
    );
    viewModel
      ..setPeriod(LookBackPeriod.week)
      ..previous();
    app.time = DateTime(2027, 1, 9, 12);
    expect(viewModel.title, '28 December – 3 January');
    app.time = DateTime(2026, 11, 25, 12);
    expect(viewModel.title, '16–22 November');
  });
}
