// Copyright the BizCath contributors.
import 'package:bookends/ui/steady/ground_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('goes through five prompts at the chosen pace', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    final viewModel = GroundViewModel(
      clock: app.deps.clock,
      steady: app.deps.steady,
      minutes: 5,
    );
    expect(viewModel.pace, const Duration(minutes: 1));
    for (var i = 0; i < 5; i++) {
      expect(viewModel.done, isFalse);
      viewModel.next();
    }
    expect(viewModel.done, isTrue);
    // Back steps back through the prompts; from the first it leaves.
    for (var i = 0; i < 5; i++) {
      expect(viewModel.back(), isTrue);
    }
    expect(viewModel.index, 0);
    expect(viewModel.back(), isFalse);
    viewModel.dispose();
    await pumpEventQueue();
    expect(app.deps.steady.all.single.completed, isTrue);
  });
}
