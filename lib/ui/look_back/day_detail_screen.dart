// Copyright the BizCath contributors.
import 'package:flutter/material.dart';

import '../common/date_labels.dart';
import '../common/info_card.dart';
import 'day_detail_view_model.dart';
import '../common/screen_bar.dart';

class DayDetailScreen extends StatefulWidget {
  const DayDetailScreen({super.key, required this.createViewModel});

  final DayDetailViewModel Function() createViewModel;

  @override
  State<DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends State<DayDetailScreen> {
  late final DayDetailViewModel _viewModel = widget.createViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: screenBar(context, dateLabel(_viewModel.date)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final section in _viewModel.sections) ...[
              InfoCard(title: section.title, body: section.lines.join('\n')),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
