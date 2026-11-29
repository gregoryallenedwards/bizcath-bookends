// Copyright the BizCath contributors.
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
              child: const Text('Cancel'),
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
    'Delete everything?',
    'Your days, lines, notes and settings on this phone will be removed.',
    'Continue',
  );
  if (!first || !context.mounted) return false;
  return ask('Are you sure?', 'This cannot be undone.', 'Delete');
}
