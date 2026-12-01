// Copyright the BizCath contributors.
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// An app bar whose title wraps, and grows the bar, rather than being cut off
/// at large text sizes.
AppBar screenBar(BuildContext context, String title, {Widget? leading}) {
  // The same limit the app bar itself puts on its title's text size.
  final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.34);
  final painter = TextPainter(
    text: TextSpan(text: title, style: Theme.of(context).textTheme.titleLarge),
    textDirection: Directionality.of(context),
    textScaler: scaler,
  )..layout(maxWidth: math.max(0, MediaQuery.sizeOf(context).width - 88));
  final height = math.max(kToolbarHeight, painter.height + 16);
  painter.dispose();
  return AppBar(
    leading: leading,
    toolbarHeight: height,
    title: Text(
      title,
      softWrap: true,
      maxLines: 3,
      overflow: TextOverflow.visible,
    ),
  );
}
