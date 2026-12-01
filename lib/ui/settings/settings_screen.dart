// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../domain/models/app_settings.dart';
import '../common/date_labels.dart';
import '../common/open_link.dart';
import 'delete_dialogs.dart';
import 'settings_view_model.dart';
import '../common/screen_bar.dart';
import '../common/chip_group.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.createViewModel});

  final SettingsViewModel Function() createViewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _viewModel = widget.createViewModel();

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _viewModel.checkNotifications);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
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
    final text = minutesLabel(minutes);
    return ListTile(
      title: Text(label),
      subtitle: Text(
        _viewModel.notificationsOff ? strings.reminderWontArrive(text) : text,
      ),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
        );
        if (picked != null) onTime(picked.hour * 60 + picked.minute);
      },
      trailing: Semantics(
        label: strings.switchOn(label),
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
        .showSnackBar(SnackBar(content: Text(strings.timesOrder)));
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
      appBar: screenBar(context, strings.tabSettings),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final settings = _viewModel.settings;
          void change(AppSettings changed) => _viewModel.change(changed);
          return ListView(
            children: [
              if (_viewModel.notificationsOff)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.notificationsOff),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: _viewModel.openNotificationSettings,
                        child: Text(strings.openNotificationSettings),
                      ),
                    ],
                  ),
                ),
              if (_viewModel.remindersPaused)
                SwitchListTile(
                  title: Text(strings.remindersPaused),
                  value: false,
                  onChanged: (_) => _viewModel.resumeReminders(),
                ),
              _time(
                strings.morningReminder,
                settings.morningMinutes,
                settings.morningReminderOn,
                (m) => _setTimes(morning: m),
                (on) => change(settings.copyWith(morningReminderOn: on)),
              ),
              _time(
                strings.eveningReminder,
                settings.eveningMinutes,
                settings.eveningReminderOn,
                (m) => _setTimes(evening: m),
                (on) => change(settings.copyWith(eveningReminderOn: on)),
              ),
              SwitchListTile(
                title: Text(strings.widgetPrivacy),
                value: settings.widgetFeelingAndGoal,
                onChanged: (on) =>
                    change(settings.copyWith(widgetFeelingAndGoal: on)),
              ),
              SwitchListTile(
                title: Text(strings.haptics),
                value: settings.haptics,
                onChanged: (on) => change(settings.copyWith(haptics: on)),
              ),
              ListTile(
                title: Text(strings.reducedMotion),
                subtitle: ChipGroup(
                  children: [
                    for (final value in ReducedMotion.values)
                      ChoiceChip(
                        label: Text(
                          switch (value) {
                            ReducedMotion.system => strings.motionSystem,
                            ReducedMotion.on => strings.motionOn,
                            ReducedMotion.off => strings.motionOff,
                          },
                          softWrap: true,
                          maxLines: 3,
                        ),
                        selected: settings.reducedMotion == value,
                        onSelected: (_) =>
                            change(settings.copyWith(reducedMotion: value)),
                      ),
                  ],
                ),
              ),
              ExpansionTile(
                title: Text(strings.feelings),
                subtitle: Text(strings.showOrHide),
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
                title: Text(strings.exportData),
                onTap: _viewModel.export,
              ),
              ListTile(title: Text(strings.deleteEverything), onTap: _delete),
              ListTile(
                title: Text(strings.syncAndBackup),
                trailing: Text(strings.later),
                enabled: false,
              ),
              const Divider(),
              ListTile(
                title: Text(strings.helpNow),
                subtitle: Text(strings.helpNowHint),
                onTap: () => reportLink(context, _viewModel.openHelpline()),
              ),
              ListTile(
                title: Text(strings.aboutAppRow),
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
