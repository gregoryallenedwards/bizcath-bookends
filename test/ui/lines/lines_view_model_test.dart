// Copyright the BizCath contributors.
import 'package:bookends/ui/lines/lines_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('adds, saves and lists lines', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    final viewModel = LinesViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
      lines: app.deps.lines,
      settings: app.deps.settings,
    );
    addTearDown(viewModel.dispose);
    await viewModel.addOwn('   ');
    expect(viewModel.own, isEmpty);
    await viewModel.addOwn(' Mine. ');
    expect(viewModel.own.single.text, 'Mine.');
    expect(viewModel.saved, isEmpty);
    await viewModel.toggleSave(viewModel.own.single);
    expect(viewModel.saved.single.attribution, 'Your own line');
    expect(viewModel.useMyLines, isTrue);
    await viewModel.setUseMyLines(false);
    expect(viewModel.useMyLines, isFalse);
  });
}
