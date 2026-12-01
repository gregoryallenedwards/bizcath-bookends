// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../common/character.dart';
import '../common/date_labels.dart';
import 'first_run_view_model.dart';
import '../common/screen_bar.dart';
import '../common/labelled_field.dart';

const _gap = SizedBox(height: 16);

class FirstRunScreen extends StatefulWidget {
  const FirstRunScreen({super.key, required this.createViewModel});

  final FirstRunViewModel Function() createViewModel;

  @override
  State<FirstRunScreen> createState() => _FirstRunScreenState();
}

class _FirstRunScreenState extends State<FirstRunScreen> {
  late final FirstRunViewModel _viewModel = widget.createViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _pickTime(int minutes, ValueChanged<int> onPicked) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked != null) onPicked(picked.hour * 60 + picked.minute);
  }

  Widget _timeRow(String label, int minutes, ValueChanged<int> onPicked) {
    final time = minutesLabel(minutes);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Text(time, style: Theme.of(context).textTheme.titleLarge),
      onTap: () => _pickTime(minutes, onPicked),
    );
  }

  List<Widget> _introduction() => [
    CharacterSays(character: Character.toast, words: strings.introToast),
    _gap,
    CharacterSays(character: Character.cocoa, words: strings.introCocoa),
    _gap,
    FilledButton(onPressed: _viewModel.next, child: Text(strings.next)),
  ];

  List<Widget> _times() => [
    Text(strings.timesQuestion),
    _timeRow(strings.morning, _viewModel.morningMinutes, _viewModel.setMorning),
    _timeRow(strings.evening, _viewModel.eveningMinutes, _viewModel.setEvening),
    if (!_viewModel.timesInOrder)
      Semantics(liveRegion: true, child: Text(strings.timesOrder)),
    _gap,
    LabelledField(
      label: strings.firstName,
      child: TextFormField(
        initialValue: _viewModel.firstName,
        maxLength: 40,
        onChanged: _viewModel.setFirstName,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
    ),
    _gap,
    FilledButton(
      onPressed: _viewModel.timesInOrder ? _viewModel.next : null,
      child: Text(strings.next),
    ),
  ];

  List<Widget> _notMedical() => [
    Text(strings.notMedical),
    _gap,
    FilledButton(
      onPressed: () async {
        await _viewModel.finish();
        if (mounted) context.go(Routes.today);
      },
      child: Text(strings.goToToday),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => PopScope(
        canPop: _viewModel.page == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _viewModel.back();
        },
        child: Scaffold(
          appBar: screenBar(
            context,
            strings.welcomeStep(_viewModel.page + 1),
            leading: _viewModel.page == 0
                ? null
                : BackButton(onPressed: _viewModel.back),
          ),
          body: SafeArea(
            child: ListView(
              key: ValueKey(_viewModel.page),
              padding: const EdgeInsets.all(20),
              children: switch (_viewModel.page) {
                0 => _introduction(),
                1 => _times(),
                _ => _notMedical(),
              },
            ),
          ),
        ),
      ),
    );
  }
}
