// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../domain/models/day_record.dart';
import '../common/date_labels.dart';
import '../common/info_card.dart';
import 'calendar.dart';
import 'look_back_view_model.dart';
import '../common/screen_bar.dart';
import '../common/chip_group.dart';

class LookBackScreen extends StatefulWidget {
  const LookBackScreen({super.key, required this.createViewModel});

  final LookBackViewModel Function() createViewModel;

  @override
  State<LookBackScreen> createState() => _LookBackScreenState();
}

class _LookBackScreenState extends State<LookBackScreen> {
  late final LookBackViewModel _viewModel = widget.createViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _open(DateTime date) => context.push(Routes.day(date));

  List<DateTime> _month(int year, int month) => [
    for (var day = 1; day <= DateTime(year, month + 1, 0).day; day++)
      DateTime(year, month, day),
  ];

  Widget _calendar() {
    final first = _viewModel.first;
    return switch (_viewModel.period) {
      LookBackPeriod.week => DayGrid(
        dates: [
          for (var i = 0; i < 7; i++)
            DateTime(first.year, first.month, first.day + i),
        ],
        lookUp: _viewModel.dayFor,
        onOpen: _open,
      ),
      LookBackPeriod.month => DayGrid(
        dates: _month(first.year, first.month),
        lookUp: _viewModel.dayFor,
        onOpen: _open,
      ),
      LookBackPeriod.year => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var month = 1; month <= 12; month++) ...[
            Text(monthName(month)),
            DayGrid(
              dates: _month(first.year, month),
              lookUp: _viewModel.dayFor,
              onOpen: _open,
              compact: true,
            ),
          ],
        ],
      ),
    };
  }

  Widget _row(DayRecord day) => ListTile(
    title: Text(dateLabel(day.date)),
    subtitle: Text(
      strings.fromTo(
        day.morning?.checkIn.feeling?.label ?? strings.noCheckIn,
        day.evening?.checkIn.feeling?.label ?? strings.noCheckIn,
      ),
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => _open(day.date),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: screenBar(context, strings.tabLookBack),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final noticed = _viewModel.noticed;
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: _viewModel.period.previousLabel,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _viewModel.canGoBack
                        ? _viewModel.previous
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      _viewModel.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: _viewModel.period.nextLabel,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _viewModel.canGoForward ? _viewModel.next : null,
                  ),
                ],
              ),
              ChipGroup(
                children: [
                  for (final period in LookBackPeriod.values)
                    ChoiceChip(
                      label: Text(period.label, softWrap: true, maxLines: 3),
                      selected: _viewModel.period == period,
                      onSelected: (_) => _viewModel.setPeriod(period),
                    ),
                ],
              ),
              Text(strings.calendarLegend),
              const SizedBox(height: 8),
              _calendar(),
              const SizedBox(height: 12),
              if (noticed.isNotEmpty)
                InfoCard(
                  title: strings.noticedTitle,
                  body: [...noticed, strings.basedOnAll].join('\n'),
                ),
              if (_viewModel.recent.isNotEmpty) ...[
                const SizedBox(height: 12),
                Semantics(
                  header: true,
                  child: Text(
                    strings.recentDays,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                for (final day in _viewModel.recent) _row(day),
              ],
            ],
          );
        },
      ),
    );
  }
}
