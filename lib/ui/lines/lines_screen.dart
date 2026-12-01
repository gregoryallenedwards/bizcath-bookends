// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';

import '../../domain/models/line.dart';
import '../../domain/models/note.dart';
import '../common/date_labels.dart';
import 'line_actions.dart';
import 'lines_view_model.dart';
import 'write_line_dialog.dart';
import '../common/screen_bar.dart';
import '../common/chip_group.dart';

class LinesScreen extends StatefulWidget {
  const LinesScreen({super.key, required this.createViewModel});

  final LinesViewModel Function() createViewModel;

  @override
  State<LinesScreen> createState() => _LinesScreenState();
}

class _LinesScreenState extends State<LinesScreen> {
  late final LinesViewModel _viewModel = widget.createViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _write() async {
    final text = await showDialog<String>(
      context: context,
      builder: (context) => const WriteLineDialog(),
    );
    if (text != null) await _viewModel.addOwn(text);
  }

  Widget _line(Line line) => ListTile(
    title: Text(line.text),
    subtitle: Text(line.attribution),
    trailing: IconButton(
      tooltip: line.favourite ? strings.removeFromSaved : strings.save,
      icon: Icon(line.favourite ? Icons.favorite : Icons.favorite_border),
      onPressed: () => _viewModel.toggleSave(line),
    ),
    onTap: line.source == LineSource.own
        ? () => showOwnLineActions(context, _viewModel, line)
        : null,
    onLongPress: () => _viewModel.share(line),
  );

  Widget _empty(String text) =>
      Padding(padding: const EdgeInsets.all(16), child: Text(text));

  List<Widget> _content(BuildContext context) => switch (_viewModel.tab) {
    LinesTab.saved => [
      if (_viewModel.saved.isEmpty) _empty(strings.linesSavedEmpty),
      for (final line in _viewModel.saved) _line(line),
    ],
    LinesTab.own => [
      SwitchListTile(
        title: Text(strings.useMyLines),
        value: _viewModel.useMyLines,
        onChanged: _viewModel.setUseMyLines,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: OutlinedButton(
          onPressed: _write,
          child: Text(strings.writeALine),
        ),
      ),
      for (final line in _viewModel.own) _line(line),
    ],
    LinesTab.notes => [
      if (_viewModel.notes.isEmpty) _empty(strings.linesNotesEmpty),
      for (final day in _viewModel.notes.entries) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            dateLabel(day.key),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (final note in day.value)
          ListTile(
            title: Text(note.text),
            subtitle: Text(
              note.from == NoteAuthor.toast
                  ? strings.toastToCocoa
                  : strings.cocoaToToast,
            ),
          ),
      ],
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: screenBar(context, strings.tabLines),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => ListView(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ChipGroup(
                children: [
                  for (final tab in LinesTab.values)
                    ChoiceChip(
                      label: Text(tab.label, softWrap: true, maxLines: 3),
                      selected: _viewModel.tab == tab,
                      onSelected: (_) => _viewModel.setTab(tab),
                    ),
                ],
              ),
            ),
            ..._content(context),
          ],
        ),
      ),
    );
  }
}
