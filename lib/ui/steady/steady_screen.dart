// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../domain/models/steady.dart';
import '../common/open_link.dart';
import 'steady_view_model.dart';
import '../common/screen_bar.dart';
import '../common/chip_group.dart';

class SteadyScreen extends StatefulWidget {
  const SteadyScreen({super.key, required this.createViewModel});

  final SteadyViewModel Function() createViewModel;

  @override
  State<SteadyScreen> createState() => _SteadyScreenState();
}

class _SteadyScreenState extends State<SteadyScreen> {
  late final SteadyViewModel _viewModel = widget.createViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  String _route(SteadyKind kind) => switch (kind) {
    SteadyKind.breathe => Routes.breathe(_viewModel.minutes),
    SteadyKind.ground => Routes.ground(_viewModel.minutes),
    SteadyKind.refocus => Routes.refocus(_viewModel.minutes),
    SteadyKind.focus => Routes.focus,
  };

  static String _hint(SteadyKind kind) => switch (kind) {
    SteadyKind.breathe => strings.hintBreathe,
    SteadyKind.ground => strings.hintGround,
    SteadyKind.refocus => strings.hintRefocus,
    SteadyKind.focus => strings.hintFocus,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: screenBar(context, strings.steady),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                strings.howLong,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              ChipGroup(
                children: [
                  for (final minutes in const [1, 3, 5])
                    ChoiceChip(
                      label: Text(
                        strings.minutes(minutes),
                        softWrap: true,
                        maxLines: 3,
                      ),
                      selected: _viewModel.minutes == minutes,
                      onSelected: (_) => _viewModel.setMinutes(minutes),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (final kind in SteadyKind.values)
                ListTile(
                  title: Text(kind.label),
                  subtitle: Text(_hint(kind)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(_route(kind)),
                ),
              const SizedBox(height: 8),
              Text(_viewModel.suggestionText),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => reportLink(context, _viewModel.openHelpline()),
                child: Text(strings.needHelp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
