// Copyright the BizCath contributors.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import 'breathe_view.dart';
import 'focus_view_model.dart';

const _gap = SizedBox(height: 16);

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key, required this.createViewModel});

  final FocusViewModel Function() createViewModel;

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  late final FocusViewModel _viewModel = widget.createViewModel();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _viewModel.tick);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  List<Widget> _setUp() => [
    const Text('Choose a length'),
    Wrap(
      spacing: 8,
      children: [
        for (final minutes in const [15, 25, 45])
          ChoiceChip(
            label: Text('$minutes min'),
            selected: _viewModel.minutes == minutes,
            onSelected: (_) => _viewModel.setMinutes(minutes),
          ),
      ],
    ),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Background sound'),
      value: _viewModel.backgroundSound,
      onChanged: _viewModel.setBackgroundSound,
    ),
    TextFormField(
      initialValue: _viewModel.workingOn,
      maxLength: 80,
      onChanged: (text) => _viewModel.workingOn = text,
      decoration: const InputDecoration(
        labelText: 'What are you working on? (optional)',
        border: OutlineInputBorder(),
      ),
    ),
    _gap,
    FilledButton(onPressed: _viewModel.start, child: const Text('Start')),
  ];

  List<Widget> _running(BuildContext context) => [
    if (_viewModel.workingOn.trim().isNotEmpty)
      Text(_viewModel.workingOn.trim(), textAlign: TextAlign.center),
    _gap,
    Center(
      child: SizedBox.square(
        dimension: 240,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: _viewModel.progress,
              strokeWidth: 6,
              backgroundColor: Theme.of(context).colorScheme.outlineVariant,
              semanticsLabel: 'Progress',
            ),
            Padding(
              padding: const EdgeInsets.all(32),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  countdownLabel(_viewModel.left),
                  style: Theme.of(context).textTheme.displayLarge,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    _gap,
    FilledButton(
      onPressed: _viewModel.togglePause,
      child: Text(_viewModel.paused ? 'Resume' : 'Pause'),
    ),
    OutlinedButton(onPressed: _viewModel.stop, child: const Text('Stop')),
  ];

  List<Widget> _content(BuildContext context) => switch (_viewModel.stage) {
    FocusStage.setUp => _setUp(),
    FocusStage.running => _running(context),
    FocusStage.breather => [
      BreatheView(viewModel: _viewModel.breath!),
      _gap,
      TextButton(
        onPressed: _viewModel.finishBreather,
        child: const Text('Skip'),
      ),
    ],
    FocusStage.done => [
      Text(
        "Nice work. That's done.",
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      _gap,
      FilledButton(
        onPressed: () => context.go(Routes.today),
        child: const Text('Back to Today'),
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      // Back during a session stops it first.
      builder: (context, _) => PopScope(
        canPop: _viewModel.stage != FocusStage.running,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _viewModel.stop();
        },
        child: Scaffold(
          appBar: AppBar(title: const Text('Focus session')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: _content(context),
            ),
          ),
        ),
      ),
    );
  }
}
