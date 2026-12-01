// Copyright the BizCath contributors.
//
// Section 9.3 of the spec.
import '../../l10n/strings.dart';
import '../models/line.dart';

List<String> get _toastLines => [
  strings.toastLine1,
  strings.toastLine2,
  strings.toastLine3,
  strings.toastLine4,
  strings.toastLine5,
  strings.toastLine6,
  strings.toastLine7,
  strings.toastLine8,
  strings.toastLine9,
  strings.toastLine10,
  strings.toastLine11,
  strings.toastLine12,
  strings.toastLine13,
  strings.toastLine14,
  strings.toastLine15,
  strings.toastLine16,
  strings.toastLine17,
  strings.toastLine18,
  strings.toastLine19,
  strings.toastLine20,
];

final List<Line> placeholderLines = [
  for (var i = 0; i < _toastLines.length; i++)
    Line(
      id: 'toast-${i + 1}',
      text: _toastLines[i],
      source: LineSource.toast,
      createdAt: DateTime(2026, 11, 26),
    ),
  Line(
    id: 'found-1',
    text: strings.foundLine,
    source: LineSource.found,
    author: strings.foundAuthor,
    work: strings.foundWork,
    year: strings.foundYear,
    createdAt: DateTime(2026, 11, 26),
  ),
];
