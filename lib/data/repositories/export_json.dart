// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/day_record.dart';
import '../../domain/models/line.dart';
import '../../domain/models/note.dart';
import '../../domain/models/steady.dart';
import '../../domain/models/visit.dart';
import 'day_mapping.dart';

Map<String, Object?> _checkIn(CheckIn checkIn) => {
  'feeling': checkIn.feeling?.label,
  'strength': checkIn.strength?.label,
  'why': checkIn.why,
};

Map<String, Object?> _day(DayRecord day) {
  final morning = day.morning;
  final evening = day.evening;
  return {
    'date': dateKey(day.date),
    'morning': morning == null
        ? null
        : {
            ..._checkIn(morning.checkIn),
            'goal': morning.goal,
            'goalSource': morning.goalSource.name,
            'lineId': morning.lineId,
            'lineText': morning.lineText,
            'completedAt': morning.completedAt.toIso8601String(),
          },
    'evening': evening == null
        ? null
        : {
            ..._checkIn(evening.checkIn),
            'goalOutcome': evening.outcome?.name,
            'goodThingKind': evening.goodKind?.name,
            'goodThingText': evening.goodText,
            'completedAt': evening.completedAt.toIso8601String(),
          },
  };
}

/// Everything stored, as plain JSON values (section 8).
Map<String, Object?> exportDocument({
  required DateTime at,
  required List<DayRecord> days,
  List<Visit> visits = const [],
  required List<Line> lines,
  required List<Note> notes,
  required List<SteadySession> sessions,
  required AppSettings settings,
  Map<String, Object?> inProgress = const {},
}) => {
  'app': 'BizCath Bookends',
  'exportedAt': at.toIso8601String(),
  'days': [for (final day in days) _day(day)],
  'visits': [
    for (final visit in visits)
      {
        'day': dateKey(visit.day),
        'kind': visit.kind.name,
        'completedAt': visit.completedAt.toIso8601String(),
        'goodThing': visit.goodThing,
      },
  ],
  'lines': [
    for (final line in lines)
      {
        'id': line.id,
        'text': line.text,
        'source': line.source.name,
        'author': line.author,
        'work': line.work,
        'year': line.year,
        'checkedSource': line.checkedSource,
        'favourite': line.favourite,
        'createdAt': line.createdAt.toIso8601String(),
      },
  ],
  'notes': [
    for (final note in notes)
      {'date': dateKey(note.date), 'from': note.from.name, 'text': note.text},
  ],
  'steadySessions': [
    for (final session in sessions)
      {
        'kind': session.kind.name,
        'lengthMinutes': session.lengthMinutes,
        'startedAt': session.startedAt.toIso8601String(),
        'completed': session.completed,
      },
  ],
  'inProgress': inProgress,
  'settings': {
    'morningMinutes': settings.morningMinutes,
    'eveningMinutes': settings.eveningMinutes,
    'morningReminderOn': settings.morningReminderOn,
    'eveningReminderOn': settings.eveningReminderOn,
    'haptics': settings.haptics,
    'reducedMotion': settings.reducedMotion.name,
    'hiddenFeelings': [for (final f in settings.hiddenFeelings) f.label],
    'useMyLines': settings.useMyLines,
    'backgroundSound': settings.backgroundSound,
    'widgetFeelingAndGoal': settings.widgetFeelingAndGoal,
    'firstRunDone': settings.firstRunDone,
    'firstName': settings.firstName,
  },
};
