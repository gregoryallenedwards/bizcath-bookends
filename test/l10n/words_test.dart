// Copyright the BizCath contributors.
//
// docs/WORDS.md is made from the two string lists. To write it again after
// changing them: UPDATE_WORDS=1 flutter test test/l10n/words_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _arb = 'lib/l10n/app_en.arb';
const _android = 'android/app/src/main/res/values/strings.xml';
const _words = 'docs/WORDS.md';
const _sources = {'spec', 'PDF', 'builder placeholder'};

String _cell(String text) =>
    text.replaceAll('\n', ' ⏎ ').replaceAll('|', r'\|');

String _row(String key, String where, String source, String english) =>
    '| `$key` | ${_cell(where)} | $source | ${_cell(english)} |';

const _header = ['| Key | Where | Source | English |', '|---|---|---|---|'];

List<String> _appRows() {
  final arb = jsonDecode(File(_arb).readAsStringSync()) as Map<String, dynamic>;
  final lines = <String>[];
  String? section;
  for (final entry in arb.entries) {
    if (entry.key.startsWith('@')) continue;
    final about = arb['@${entry.key}'] as Map<String, dynamic>?;
    expect(about, isNotNull, reason: '${entry.key} has no description');
    expect(_sources, contains(about!['x-source']), reason: entry.key);
    if (about['x-section'] != section) {
      section = about['x-section'] as String;
      lines.addAll(['', '### $section', '', ..._header]);
    }
    lines.add(
      _row(
        entry.key,
        about['description'] as String,
        about['x-source'] as String,
        entry.value as String,
      ),
    );
  }
  return lines;
}

List<String> _androidRows() {
  final xml = File(_android).readAsStringSync();
  final pattern = RegExp(
    r'<!-- (spec|PDF|builder placeholder) \| (.*?) -->\s*<string name="(\w+)">(.*?)</string>',
  );
  final rows = [
    for (final match in pattern.allMatches(xml))
      _row(
        match[3]!,
        match[2]!,
        match[1]!,
        match[4]!.replaceAll(r"\'", "'").replaceAll('&amp;', '&'),
      ),
  ];
  expect(
    rows,
    hasLength('<string '.allMatches(xml).length),
    reason: 'every Android string needs a "source | where" comment',
  );
  return [..._header, ...rows];
}

String _document() => [
  '# Words',
  '',
  'Every word the app shows or speaks, except the debug menu. All of it is',
  'placeholder wording until the wording pass. "Source" says where a string',
  'came from: the spec, the screens PDF, or the builder.',
  '',
  'Made from `$_arb` and `$_android`;',
  'do not edit by hand (see `test/l10n/words_test.dart`).',
  '',
  '## App (`$_arb`)',
  ..._appRows(),
  '',
  '## Android: launcher, notifications, widgets (`strings.xml`)',
  '',
  ..._androidRows(),
  '',
].join('\n');

void main() {
  test('docs/WORDS.md lists every string with its source', () {
    final document = _document();
    if (Platform.environment['UPDATE_WORDS'] != null) {
      File(_words).writeAsStringSync(document);
    }
    expect(File(_words).readAsStringSync(), document);
  });

  // A phrase in quotes outside the lists would be missed by the wording pass.
  test('no wording is written into the code', () {
    final literal = RegExp(r'''r?'(?:[^'\\]|\\.)*'|r?"(?:[^"\\]|\\.)*"''');
    final inside = RegExp(r'\$\{[^}]*\}|\$\w+');
    final phrase = RegExp('[A-Za-z] [A-Za-z]');
    final found = <String>[];
    for (final folder in ['lib/app', 'lib/domain', 'lib/ui']) {
      for (final file in Directory(folder).listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        if (file.path.contains('/ui/debug/')) continue;
        for (final line in file.readAsLinesSync()) {
          final code = line.split('//').first;
          if (code.startsWith('import ')) continue;
          for (final match in literal.allMatches(code)) {
            if (phrase.hasMatch(match[0]!.replaceAll(inside, ''))) {
              found.add('${file.path}: ${line.trim()}');
            }
          }
        }
      }
    }
    expect(found, isEmpty);
  });
}
