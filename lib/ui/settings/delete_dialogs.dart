// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';

/// Two separate steps; true only if both are confirmed.
Future<bool> confirmDeleteEverything(BuildContext context) async {
  Future<bool> ask(String title, String body, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          scrollable: true,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(yes),
            ),
          ],
        ),
      ) ??
      false;

  final first = await ask(
    strings.deleteAllTitle,
    strings.deleteAllBody,
    strings.continueLabel,
  );
  if (!first || !context.mounted) return false;
  return ask(strings.areYouSure, strings.cannotBeUndone, strings.delete);
}
