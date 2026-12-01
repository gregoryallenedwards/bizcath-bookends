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
    focus: app.deps.focus,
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
    final viewModel = create();
    await viewModel.start();
    expect(app.screen.keptOn, isTrue);
    expect(app.platform.permissionAsks, 1);
    expect(app.platform.focus, (const Duration(minutes: 25), false));
    app.pass(const Duration(minutes: 10));
    await viewModel.togglePause();
    expect(app.platform.focus, (const Duration(minutes: 15), true));
    app.pass(const Duration(hours: 1));
    expect(viewModel.left, const Duration(minutes: 15));
    await viewModel.togglePause();

    // As after a long spell in the background.
    app.pass(const Duration(minutes: 20));
    await viewModel.tick();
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
    expect(app.deps.focus.current, isNull);
  });

  test('stopping returns to setting up; the sound switch is saved', () async {
    final viewModel = create();
    await viewModel.setBackgroundSound(true);
    viewModel.setMinutes(45);
    await viewModel.start();
    await viewModel.stop();
    expect(app.platform.focusFinishes, 0);
    expect(viewModel.stage, FocusStage.setUp);
    expect(app.platform.focus, isNull);
    expect(app.screen.keptOn, isFalse);
    expect(app.deps.settings.current.backgroundSound, isTrue);
    viewModel.dispose();
    await pumpEventQueue();
    expect(app.deps.steady.all.single.completed, isFalse);
  });

  test('leaving the screen or closing the app does not end it', () async {
    final first = create()..workingOn = 'the report';
    await first.start();
    first.dispose();
    expect(app.platform.focus, isNotNull);
    expect(app.deps.steady.all, isEmpty);

    // As when the app is started again, five minutes on.
    app.pass(const Duration(minutes: 5));
    await app.deps.data.loadAll();
    final second = create();
    expect(second.stage, FocusStage.running);
    expect(second.workingOn, 'the report');
    expect(second.left, const Duration(minutes: 20));
    second.dispose();

    // It ended while the app was closed.
    app.pass(const Duration(hours: 1));
    await app.deps.data.loadAll();
    expect(app.deps.focus.current!.finished, isTrue);
    expect(app.platform.focusFinishes, 0);
    expect(app.deps.steady.all.single.completed, isTrue);
    final third = create();
    expect(third.stage, FocusStage.done);
    await pumpEventQueue();
    expect(app.deps.focus.current, isNull);
    third.dispose();
    expect(app.deps.steady.all, hasLength(1));
  });
}
