// Copyright the BizCath contributors.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../domain/models/day_record.dart';
import '../common/date_labels.dart';
import '../common/info_card.dart';
import 'calendar.dart';
import 'look_back_view_model.dart';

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
      '${day.morning?.checkIn.feeling?.label ?? 'no check-in'} → '
      '${day.evening?.checkIn.feeling?.label ?? 'no check-in'}',
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => _open(day.date),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Look back')),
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
                    tooltip: 'Previous ${_viewModel.period.name}',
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
                    tooltip: 'Next ${_viewModel.period.name}',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _viewModel.canGoForward ? _viewModel.next : null,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final period in LookBackPeriod.values)
                    ChoiceChip(
                      label: Text(period.label),
                      selected: _viewModel.period == period,
                      onSelected: (_) => _viewModel.setPeriod(period),
                    ),
                ],
              ),
              const Text('top: morning · bottom: evening'),
              const SizedBox(height: 8),
              _calendar(),
              const SizedBox(height: 12),
              if (noticed.isNotEmpty)
                InfoCard(title: "What we've noticed", body: noticed.join('\n')),
              for (final day in _viewModel.listed) _row(day),
            ],
          );
        },
      ),
    );
  }
}
