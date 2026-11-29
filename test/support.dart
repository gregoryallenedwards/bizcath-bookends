// Copyright the BizCath contributors.
import 'dart:io';

import 'package:bookends/app/dependencies.dart';
import 'package:bookends/data/services/clock_service.dart';
import 'package:bookends/data/services/database.dart';
import 'package:bookends/data/services/export_service.dart';
import 'package:bookends/data/services/haptic_service.dart';
import 'package:bookends/data/services/link_service.dart';
import 'package:bookends/data/services/screen_service.dart';
import 'package:bookends/data/services/share_service.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

class FakeShareService implements ShareService {
  final List<String> shared = [];
  final List<String> files = [];

  @override
  Future<void> shareText(String text) async => shared.add(text);

  @override
  Future<void> shareFile(String path, String mimeType) async => files.add(path);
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

  @override
  Future<bool> open(Uri address) async {
    opened.add(address);
    return true;
  }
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
    );
  }

  DateTime time;
  final FakeShareService share = FakeShareService();
  final FakeHapticService haptics = FakeHapticService();
  final FakeScreenService screen = FakeScreenService();
  final FakeLinkService links = FakeLinkService();
  late final Dependencies deps;

  void pass(Duration duration) => time = time.add(duration);

  static Future<TestApp> loaded({DateTime? now, Directory? cache}) async {
    final app = TestApp(now: now, cache: cache);
    await app.deps.load();
    return app;
  }
}
