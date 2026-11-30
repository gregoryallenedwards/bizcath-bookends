// Copyright the BizCath contributors.
import 'package:bookends/domain/models/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('schedules two reminders, each switchable, after first run', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    final reminders = app.deps.reminders;

    await reminders.apply(const AppSettings());
    expect(app.platform.reminders, (null, null));
    await reminders.apply(const AppSettings(firstRunDone: true));
    expect(app.platform.reminders, (450, 1290));
    await reminders.apply(
      const AppSettings(firstRunDone: true, morningReminderOn: false),
    );
    expect(app.platform.reminders, (null, 1290));
  });
}
