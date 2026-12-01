// Copyright the BizCath contributors.
import '../services/haptic_service.dart';
import '../services/link_service.dart';
import '../services/screen_service.dart';

/// Things the phone does for the app: a gentle tap, the screen, the browser.
class DeviceRepository {
  DeviceRepository(this._haptics, this._screen, this._links);

  final HapticService _haptics;
  final ScreenService _screen;
  final LinkService _links;

  Future<void> gentleTap() => _haptics.gentle();

  Future<void> keepScreenOn(bool on) => _screen.keepOn(on);

  /// False if nothing could open it.
  Future<bool> openLink(Uri address) async {
    try {
      return await _links.open(address);
    } on Exception {
      return false;
    }
  }
}
