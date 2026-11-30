// Copyright the BizCath contributors.
import 'package:flutter/material.dart';

/// Returns the typed line, or null. With [text] it edits that line.
class WriteLineDialog extends StatefulWidget {
  const WriteLineDialog({super.key, this.text});

  final String? text;

  @override
  State<WriteLineDialog> createState() => _WriteLineDialogState();
}

class _WriteLineDialogState extends State<WriteLineDialog> {
  late String _text = widget.text ?? '';
  late final bool _editing = widget.text != null;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_editing ? 'Edit my line' : 'A line of my own'),
      scrollable: true,
      content: TextFormField(
        initialValue: widget.text,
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
          child: Text(_editing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
