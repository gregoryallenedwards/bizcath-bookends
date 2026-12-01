// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';

/// Shown above a button whose save did not work.
class SaveFailed extends StatelessWidget {
  const SaveFailed({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(liveRegion: true, child: Text(strings.saveFailed)),
  );
}
