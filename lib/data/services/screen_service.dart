// Copyright the BizCath contributors.
import 'package:flutter/services.dart';

/// Keeps the screen on, through MainActivity.
class ScreenService {
  static const _channel = MethodChannel('com.bizcath.bookends/screen');

  Future<void> keepOn(bool on) => _channel.invokeMethod('keepOn', on);
}
