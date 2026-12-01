// Copyright the BizCath contributors.
//
// docs/CORE_LOOP_SPEC.md sections 12 and 17: nothing the app shows, says,
// notifies or puts on a widget may speak of missing, losing, breaking, streaks
// or catching up. Every word is in the two string lists, so this reads them.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _banned = RegExp(
  r'\b(miss(ed|es|ing)?|los(e|es|ing|t)|break(s|ing)?|broke(n)?|streaks?|'
  r'catch(es|ing)?[ -]up)\b',
  caseSensitive: false,
);

void main() {
  test('no word the app shows speaks of missing, losing or catching up', () {
    final arb = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final xml = File('android/app/src/main/res/values/strings.xml')
        .readAsStringSync();
    final found = <String>[
      for (final entry in arb.entries)
        if (!entry.key.startsWith('@') &&
            _banned.hasMatch(entry.value as String))
          '${entry.key}: ${entry.value}',
      for (final match in RegExp(
        r'<string name="(\w+)">(.*?)</string>',
      ).allMatches(xml))
        if (_banned.hasMatch(match[2]!)) '${match[1]}: ${match[2]}',
    ];
    expect(found, isEmpty, reason: found.join('\n'));
  });

  test('the check itself catches each word', () {
    for (final text in [
      'You missed a day',
      'Nothing is lost',
      'Do not break the chain',
      'It broke',
      'A streak of days',
      'Catch up on it',
      'catching up',
      'Losing track',
    ]) {
      expect(_banned.hasMatch(text), isTrue, reason: text);
    }
    expect(_banned.hasMatch('A missing piece is fine'), isTrue);
    expect(_banned.hasMatch('Tomorrow is another day'), isFalse);
  });
}
