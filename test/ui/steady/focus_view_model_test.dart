// Copyright the BizCath contributors.
import 'package:bookends/ui/steady/breathe_view_model.dart';
import 'package:bookends/ui/steady/focus_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  late TestApp app;
  setUp(() async => app = await TestApp.loaded());
  tearDown(() => app.deps.close());

  FocusViewModel create() => FocusViewModel(
    clock: app.deps.clock,
    days: app.deps.days,
    settings: app.deps.settings,
    steady: app.deps.steady,
    device: app.deps.device,
    reminders: app.deps.reminders,
    createBreath: (length) => BreatheViewModel(
      clock: app.deps.clock,
      settings: app.deps.settings,
      device: app.deps.device,
      length: length,
    ),
  );

  test('counts down by the clock, then a breather, then done', () async {
    final viewModel = create()..start();
    expect(app.screen.keptOn, isTrue);
    expect(app.platform.permissionAsks, 1);
    expect(app.platform.focus, (const Duration(minutes: 25), false));
    app.pass(const Duration(minutes: 10));
    viewModel.togglePause();
    expect(app.platform.focus, (const Duration(minutes: 15), true));
    app.pass(const Duration(hours: 1));
    expect(viewModel.left, const Duration(minutes: 15));
    viewModel.togglePause();

    // As after a long spell in the background.
    app.pass(const Duration(minutes: 20));
    viewModel.tick();
    expect(viewModel.stage, FocusStage.breather);
    expect(app.platform.focus, isNull);
    expect(app.platform.focusFinishes, 1);
    expect(viewModel.breath!.total, const Duration(minutes: 1));
    viewModel.finishBreather();
    expect(viewModel.stage, FocusStage.done);
    expect(app.screen.keptOn, isFalse);
    viewModel.dispose();
    await pumpEventQueue();
    expect(app.deps.steady.all.single.completed, isTrue);
  });

  test('stopping returns to setting up; the sound switch is saved', () async {
    final viewModel = create();
    await viewModel.setBackgroundSound(true);
    viewModel
      ..setMinutes(45)
      ..start()
      ..stop();
    expect(app.platform.focusFinishes, 0);
    expect(viewModel.stage, FocusStage.setUp);
    expect(app.platform.focus, isNull);
    expect(app.screen.keptOn, isFalse);
    expect(app.deps.settings.current.backgroundSound, isTrue);
    viewModel.dispose();
    await pumpEventQueue();
    expect(app.deps.steady.all.single.completed, isFalse);
  });
}
