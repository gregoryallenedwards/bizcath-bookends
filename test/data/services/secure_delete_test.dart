// Copyright the BizCath contributors.
import 'dart:convert';
import 'dart:io';

import 'package:bookends/domain/models/day_record.dart';
import 'package:bookends/domain/models/note.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  /// Everything on disk beside the database, journals included.
  String bytesIn(Directory folder) => [
    for (final file in folder.listSync().whereType<File>())
      latin1.decode(file.readAsBytesSync()),
  ].join();

  Future<(TestApp, Directory)> start() async {
    final folder = Directory.systemTemp.createTempSync('bookends');
    final cache = Directory.systemTemp.createTempSync('bookends-cache');
    addTearDown(() => folder.deleteSync(recursive: true));
    addTearDown(() => cache.deleteSync(recursive: true));
    final app = TestApp(
      executor: NativeDatabase(File('${folder.path}/db.sqlite')),
      cache: cache,
    );
    addTearDown(app.deps.close);
    await app.deps.load();
    return (app, folder);
  }

  test('a deleted line and a cleared note leave nothing readable', () async {
    final (app, folder) = await start();
    final date = DateTime(2026, 11, 26);
    await app.deps.lines.addOwn('zzmarkerline', app.time);
    await app.deps.days.save(
      DayRecord(date: date),
      note: Note(date: date, from: NoteAuthor.cocoa, text: 'zzmarkernote'),
    );
    expect(bytesIn(folder), contains('zzmarkerline'));

    await app.deps.lines.deleteOwn(app.deps.lines.all.last.id);
    await app.deps.days.save(
      DayRecord(date: date),
      removeNoteFrom: NoteAuthor.cocoa,
    );
    expect(bytesIn(folder), isNot(contains('zzmarkerline')));
    expect(bytesIn(folder), isNot(contains('zzmarkernote')));
  });

  test('delete everything leaves nothing readable', () async {
    final (app, folder) = await start();
    await app.deps.lines.addOwn('zzmarkerline', app.time);
    await app.deps.progress.save('morning', {'why': 'zzmarkerdraft'});
    await app.deps.data.deleteEverything();
    expect(app.platform.resets, 1);
    expect(bytesIn(folder), isNot(contains('zzmarker')));
  });
}
