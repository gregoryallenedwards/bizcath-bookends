// Copyright the BizCath contributors.
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('passes taps, the screen and links to the services', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    await app.deps.device.gentleTap();
    await app.deps.device.keepScreenOn(true);
    await app.deps.device.openLink(Uri.parse('https://example.com'));
    expect(app.haptics.taps, 1);
    expect(app.screen.keptOn, isTrue);
    expect(app.links.opened.single.host, 'example.com');
  });
}
