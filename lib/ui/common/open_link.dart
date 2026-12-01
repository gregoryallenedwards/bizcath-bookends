// Copyright the BizCath contributors.
import 'package:flutter/material.dart';

import '../../l10n/strings.dart';

/// Says so if the link in [opening] could not be opened.
Future<void> reportLink(BuildContext context, Future<bool> opening) async {
  final messenger = ScaffoldMessenger.of(context);
  if (!await opening) {
    messenger.showSnackBar(SnackBar(content: Text(strings.linkFailed)));
  }
}
