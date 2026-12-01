// Copyright the BizCath contributors.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // What Gradle put together from the app and every package, as it goes into
  // the APK. Build the release APK first.
  const merged =
      'build/app/intermediates/merged_manifests/release/'
      'processReleaseManifest/AndroidManifest.xml';

  test(
    'the release build asks for no INTERNET permission',
    () {
      final manifest = File(merged).readAsStringSync();
      expect(manifest, contains('com.bizcath.bookends'));
      expect(manifest, isNot(contains('android.permission.INTERNET')));
    },
    skip: File(merged).existsSync()
        ? false
        : 'no release build yet: run flutter build apk --release first',
  );

  test('exact alarms are for the end of a focus session only', () {
    const kotlin = 'android/app/src/main/kotlin/com/bizcath/bookends';
    final reminders = File('$kotlin/Reminders.kt').readAsStringSync();
    expect(reminders, isNot(contains('setExact')));
  });
}
