// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../domain/models/steady.dart';
import 'breathe_view.dart';
import 'breathe_view_model.dart';
import '../common/screen_bar.dart';
import '../common/chip_group.dart';

/// Screen G. With no length it is the single breath offered on screen J,
/// which returns there by itself.
class BreatheScreen extends StatefulWidget {
  const BreatheScreen({super.key, required this.createViewModel});

  final BreatheViewModel Function() createViewModel;

  @override
  State<BreatheScreen> createState() => _BreatheScreenState();
}

class _BreatheScreenState extends State<BreatheScreen> {
  late final BreatheViewModel _viewModel = widget.createViewModel();
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_returnAfterOneBreath);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_returnAfterOneBreath);
    _viewModel.dispose();
    super.dispose();
  }

  void _returnAfterOneBreath() {
    if (_viewModel.length == null && _viewModel.finished && !_left) {
      _left = true;
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final length = _viewModel.length;
    return Scaffold(
      appBar: screenBar(
        context,
        length == null
            ? strings.oneSlowBreath
            : strings.breatheTitle(length.inMinutes),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              BreatheView(viewModel: _viewModel),
              const SizedBox(height: 16),
              if (length != null) ..._controls(context),
              if (length == null)
                OutlinedButton(
                  onPressed: () => context.pop(),
                  child: Text(strings.stop),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _controls(BuildContext context) {
    if (_viewModel.finished) {
      return [
        FilledButton(
          onPressed: () => context.go(Routes.today),
          child: Text(strings.done),
        ),
      ];
    }
    return [
      Center(
        child: TextButton.icon(
          onPressed: _viewModel.togglePause,
          icon: Icon(_viewModel.paused ? Icons.play_arrow : Icons.pause),
          label: Text(_viewModel.paused ? strings.resume : strings.pause),
        ),
      ),
      ChipGroup(
        alignment: WrapAlignment.center,

        children: [
          for (final pattern in BreathPattern.values)
            ChoiceChip(
              label: Text(pattern.label, softWrap: true, maxLines: 3),
              selected: _viewModel.pattern == pattern,
              onSelected: (_) => _viewModel.setPattern(pattern),
            ),
        ],
      ),
      SwitchListTile(
        title: Text(strings.gentleHaptics),
        subtitle: Text(strings.soundOff),
        value: _viewModel.haptics,
        onChanged: _viewModel.setHaptics,
      ),
      OutlinedButton(onPressed: () => context.pop(), child: Text(strings.stop)),
    ];
  }
}
