// Copyright the BizCath contributors.
import 'package:flutter/material.dart';

/// Returns the typed line, or null.
class WriteLineDialog extends StatefulWidget {
  const WriteLineDialog({super.key});

  @override
  State<WriteLineDialog> createState() => _WriteLineDialogState();
}

class _WriteLineDialogState extends State<WriteLineDialog> {
  String _text = '';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('A line of my own'),
      scrollable: true,
      content: TextField(
        autofocus: true,
        maxLength: 140,
        minLines: 2,
        maxLines: null,
        onChanged: (text) => _text = text,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _text),
          child: const Text('Add'),
        ),
      ],
    );
  }
}
