// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import 'breathe_view.dart';
import 'refocus_view_model.dart';
import '../common/screen_bar.dart';
import '../common/labelled_field.dart';

class RefocusScreen extends StatefulWidget {
  const RefocusScreen({super.key, required this.createViewModel});

  final RefocusViewModel Function() createViewModel;

  @override
  State<RefocusScreen> createState() => _RefocusScreenState();
}

class _RefocusScreenState extends State<RefocusScreen> {
  late final RefocusViewModel _viewModel = widget.createViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  List<Widget> _content(BuildContext context) {
    final title = Theme.of(context).textTheme.headlineSmall;
    final goal = _viewModel.goal;
    return switch (_viewModel.step) {
      RefocusStep.breathe => [
        BreatheView(viewModel: _viewModel.breath),
        const SizedBox(height: 16),
        TextButton(onPressed: _viewModel.toQuestion, child: Text(strings.skip)),
      ],
      RefocusStep.comingBack => [
        Text(strings.comingBackTo, style: title),
        const SizedBox(height: 16),
        if (goal != null) Text(strings.toastCarrying(goal)),
        const SizedBox(height: 16),
        LabelledField(
          label: strings.somethingElse,
          child: TextField(
            maxLength: 80,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
        ),
        FilledButton(onPressed: _viewModel.finish, child: Text(strings.next)),
        TextButton(onPressed: _viewModel.finish, child: Text(strings.skip)),
      ],
      RefocusStep.offYouGo => [
        Text(strings.offYouGo, style: title, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.go(Routes.today),
          child: Text(strings.backToToday),
        ),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      // Back goes to the step before, and from the first one leaves.
      builder: (context, _) => PopScope(
        canPop: _viewModel.step == RefocusStep.breathe,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _viewModel.back();
        },
        child: Scaffold(
          appBar: screenBar(context, strings.refocus),
          body: SafeArea(
            child: ListView(
              key: ValueKey(_viewModel.step),
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  strings.stepOf(
                    _viewModel.step.index + 1,
                    RefocusStep.values.length,
                  ),
                ),
                const SizedBox(height: 16),
                ..._content(context),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
