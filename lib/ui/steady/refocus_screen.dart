// Copyright the BizCath contributors.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import 'breathe_view.dart';
import 'refocus_view_model.dart';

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
        TextButton(onPressed: _viewModel.toQuestion, child: const Text('Skip')),
      ],
      RefocusStep.comingBack => [
        Text('What are you coming back to?', style: title),
        const SizedBox(height: 16),
        if (goal != null) Text('Toast is carrying: $goal'),
        const SizedBox(height: 16),
        const TextField(
          maxLength: 80,
          decoration: InputDecoration(
            labelText: 'Something else (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        FilledButton(onPressed: _viewModel.finish, child: const Text('Next')),
        TextButton(onPressed: _viewModel.finish, child: const Text('Skip')),
      ],
      RefocusStep.offYouGo => [
        Text('Off you go.', style: title, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.go(Routes.today),
          child: const Text('Back to Today'),
        ),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Refocus')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: _content(context),
          ),
        ),
      ),
    );
  }
}
