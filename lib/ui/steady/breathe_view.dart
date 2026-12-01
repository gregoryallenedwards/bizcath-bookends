// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';

import '../../domain/models/app_settings.dart';
import 'breathe_view_model.dart';

/// "2:41"
String countdownLabel(Duration left) {
  final seconds = (left.inMilliseconds / 1000).ceil();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

bool reduceMotion(BuildContext context, ReducedMotion setting) =>
    switch (setting) {
      ReducedMotion.on => true,
      ReducedMotion.off => false,
      ReducedMotion.system => MediaQuery.disableAnimationsOf(context),
    };

/// The circle, the words and the time left. With reduced motion there is no
/// circle, only the words and a count.
class BreatheView extends StatelessWidget {
  const BreatheView({super.key, required this.viewModel});

  final BreatheViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final moment = viewModel.moment;
    final still = reduceMotion(context, viewModel.reducedMotion);
    return Column(
      children: [
        if (!still)
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 220,
              child: Center(
                child: Container(
                  width: 90 + 130 * moment.size,
                  height: 90 + 130 * moment.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.onSurface,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),
        // Announced as it changes, and apart from the countdown, which would
        // otherwise be read out every second.
        Semantics(
          container: true,
          liveRegion: true,
          child: Text(
            moment.phase.words,
            style: theme.textTheme.headlineMedium,
          ),
        ),
        if (still)
          Semantics(
            container: true,
            child: Text(
              '${moment.second}',
              style: theme.textTheme.displayMedium,
            ),
          ),
        const SizedBox(height: 8),
        Semantics(
          container: true,
          child: Text(strings.timeLeft(countdownLabel(viewModel.left))),
        ),
      ],
    );
  }
}
