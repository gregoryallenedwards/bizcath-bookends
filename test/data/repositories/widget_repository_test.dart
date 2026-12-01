// Copyright the BizCath contributors.
import 'package:bookends/domain/models/widget_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('publishes entries with local times and passes on routes', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    await app.deps.widgets.publish(
      WidgetPlan(
        entries: [
          WidgetEntry(
            from: DateTime(2026, 11, 26, 21, 30),
            cocoa: true,
            title: 'How are you now?',
            route: '/evening',
          ),
        ],
      ),
    );
    expect(app.platform.widgets.single['from'], '2026-11-26T21:30');
    expect(app.platform.widgets.single['who'], 'cocoa');

    app.platform.launchRoute = '/morning';
    expect(await app.deps.widgets.takeLaunchRoute(), '/morning');
    expect(await app.deps.widgets.takeLaunchRoute(), isNull);
  });
}
