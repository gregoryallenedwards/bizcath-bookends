// Copyright the BizCath contributors.
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/steady.dart';
import 'package:bookends/ui/steady/steady_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('suggests by this morning and opens the helpline', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    final viewModel = SteadyViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
      device: app.deps.device,
    );
    expect(viewModel.minutes, 3);
    expect(viewModel.suggested, SteadyKind.refocus);

    Future<SteadyKind> after(Feeling feeling) async {
      final date = DateTime(2026, 11, 26);
      await app.deps.days.save(
        DayRecord(
          date: date,
          morning: Morning(
            completedAt: date,
            checkIn: CheckIn(feeling: feeling),
          ),
        ),
      );
      return viewModel.suggested;
    }

    expect(await after(Feeling.wired), SteadyKind.breathe);
    expect(await after(Feeling.low), SteadyKind.ground);
    expect(await after(Feeling.calm), SteadyKind.refocus);

    await viewModel.openHelpline();
    expect(app.links.opened.single.toString(), 'https://findahelpline.com');
  });
}
