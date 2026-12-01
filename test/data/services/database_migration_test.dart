// Copyright the BizCath contributors.
import 'dart:io';

import 'package:bookends/data/repositories/settings_repository.dart';
import 'package:bookends/data/services/database.dart';
import 'package:bookends/domain/models/app_settings.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a milestone 2 database gains the newer settings, keeping data',
    () async {
      final folder = Directory.systemTemp.createTempSync('bookends');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/old.sqlite');

      // Make a database, then take it back to version 1.
      var db = AppDatabase(NativeDatabase(file));
      await SettingsRepository(db)
          .save(const AppSettings(firstRunDone: true, firstName: 'Sam'));
      await db.customStatement(
        'ALTER TABLE settings_rows DROP COLUMN background_sound',
      );
      await db.customStatement(
        'ALTER TABLE settings_rows DROP COLUMN widget_feeling_and_goal',
      );
      await db.customStatement('ALTER TABLE days DROP COLUMN line_text');
      await db.customStatement('DROP TABLE progress_rows');
      await db.customStatement('DROP TABLE visits');
      await db.customStatement('PRAGMA user_version = 1');
      await db.close();

      db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final settings = SettingsRepository(db);
      await settings.load();
      expect(settings.current.firstName, 'Sam');
      expect(settings.current.backgroundSound, isFalse);
      expect(settings.current.widgetFeelingAndGoal, isFalse);
    },
  );
}
