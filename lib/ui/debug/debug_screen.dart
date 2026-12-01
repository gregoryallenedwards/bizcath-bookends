// Copyright the BizCath contributors.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/repositories/reminder_repository.dart' show ReminderKind;
import '../../domain/models/today_state.dart';
import '../../domain/models/visit.dart';
import '../common/date_labels.dart';
import 'debug_view_model.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key, required this.viewModel});

  final DebugViewModel viewModel;

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  DebugViewModel get viewModel => widget.viewModel;
  int _days = 7;

  static const _dayChoices = [1, 7, 28, 90];

  static const _jumps = {
    TodayState.beforeMorning: 'Before the morning',
    TodayState.duringDay: 'During the day',
    TodayState.evening: 'Evening',
    TodayState.night: 'Night',
  };

  Future<void> _pickVisitDay(BuildContext context) async {
    final now = viewModel.now;
    final date = await showDatePicker(
      context: context,
      initialDate: viewModel.visitDay ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (date != null) viewModel.setVisitDay(date);
  }

  Future<void> _showState(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Calculated state'),
      content: SingleChildScrollView(
        child: SelectableText(viewModel.stateText),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  Future<void> _pickMoment(BuildContext context) async {
    final now = viewModel.now;
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null) return;
    viewModel.overrideClock(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Debug menu')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${viewModel.isOverridden ? 'Overridden' : 'Real'} clock: '
              '${timeLabel(viewModel.now)} · ${dateLabel(viewModel.now)}',
            ),
            const SizedBox(height: 16),
            const Text('Jump to (sample data, nothing is saved)'),
            for (final jump in _jumps.entries)
              OutlinedButton(
                onPressed: () {
                  viewModel.jumpTo(jump.key);
                  context.go(Routes.today);
                },
                child: Text(jump.value),
              ),
            const SizedBox(height: 16),
            const Text('Move the clock only'),
            OutlinedButton(
              onPressed: () {
                viewModel.moveToThisEvening();
                context.go(Routes.today);
              },
              child: const Text('To this evening'),
            ),
            OutlinedButton(
              onPressed: () {
                viewModel.moveToNextMorning();
                context.go(Routes.today);
              },
              child: const Text('To next morning'),
            ),
            OutlinedButton(
              onPressed: () => _pickMoment(context),
              child: const Text('Pick a date and time'),
            ),
            OutlinedButton(
              onPressed: viewModel.isOverridden ? viewModel.useRealClock : null,
              child: const Text('Use the real clock'),
            ),
            const SizedBox(height: 16),
            const Text('Core loop'),
            SwitchListTile(
              title: const Text('Use real data'),
              subtitle: Text(
                viewModel.useRealData
                    ? 'Visits are stored for real'
                    : 'Visits are shown only, nothing is saved',
              ),
              value: viewModel.useRealData,
              onChanged: viewModel.setUseRealData,
            ),
            OutlinedButton(
              onPressed: () => _pickVisitDay(context),
              child: Text(
                viewModel.visitDay == null
                    ? 'Visits go on the clock\'s day (tap to pick)'
                    : 'Visits go on ${dateLabel(viewModel.visitDay!)}',
              ),
            ),
            OutlinedButton(
              onPressed: () => viewModel.addVisit(VisitKind.morning),
              child: const Text('Add a counted morning'),
            ),
            OutlinedButton(
              onPressed: () => viewModel.addVisit(VisitKind.evening),
              child: const Text('Add a counted evening'),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final days in _dayChoices)
                  ChoiceChip(
                    label: Text('$days days'),
                    selected: _days == days,
                    onSelected: (_) => setState(() => _days = days),
                  ),
              ],
            ),
            for (final pattern in DayPattern.values)
              OutlinedButton(
                onPressed: () async {
                  await viewModel.simulateDays(_days, pattern);
                  if (context.mounted) context.go(Routes.today);
                },
                child: Text('$_days days pass: ${pattern.label}'),
              ),
            OutlinedButton(
              onPressed: () {
                viewModel.jumpToNextMonday();
                context.go(Routes.today);
              },
              child: const Text('Jump to the next Monday'),
            ),
            OutlinedButton(
              onPressed: () => _showState(context),
              child: const Text('Show the calculated state'),
            ),
            const SizedBox(height: 16),
            const Text('Reminders and widgets'),
            OutlinedButton(
              onPressed: () => viewModel.fireReminder(ReminderKind.morning),
              child: const Text('Fire the morning notification'),
            ),
            OutlinedButton(
              onPressed: () => viewModel.fireReminder(ReminderKind.evening),
              child: const Text('Fire the evening notification'),
            ),
            OutlinedButton(
              onPressed: viewModel.refreshWidgets,
              child: const Text('Refresh the widgets'),
            ),
            const SizedBox(height: 16),
            const Text('Data'),
            OutlinedButton(
              onPressed: () async {
                await viewModel.seedThirtyDays();
                if (context.mounted) context.go(Routes.today);
              },
              child: const Text('Seed 30 days'),
            ),
            OutlinedButton(
              onPressed: () async {
                await viewModel.clearAll();
                if (context.mounted) context.go(Routes.today);
              },
              child: const Text('Clear all data'),
            ),
            OutlinedButton(
              onPressed: () async {
                await viewModel.resetFirstRun();
                if (context.mounted) context.go(Routes.today);
              },
              child: const Text('Reset first run'),
            ),
          ],
        ),
      ),
    );
  }
}
