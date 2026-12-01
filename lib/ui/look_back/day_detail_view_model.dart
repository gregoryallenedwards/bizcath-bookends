// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/foundation.dart';

import '../../data/repositories/day_repository.dart';
import '../../data/repositories/line_repository.dart';
import '../../data/repositories/steady_repository.dart';
import '../../domain/models/day_record.dart';
import '../../domain/models/note.dart';

class DetailSection {
  const DetailSection(this.title, this.lines);

  final String title;
  final List<String> lines;
}

class DayDetailViewModel extends ChangeNotifier {
  DayDetailViewModel({
    required this._days,
    required this._lines,
    required this._steady,
    required this.date,
  });

  final DayRepository _days;
  final LineRepository _lines;
  final SteadyRepository _steady;
  final DateTime date;

  List<String> _checkIn(CheckIn checkIn) => [
    feelingLabel(checkIn.feeling, checkIn.strength) ?? strings.noFeeling,
    if (checkIn.why != null) strings.why(checkIn.why!),
  ];

  List<DetailSection> get sections {
    final day = _days.dayFor(date);
    final morning = day?.morning;
    final evening = day?.evening;
    final line = _lines.byId(morning?.lineId);
    final outcome = evening?.outcome;
    final goodThing = evening?.goodThing;
    final toast = _days.noteFor(date, NoteAuthor.toast);
    final cocoa = _days.noteFor(date, NoteAuthor.cocoa);
    // Which kinds were used, never how many times.
    final steady = {for (final s in _steady.on(date)) s.kind.label};
    return [
      if (morning != null)
        DetailSection(strings.morning, _checkIn(morning.checkIn)),
      if (evening != null)
        DetailSection(strings.evening, _checkIn(evening.checkIn)),
      if (morning?.goal != null)
        DetailSection(strings.detailGoal, [
          morning!.goal!,
          if (outcome != null) outcome.label,
        ]),
      if (goodThing != null)
        DetailSection(strings.detailGoodThing, [goodThing]),
      if (line != null)
        DetailSection(strings.detailLine, [line.text, line.attribution]),
      if (toast != null || cocoa != null)
        DetailSection(strings.detailNotes, [
          if (toast != null)
            strings.noteLabelled(strings.toastToCocoa, toast.text),
          if (cocoa != null)
            strings.noteLabelled(strings.cocoaToToast, cocoa.text),
        ]),
      if (steady.isNotEmpty) DetailSection(strings.steady, steady.toList()),
    ];
  }
}
