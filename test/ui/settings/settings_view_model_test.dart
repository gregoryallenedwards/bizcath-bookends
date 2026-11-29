// Copyright the BizCath contributors.
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/ui/settings/settings_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('hides and shows feelings, never "not sure"', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    final viewModel = SettingsViewModel(
      clock: app.deps.clock,
      settings: app.deps.settings,
      data: app.deps.data,
      device: app.deps.device,
    );
    addTearDown(viewModel.dispose);
    expect(viewModel.hideable, isNot(contains(Feeling.notSure)));
    await viewModel.setFeelingShown(Feeling.wired, false);
    expect(viewModel.settings.visibleFeelings, isNot(contains(Feeling.wired)));
    await viewModel.setFeelingShown(Feeling.wired, true);
    expect(viewModel.settings.hiddenFeelings, isEmpty);
  });
}
