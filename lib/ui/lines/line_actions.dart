// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';

import '../../domain/models/line.dart';
import 'lines_view_model.dart';
import 'write_line_dialog.dart';

enum _Action { edit, delete }

/// Edit or delete one of the user's own lines.
Future<void> showOwnLineActions(
  BuildContext context,
  LinesViewModel viewModel,
  Line line,
) async {
  final action = await showDialog<_Action>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(line.text),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, _Action.edit),
          child: Text(strings.edit),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, _Action.delete),
          child: Text(strings.delete),
        ),
      ],
    ),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _Action.edit:
      final text = await showDialog<String>(
        context: context,
        builder: (context) => WriteLineDialog(text: line.text),
      );
      if (text != null) await viewModel.editOwn(line, text);
    case _Action.delete:
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(strings.deleteLineTitle),
          scrollable: true,
          content: Text(line.text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.keepIt),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(strings.deleteLine),
            ),
          ],
        ),
      );
      if (sure ?? false) await viewModel.deleteOwn(line);
  }
}
