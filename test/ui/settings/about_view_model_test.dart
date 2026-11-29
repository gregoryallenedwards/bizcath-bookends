// Copyright the BizCath contributors.
import 'package:bookends/ui/settings/about_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('names the build and opens the links', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    final viewModel = AboutViewModel(
      device: app.deps.device,
      debugBuild: false,
    );
    expect(viewModel.buildType, 'official');
    await viewModel.open(AboutViewModel.maker);
    expect(app.links.opened.single.host, 'gregoryallenedwards.com');
  });
}
