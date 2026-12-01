// Copyright the BizCath contributors.
import 'package:bookends/ui/steady/breathe_view_model.dart';
import 'package:bookends/ui/steady/refocus_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  for (final (minutes, seconds) in [(1, 30), (3, 60), (5, 90)]) {
    test('$minutes min breathes $seconds s, then asks', () async {
      final app = await TestApp.loaded();
      addTearDown(app.deps.close);
      final viewModel = RefocusViewModel(
        clock: app.deps.clock,
        days: app.deps.days,
        steady: app.deps.steady,
        minutes: minutes,
        createBreath: (length) => BreatheViewModel(
          clock: app.deps.clock,
          settings: app.deps.settings,
          device: app.deps.device,
          length: length,
        ),
      );
      expect(viewModel.breath.total, Duration(seconds: seconds));
      app.pass(Duration(seconds: seconds));
      viewModel.breath.tick();
      expect(viewModel.step, RefocusStep.comingBack);
      viewModel.finish();
      expect(viewModel.step, RefocusStep.offYouGo);
      // Back steps back, one step at a time.
      expect(viewModel.back(), isTrue);
      expect(viewModel.step, RefocusStep.comingBack);
      expect(viewModel.back(), isTrue);
      expect(viewModel.step, RefocusStep.breathe);
      expect(viewModel.back(), isFalse);
      viewModel.toQuestion();
      viewModel.finish();
      viewModel.dispose();
      await pumpEventQueue();
      expect(app.deps.steady.all.single.completed, isTrue);
    });
  }
}
