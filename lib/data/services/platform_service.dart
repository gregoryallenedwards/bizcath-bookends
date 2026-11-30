// Copyright the BizCath contributors.
import 'dart:async';

import 'package:flutter/services.dart';

/// Notifications, widgets and launch requests, handled by the Android code.
class PlatformService {
  static const _channel = MethodChannel('com.bizcath.bookends/system');

  final _routes = StreamController<String>.broadcast();
  bool _listening = false;

  /// Screens asked for while the app is already open.
  Stream<String> get routes {
    if (!_listening) {
      _listening = true;
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'openRoute') _routes.add(call.arguments as String);
      });
    }
    return _routes.stream;
  }

  /// The screen the app was started for, once.
  Future<String?> takeRoute() => _channel.invokeMethod<String>('takeRoute');

  Future<void> scheduleReminders({
    int? morningMinutes,
    int? eveningMinutes,
    String? morningDoneOn,
    String? eveningDoneOn,
  }) => _channel.invokeMethod('scheduleReminders', {
    'morningMinutes': morningMinutes,
    'eveningMinutes': eveningMinutes,
    'morningDoneOn': morningDoneOn,
    'eveningDoneOn': eveningDoneOn,
  });

  Future<void> requestNotifications() =>
      _channel.invokeMethod('requestNotifications');

  Future<void> fireReminder(String kind) =>
      _channel.invokeMethod('fireReminder', kind);

  Future<void> showFocus(Duration left, {required bool paused}) =>
      _channel.invokeMethod('showFocus', {
        'millisLeft': left.inMilliseconds,
        'paused': paused,
      });

  Future<void> finishFocus() => _channel.invokeMethod('finishFocus');

  Future<void> hideFocus() => _channel.invokeMethod('hideFocus');

  Future<void> publishWidgets(String entries) =>
      _channel.invokeMethod('publishWidgets', entries);

  Future<void> refreshWidgets() => _channel.invokeMethod('refreshWidgets');
}
