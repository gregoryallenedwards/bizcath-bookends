// Copyright the BizCath contributors.
import 'package:flutter/foundation.dart';

import '../../data/repositories/day_repository.dart';
import '../../data/repositories/line_repository.dart';
import '../../data/repositories/steady_repository.dart';
import '../../domain/models/day_record.dart';
import '../../domain/models/feeling.dart';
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
    feelingLabel(checkIn.feeling, checkIn.strength) ?? 'no feeling recorded',
    if (checkIn.why != null) 'Why: ${checkIn.why}',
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
      if (morning != null) DetailSection('Morning', _checkIn(morning.checkIn)),
      if (evening != null) DetailSection('Evening', _checkIn(evening.checkIn)),
      if (morning?.goal != null)
        DetailSection('Goal', [
          morning!.goal!,
          if (outcome != null) outcome.label,
        ]),
      if (goodThing != null) DetailSection('One good thing', [goodThing]),
      if (line != null)
        DetailSection('The line', [line.text, line.attribution]),
      if (toast != null || cocoa != null)
        DetailSection('Notes', [
          if (toast != null) 'Toast to Cocoa: ${toast.text}',
          if (cocoa != null) 'Cocoa to Toast: ${cocoa.text}',
        ]),
      if (steady.isNotEmpty) DetailSection('Steady', steady.toList()),
    ];
  }
}
