// Copyright the BizCath contributors.
import 'package:flutter/material.dart';

/// A text field with its label above it, where it can wrap. A label inside the
/// field is cut off at large text sizes.
class LabelledField extends StatelessWidget {
  const LabelledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Text(label), const SizedBox(height: 4), child],
    ),
  );
}
