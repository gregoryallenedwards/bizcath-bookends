// Copyright the BizCath contributors.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bookends/app/dependencies.dart';
import 'package:bookends/data/services/clock_service.dart';
import 'package:bookends/data/services/database.dart';
import 'package:bookends/data/services/export_service.dart';
import 'package:bookends/data/services/haptic_service.dart';
import 'package:bookends/data/services/link_service.dart';
import 'package:bookends/data/services/platform_service.dart';
import 'package:bookends/data/services/screen_service.dart';
import 'package:bookends/data/services/share_service.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

class FakeShareService implements ShareService {
  final List<String> shared = [];
  final List<String> files = [];

  @override
  Future<void> shareText(String text) async => shared.add(text);

  /// What each shared file held while it was being shared.
  final List<String> contents = [];

  @override
  Future<void> shareFile(String path, String mimeType) async {
    files.add(path);
    contents.add(File(path).readAsStringSync());
  }
}

class FakeHapticService implements HapticService {
  int taps = 0;

  @override
  Future<void> gentle() async => taps++;
}

class FakeScreenService implements ScreenService {
  bool keptOn = false;

  @override
  Future<void> keepOn(bool on) async => keptOn = on;
}

class FakeLinkService implements LinkService {
  final List<Uri> opened = [];
  bool works = true;

  @override
  Future<bool> open(Uri address) async {
    opened.add(address);
    return works;
  }
}

class FakePlatformService implements PlatformService {
  final requested = StreamController<String>.broadcast();
  String? launchRoute;
  (int?, int?) reminders = (null, null);

  /// The first day on which reminders stay quiet, as told to Android.
  String? reminderPausedFrom;

  /// The days already done, as told to the reminders: morning, evening.
  (String?, String?) remindersDone = (null, null);
  int focusFinishes = 0;
  int permissionAsks = 0;
  final List<String> fired = [];

  /// Null when no focus notification is showing.
  (Duration, bool)? focus;
  List<Map<String, dynamic>> widgets = [];
  Map<String, dynamic> widgetPlan = {};
  bool notifications = true;
  int resets = 0;
  int settingsOpened = 0;
  int refreshes = 0;

  @override
  Stream<String> get routes => requested.stream;

  @override
  Future<String?> takeRoute() async {
    final route = launchRoute;
    launchRoute = null;
    return route;
  }

  @override
  Future<void> scheduleReminders({
    int? morningMinutes,
    int? eveningMinutes,
    String? morningDoneOn,
    String? eveningDoneOn,
    String? pausedFrom,
  }) async {
    reminderPausedFrom = pausedFrom;
    reminders = (morningMinutes, eveningMinutes);
    remindersDone = (morningDoneOn, eveningDoneOn);
  }

  @override
  Future<void> requestNotifications() async => permissionAsks++;

  @override
  Future<void> fireReminder(String kind) async => fired.add(kind);

  @override
  Future<void> showFocus(Duration left, {required bool paused}) async =>
      focus = (left, paused);

  @override
  Future<void> finishFocus() async {
    focus = null;
    focusFinishes++;
  }

  @override
  Future<void> hideFocus() async => focus = null;

  @override
  Future<bool> notificationsOn() async => notifications;

  @override
  Future<void> openNotificationSettings() async => settingsOpened++;

  @override
  Future<void> reset() async {
    resets++;
    focus = null;
  }

  @override
  Future<void> publishWidgets(String plan) async {
    widgetPlan = jsonDecode(plan) as Map<String, dynamic>;
    widgets = (widgetPlan['entries'] as List).cast<Map<String, dynamic>>();
  }

  @override
  Future<void> refreshWidgets() async => refreshes++;
}

/// An app on an in-memory database with a clock the test sets.
class TestApp {
  TestApp({DateTime? now, QueryExecutor? executor, Directory? cache})
    : time = now ?? DateTime(2026, 11, 26, 8) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    deps = Dependencies(
      database: AppDatabase(executor ?? NativeDatabase.memory()),
      clockService: ClockService(systemNow: () => time),
      shareService: share,
      exportService: ExportService(
        cacheDirectory: () async => cache ?? Directory.systemTemp,
      ),
      hapticService: haptics,
      screenService: screen,
      linkService: links,
      platformService: platform,
    );
  }

  DateTime time;
  final FakeShareService share = FakeShareService();
  final FakeHapticService haptics = FakeHapticService();
  final FakeScreenService screen = FakeScreenService();
  final FakeLinkService links = FakeLinkService();
  final FakePlatformService platform = FakePlatformService();
  late final Dependencies deps;

  void pass(Duration duration) => time = time.add(duration);

  static Future<TestApp> loaded({DateTime? now, Directory? cache}) async {
    final app = TestApp(now: now, cache: cache);
    await app.deps.load();
    return app;
  }
}
