// Copyright the BizCath contributors.
import '../../app/day_clock.dart';
import 'day_mapping.dart';
import 'progress_repository.dart';

/// The answers of an unfinished morning or evening. A draft lasts until the
/// moment is completed or its time has passed.
class DraftRepository {
  DraftRepository(this._progress);

  final ProgressRepository _progress;

  /// The draft of [kind] for the day [date], if there is one.
  Map<String, Object?>? read(String kind, DateTime date) {
    final draft = _progress.read(kind);
    return draft?['date'] == dateKey(date) ? draft : null;
  }

  Future<void> save(String kind, DateTime date, Map<String, Object?> answers) =>
      _progress.save(kind, {...answers, 'date': dateKey(date)});

  Future<void> clear(String kind) => _progress.clear(kind);

  /// Drops drafts whose time has passed: the morning's at the evening time,
  /// either one when its day ends.
  Future<void> purge({
    required DateTime now,
    required int eveningMinutes,
  }) async {
    final today = dateKey(dayDateOf(now));
    final morning = _progress.read(ProgressRepository.morning);
    if (morning != null &&
        (morning['date'] != today ||
            !now.isBefore(momentOn(dayDateOf(now), eveningMinutes)))) {
      await clear(ProgressRepository.morning);
    }
    final evening = _progress.read(ProgressRepository.evening);
    if (evening != null && evening['date'] != today) {
      await clear(ProgressRepository.evening);
    }
  }
}
