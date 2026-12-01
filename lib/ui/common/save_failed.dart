// Copyright the BizCath contributors.
import 'package:flutter/material.dart';

import 'messages.dart';

/// Shown above a button whose save did not work.
class SaveFailed extends StatelessWidget {
  const SaveFailed({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(liveRegion: true, child: const Text(saveFailedMessage)),
  );
}
