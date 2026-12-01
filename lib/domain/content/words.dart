// Copyright the BizCath contributors.
//
// Placeholder words from docs/SPEC.md sections 9 and 14.

import '../../l10n/strings.dart';

List<String> get toastTodayWords => [
  strings.toastToday1,
  strings.toastToday2,
  strings.toastToday3,
  strings.toastToday4,
  strings.toastToday5,
];

List<String> get toastQuestions => [
  strings.toastQuestion1,
  strings.toastQuestion2,
  strings.toastQuestion3,
  strings.toastQuestion4,
];

List<String> get cocoaQuestions => [
  strings.cocoaQuestion1,
  strings.cocoaQuestion2,
  strings.cocoaQuestion3,
  strings.cocoaQuestion4,
];

List<String> get goodnightWords => [
  strings.goodnight1,
  strings.goodnight2,
  strings.goodnight3,
  strings.goodnight4,
  strings.goodnight5,
];

String get cocoaEveningToday => strings.cocoaEveningToday;

/// One per day, never the same as the day before.
String wordsFor(DateTime date, List<String> choices) {
  final day =
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return choices[day % choices.length];
}
