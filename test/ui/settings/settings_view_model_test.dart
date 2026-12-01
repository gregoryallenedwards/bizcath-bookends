// Copyright the BizCath contributors.
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/visit.dart';
import 'package:bookends/ui/settings/settings_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('hides and shows feelings, never "not sure"', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    final viewModel = SettingsViewModel(
      clock: app.deps.clock,
      away: app.deps.away,
      settings: app.deps.settings,
      data: app.deps.data,
      device: app.deps.device,
      reminders: app.deps.reminders,
    );
    addTearDown(viewModel.dispose);
    expect(viewModel.hideable, isNot(contains(Feeling.notSure)));
    await viewModel.setFeelingShown(Feeling.wired, false);
    expect(viewModel.settings.visibleFeelings, isNot(contains(Feeling.wired)));
    await viewModel.setFeelingShown(Feeling.wired, true);
    expect(viewModel.settings.hiddenFeelings, isEmpty);
  });

  test('refuses an evening that is not later than the morning', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    final viewModel = SettingsViewModel(
      clock: app.deps.clock,
      away: app.deps.away,
      settings: app.deps.settings,
      data: app.deps.data,
      device: app.deps.device,
      reminders: app.deps.reminders,
    );
    addTearDown(viewModel.dispose);
    expect(await viewModel.setTimes(eveningMinutes: 7 * 60), isFalse);
    expect(await viewModel.setTimes(morningMinutes: 22 * 60), isFalse);
    expect(viewModel.settings.morningMinutes, 7 * 60 + 30);
    expect(viewModel.settings.eveningMinutes, 21 * 60 + 30);
    expect(await viewModel.setTimes(eveningMinutes: 19 * 60), isTrue);
    expect(viewModel.settings.eveningMinutes, 19 * 60);
  });

  test('knows when the phone has notifications off', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    app.platform.notifications = false;
    final viewModel = SettingsViewModel(
      clock: app.deps.clock,
      away: app.deps.away,
      settings: app.deps.settings,
      data: app.deps.data,
      device: app.deps.device,
      reminders: app.deps.reminders,
    );
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    expect(viewModel.notificationsOff, isTrue);
    await viewModel.openNotificationSettings();
    expect(app.platform.settingsOpened, 1);
    app.platform.notifications = true;
    await viewModel.checkNotifications();
    expect(viewModel.notificationsOff, isFalse);
  });

  test('shows when the reminders have paused, and resumes them', () async {
    final app = await TestApp.loaded(now: DateTime(2026, 11, 26, 9));
    addTearDown(app.deps.close);
    final viewModel = SettingsViewModel(
      clock: app.deps.clock,
      away: app.deps.away,
      settings: app.deps.settings,
      data: app.deps.data,
      device: app.deps.device,
      reminders: app.deps.reminders,
    );
    addTearDown(viewModel.dispose);
    expect(viewModel.remindersPaused, isFalse);
    await app.deps.visits.record(
      Visit(
        day: DateTime(2026, 11, 10),
        kind: VisitKind.morning,
        completedAt: DateTime(2026, 11, 10, 8),
      ),
    );
    expect(viewModel.remindersPaused, isTrue);
    await viewModel.resumeReminders();
    expect(viewModel.remindersPaused, isFalse);
  });
}
