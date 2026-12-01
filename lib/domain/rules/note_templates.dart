// Copyright the BizCath contributors.
//
// Section 9.4 of the spec.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';
import '../models/day_record.dart';
import '../models/feeling.dart';

bool _hasName(String? firstName) => (firstName?.trim() ?? '').isNotEmpty;

String _name(String? firstName) =>
    _hasName(firstName) ? firstName!.trim() : strings.noteNoName;

String _sentence(String text) =>
    RegExp(r'[.!?]$').hasMatch(text) ? text : '$text.';

String cocoaNote({
  required String? firstName,
  Feeling? feeling,
  String? goal,
  GoalOutcome? outcome,
  String? goodThing,
}) {
  final name = _name(firstName);
  var first = feeling == null
      ? strings.noteStoppedBy(name)
      : _hasName(firstName)
      ? strings.noteWasTonight(name, feeling.label)
      : strings.noteWereTonight(name, feeling.label);
  if (goal != null && outcome != null) {
    first = switch (outcome) {
      GoalOutcome.did => strings.noteAndDid(first, goal),
      GoalOutcome.partly => strings.noteAndPartly(first, goal),
      GoalOutcome.notToday => strings.noteAndNot(first, goal),
    };
  }
  return [
    _sentence(first),
    if (goodThing != null) _sentence(strings.noteGoodThing(goodThing)),
    strings.noteBeGentle,
  ].join(' ');
}

String toastNote({required String? firstName, Feeling? feeling, String? goal}) {
  final name = _name(firstName);
  final carrying = goal ?? strings.noteNothing;
  final named = _hasName(firstName);
  final started = feeling == null
      ? named
            ? strings.noteStartedIs(name, carrying)
            : strings.noteStartedAre(name, carrying)
      : named
      ? strings.noteStartedFeelingIs(name, feeling.label, carrying)
      : strings.noteStartedFeelingAre(name, feeling.label, carrying);
  return '${_sentence(started)} ${strings.noteLookAfter}';
}
