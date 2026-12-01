// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import 'ground_view_model.dart';
import '../common/screen_bar.dart';

class GroundScreen extends StatefulWidget {
  const GroundScreen({super.key, required this.createViewModel});

  final GroundViewModel Function() createViewModel;

  @override
  State<GroundScreen> createState() => _GroundScreenState();
}

class _GroundScreenState extends State<GroundScreen> {
  late final GroundViewModel _viewModel = widget.createViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      // Back goes to the prompt before, and from the first one leaves.
      builder: (context, _) => PopScope(
        canPop: _viewModel.index == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _viewModel.back();
        },
        child: Scaffold(
          appBar: screenBar(context, strings.ground),
          body: SafeArea(
            child: InkWell(
              onTap: _viewModel.done ? null : _viewModel.next,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  if (!_viewModel.done)
                    Text(
                      strings.stepOf(
                        _viewModel.index + 1,
                        groundPrompts.length,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 48),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _viewModel.prompt,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 48),
                  FilledButton(
                    onPressed: _viewModel.done
                        ? () => context.go(Routes.today)
                        : _viewModel.next,
                    child: Text(_viewModel.done ? strings.done : strings.next),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
