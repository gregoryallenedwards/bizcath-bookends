// Copyright the BizCath contributors.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../domain/models/app_settings.dart';
import '../common/messages.dart';
import 'delete_dialogs.dart';
import 'settings_view_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.createViewModel});

  final SettingsViewModel Function() createViewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _viewModel = widget.createViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _time(
    String label,
    int minutes,
    bool on,
    ValueChanged<int> onTime,
    ValueChanged<bool> onSwitch,
  ) {
    final text =
        '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
        '${(minutes % 60).toString().padLeft(2, '0')}';
    return ListTile(
      title: Text(label),
      subtitle: Text(text),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
        );
        if (picked != null) onTime(picked.hour * 60 + picked.minute);
      },
      trailing: Semantics(
        label: '$label on',
        child: Switch(value: on, onChanged: onSwitch),
      ),
    );
  }

  Future<void> _setTimes({int? morning, int? evening}) async {
    final accepted = await _viewModel.setTimes(
      morningMinutes: morning,
      eveningMinutes: evening,
    );
    if (accepted || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(timesOrderMessage)));
  }

  Future<void> _delete() async {
    if (await confirmDeleteEverything(context)) {
      // The router goes to the first run by itself.
      await _viewModel.deleteEverything();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final settings = _viewModel.settings;
          void change(AppSettings changed) => _viewModel.change(changed);
          return ListView(
            children: [
              _time(
                'Morning reminder',
                settings.morningMinutes,
                settings.morningReminderOn,
                (m) => _setTimes(morning: m),
                (on) => change(settings.copyWith(morningReminderOn: on)),
              ),
              _time(
                'Evening time and reminder',
                settings.eveningMinutes,
                settings.eveningReminderOn,
                (m) => _setTimes(evening: m),
                (on) => change(settings.copyWith(eveningReminderOn: on)),
              ),
              SwitchListTile(
                title: const Text('Show feeling and goal on widgets'),
                value: settings.widgetFeelingAndGoal,
                onChanged: (on) =>
                    change(settings.copyWith(widgetFeelingAndGoal: on)),
              ),
              SwitchListTile(
                title: const Text('Haptics'),
                value: settings.haptics,
                onChanged: (on) => change(settings.copyWith(haptics: on)),
              ),
              ListTile(
                title: const Text('Reduced motion'),
                subtitle: Wrap(
                  spacing: 8,
                  children: [
                    for (final value in ReducedMotion.values)
                      ChoiceChip(
                        label: Text(
                          value == ReducedMotion.system
                              ? 'follow system'
                              : value.name,
                        ),
                        selected: settings.reducedMotion == value,
                        onSelected: (_) =>
                            change(settings.copyWith(reducedMotion: value)),
                      ),
                  ],
                ),
              ),
              ExpansionTile(
                title: const Text('Feelings'),
                subtitle: const Text('Show or hide'),
                children: [
                  for (final feeling in _viewModel.hideable)
                    CheckboxListTile(
                      title: Text(feeling.label),
                      value: !settings.hiddenFeelings.contains(feeling),
                      onChanged: (shown) =>
                          _viewModel.setFeelingShown(feeling, shown ?? true),
                    ),
                ],
              ),
              const Divider(),
              ListTile(
                title: const Text('Export my data'),
                onTap: _viewModel.export,
              ),
              ListTile(title: const Text('Delete everything'), onTap: _delete),
              const ListTile(
                title: Text('Sync & backup'),
                trailing: Text('later'),
                enabled: false,
              ),
              const Divider(),
              ListTile(
                title: const Text('Help now'),
                subtitle: const Text('Opens a helpline page'),
                onTap: _viewModel.openHelpline,
              ),
              ListTile(
                title: const Text('About Bookends'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.about),
              ),
            ],
          );
        },
      ),
    );
  }
}
