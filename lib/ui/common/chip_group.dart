// Copyright the BizCath contributors.
import 'package:flutter/material.dart';

/// Chips in rows. They are one group to a screen reader, so it reads them row
/// by row before going on to what follows.
class ChipGroup extends StatelessWidget {
  const ChipGroup({
    super.key,
    required this.children,
    this.alignment = WrapAlignment.start,
  });

  final List<Widget> children;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: Wrap(spacing: 8, alignment: alignment, children: children),
  );
}
