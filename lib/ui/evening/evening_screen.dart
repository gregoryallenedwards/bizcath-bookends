// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../common/flow_scaffold.dart';
import 'evening_steps.dart';
import 'evening_view_model.dart';

class EveningScreen extends StatefulWidget {
  const EveningScreen({super.key, required this.createViewModel});

  final EveningViewModel Function() createViewModel;

  @override
  State<EveningScreen> createState() => _EveningScreenState();
}

class _EveningScreenState extends State<EveningScreen> {
  late final EveningViewModel _viewModel = widget.createViewModel();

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
        stepLabel: strings.eveningStep(_viewModel.step + 1),
        onBack: _back,
        children: switch (_viewModel.step) {
          EveningViewModel.milkStep => milkStep(_viewModel),
          EveningViewModel.howNowStep => howNowStep(_viewModel),
          EveningViewModel.goodThingStep => goodThingStep(_viewModel),
          EveningViewModel.goodnightStep => goodnightStep(
            _viewModel,
            onDone: _finish,
          ),
          _ => eveningRewardsStep(
            context,
            _viewModel,
            onDone: () => context.go(Routes.today),
          ),
        },
      ),
    );
  }
}
