// Copyright the BizCath contributors.
import 'package:bookends/domain/models/steady.dart';
import 'package:bookends/ui/steady/breathe_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  late TestApp app;
  setUp(() async => app = await TestApp.loaded());
  tearDown(() => app.deps.close());

  BreatheViewModel start() => BreatheViewModel(
    clock: app.deps.clock,
    settings: app.deps.settings,
    device: app.deps.device,
    steady: app.deps.steady,
    length: const Duration(minutes: 1),
  );

  test('taps at each change, pauses, finishes and is recorded', () async {
    final viewModel = start();
    app.pass(const Duration(seconds: 5));
    viewModel.tick();
    expect(viewModel.moment.phase, BreathPhase.breatheOut);
    expect(app.haptics.taps, 1);

    viewModel.togglePause();
    app.pass(const Duration(minutes: 5));
    expect(viewModel.left, const Duration(seconds: 55));
    viewModel.togglePause();

    app.pass(const Duration(seconds: 55));
    viewModel.tick();
    expect(viewModel.finished, isTrue);
    viewModel.dispose();
    await pumpEventQueue();
    expect(app.deps.steady.all.single.completed, isTrue);
  });

  test('stopping early is recorded once, as not completed', () async {
    start().dispose();
    await pumpEventQueue();
    expect(app.deps.steady.all.single.completed, isFalse);
  });

  test('one breath lasts one cycle and no haptics when off', () async {
    final viewModel = BreatheViewModel(
      clock: app.deps.clock,
      settings: app.deps.settings,
      device: app.deps.device,
    );
    await viewModel.setHaptics(false);
    expect(viewModel.total, const Duration(seconds: 8));
    app.pass(const Duration(seconds: 5));
    viewModel.tick();
    expect(app.haptics.taps, 0);
    app.pass(const Duration(seconds: 5));
    viewModel.tick();
    expect(viewModel.finished, isTrue);
    viewModel.dispose();
    expect(app.deps.steady.all, isEmpty);
  });
}
