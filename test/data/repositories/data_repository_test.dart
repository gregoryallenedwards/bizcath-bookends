// Copyright the BizCath contributors.
import 'dart:convert';
import 'dart:io';

import 'package:bookends/domain/models/app_settings.dart';
import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/feeling.dart';
import 'package:bookends/domain/models/note.dart';
import 'package:bookends/domain/models/steady.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  final date = DateTime(2026, 11, 26);

  Future<(TestApp, Directory)> filled() async {
    final cache = Directory.systemTemp.createTempSync('bookends');
    addTearDown(() => cache.deleteSync(recursive: true));
    final app = await TestApp.loaded(cache: cache);
    addTearDown(app.deps.close);
    await app.deps.settings.save(
      const AppSettings(firstRunDone: true, firstName: 'Sam'),
    );
    await app.deps.days.save(
      DayRecord(
        date: date,
        evening: Evening(
          completedAt: date,
          checkIn: const CheckIn(feeling: Feeling.notSure),
        ),
      ),
      note: Note(date: date, from: NoteAuthor.cocoa, text: 'Hello.'),
    );
    await app.deps.lines.addOwn('Mine.', date);
    await app.deps.steady.add(
      SteadySession(
        kind: SteadyKind.focus,
        lengthMinutes: 25,
        startedAt: date,
        completed: true,
      ),
    );
    return (app, cache);
  }

  test('exports everything as one readable JSON file', () async {
    final (app, _) = await filled();
    await app.deps.data.shareExport(date);
    final json = jsonDecode(app.share.contents.single) as Map<String, dynamic>;
    // Gone from the cache once shared.
    expect(File(app.share.files.single).existsSync(), isFalse);
    expect(json['days'][0]['date'], '2026-11-26');
    expect(json['days'][0]['evening']['feeling'], 'not sure');
    expect(json['notes'][0]['text'], 'Hello.');
    expect(json['lines'], hasLength(22));
    expect(json['steadySessions'][0]['kind'], 'focus');
    expect(json['settings']['firstName'], 'Sam');
  });

  test('delete everything wipes data, exports and first run', () async {
    final (app, cache) = await filled();
    await app.deps.data.shareExport(date);
    await app.deps.data.deleteEverything();
    expect(app.deps.settings.current.firstRunDone, isFalse);
    expect(app.deps.settings.current.firstName, isNull);
    expect(app.deps.days.daysShownUp, 0);
    expect(app.deps.days.notes, isEmpty);
    expect(app.deps.lines.all, hasLength(21));
    expect(app.deps.steady.all, isEmpty);
    expect(cache.listSync(), isEmpty);
    expect(app.platform.resets, 1);
  });

  test('copies the share sheet kept are removed at the next start', () async {
    final (app, cache) = await filled();
    File('${cache.path}/share_plus/copy.json').createSync(recursive: true);
    await app.deps.load();
    expect(cache.listSync(), isEmpty);
  });
}
