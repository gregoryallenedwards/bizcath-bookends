// Copyright the BizCath contributors.

import '../../l10n/strings.dart';

List<String> get _weekdays => [
  strings.monday,
  strings.tuesday,
  strings.wednesday,
  strings.thursday,
  strings.friday,
  strings.saturday,
  strings.sunday,
];

List<String> get _months => [
  strings.january,
  strings.february,
  strings.march,
  strings.april,
  strings.may,
  strings.june,
  strings.july,
  strings.august,
  strings.september,
  strings.october,
  strings.november,
  strings.december,
];

String monthName(int month) => _months[month - 1];

/// 24-hour time, for example "07:42".
String timeLabel(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// A time of day given in minutes after midnight.
String minutesLabel(int minutes) => timeLabel(DateTime(2000, 1, 1, 0, minutes));

/// For example "Thursday 26 November".
String dateLabel(DateTime date) => strings.fullDate(
  _weekdays[date.weekday - 1],
  date.day,
  _months[date.month - 1],
);
