// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import 'breathe_view.dart';
import 'focus_view_model.dart';
import '../common/screen_bar.dart';
import '../common/labelled_field.dart';
import '../common/chip_group.dart';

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

  Future<void> _askToStop() async {
    final stop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.stopSessionQuestion),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.stop),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.keepGoing),
          ),
        ],
      ),
    );
    if (stop ?? false) await _viewModel.stop();
  }

  List<Widget> _setUp() => [
    Text(strings.chooseLength),
    ChipGroup(
      children: [
        for (final minutes in const [15, 25, 45])
          ChoiceChip(
            label: Text(strings.minutes(minutes), softWrap: true, maxLines: 3),
            selected: _viewModel.minutes == minutes,
            onSelected: (_) => _viewModel.setMinutes(minutes),
          ),
      ],
    ),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(strings.backgroundSound),
      value: _viewModel.backgroundSound,
      onChanged: _viewModel.setBackgroundSound,
    ),
    LabelledField(
      label: strings.workingOnField,
      child: TextFormField(
        initialValue: _viewModel.workingOn,
        maxLength: 80,
        onChanged: (text) => _viewModel.workingOn = text,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
    ),
    _gap,
    FilledButton(onPressed: _viewModel.start, child: Text(strings.start)),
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
              semanticsLabel: strings.progress,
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
      child: Text(_viewModel.paused ? strings.resume : strings.pause),
    ),
    OutlinedButton(onPressed: _viewModel.stop, child: Text(strings.stop)),
  ];

  List<Widget> _content(BuildContext context) => switch (_viewModel.stage) {
    FocusStage.setUp => _setUp(),
    FocusStage.running => _running(context),
    FocusStage.breather => [
      BreatheView(viewModel: _viewModel.breath!),
      _gap,
      TextButton(
        onPressed: _viewModel.finishBreather,
        child: Text(strings.skip),
      ),
    ],
    FocusStage.done => [
      Text(
        strings.niceWork,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      _gap,
      FilledButton(
        onPressed: () => context.go(Routes.today),
        child: Text(strings.backToToday),
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      // Back during a session asks before stopping it.
      builder: (context, _) => PopScope(
        canPop: _viewModel.stage != FocusStage.running,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _askToStop();
        },
        child: Scaffold(
          appBar: screenBar(context, strings.focusSession),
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
