// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/foundation.dart';

import '../../data/repositories/device_repository.dart';

// Both must match `version:` in pubspec.yaml; a test checks this.
const appVersion = '1.0.0';
const appBuildNumber = 8;

/// Screen N.
class AboutViewModel extends ChangeNotifier {
  AboutViewModel({required this._device, required this.debugBuild});

  final DeviceRepository _device;
  final bool debugBuild;

  static final maker = Uri.parse('https://gregoryallenedwards.com');
  static final channel = Uri.parse('https://www.youtube.com/@bizarrecathedral');
  static final moreApps = Uri.parse('https://bizarrecathedral.com');

  String get buildType =>
      debugBuild ? strings.buildDebug : strings.buildOfficial;

  Future<bool> open(Uri address) => _device.openLink(address);
}
