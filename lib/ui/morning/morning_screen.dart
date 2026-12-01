// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../common/flow_scaffold.dart';
import 'morning_steps.dart';
import 'morning_view_model.dart';

class MorningScreen extends StatefulWidget {
  const MorningScreen({super.key, required this.createViewModel});

  final MorningViewModel Function() createViewModel;

  @override
  State<MorningScreen> createState() => _MorningScreenState();
}

class _MorningScreenState extends State<MorningScreen> {
  late final MorningViewModel _viewModel = widget.createViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _back() {
    if (!_viewModel.back()) context.go(Routes.today);
  }

  Future<void> _finish() async {
    await _viewModel.finish();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => FlowScaffold(
        stepLabel: strings.morningStep(_viewModel.step + 1),
        onBack: _back,
        children: switch (_viewModel.step) {
          MorningViewModel.breadStep => breadStep(_viewModel),
          MorningViewModel.howAreYouStep => howAreYouStep(_viewModel),
          MorningViewModel.butterStep => butterStep(_viewModel),
          MorningViewModel.jamStep => jamStep(_viewModel, onDone: _finish),
          _ => morningRewardsStep(
            context,
            _viewModel,
            onDone: () => context.go(Routes.today),
          ),
        },
      ),
    );
  }
}
