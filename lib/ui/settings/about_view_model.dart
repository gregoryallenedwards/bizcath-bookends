// Copyright the BizCath contributors.
import 'package:flutter/foundation.dart';

import '../../data/repositories/device_repository.dart';

const appVersion = '1.0.0';

/// Screen N.
class AboutViewModel extends ChangeNotifier {
  AboutViewModel({required this._device, required this.debugBuild});

  final DeviceRepository _device;
  final bool debugBuild;

  static final maker = Uri.parse('https://gregoryallenedwards.com');
  static final channel = Uri.parse('https://www.youtube.com/@bizarrecathedral');
  static final moreApps = Uri.parse('https://bizarrecathedral.com');

  String get buildType => debugBuild ? 'debug' : 'official';

  Future<bool> open(Uri address) => _device.openLink(address);
}
