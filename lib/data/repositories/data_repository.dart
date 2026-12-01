// Copyright the BizCath contributors.
import 'dart:convert';

import '../services/database.dart';
import '../services/export_service.dart';
import '../services/share_service.dart';
import 'day_repository.dart';
import 'export_json.dart';
import 'focus_repository.dart';
import 'line_repository.dart';
import 'progress_repository.dart';
import 'reminder_repository.dart';
import 'settings_repository.dart';
import 'steady_repository.dart';
import 'visit_repository.dart';

/// Acts on everything stored at once.
class DataRepository {
  DataRepository({
    required this._db,
    required this._days,
    required this._visits,
    required this._lines,
    required this._settings,
    required this._steady,
    required this._progress,
    required this._focus,
    required this._export,
    required this._reminders,
    required this._share,
  });

  final AppDatabase _db;
  final DayRepository _days;
  final VisitRepository _visits;
  final LineRepository _lines;
  final SettingsRepository _settings;
  final SteadyRepository _steady;
  final ProgressRepository _progress;
  final FocusRepository _focus;
  final ExportService _export;
  final ReminderRepository _reminders;
  final ShareService _share;

  Future<void> loadAll() async {
    await _settings.load();
    await _lines.load();
    await _days.load();
    await _visits.load();
    await _steady.load();
    await _progress.load();
    await _focus.load();
  }

  String exportJson(DateTime at) => const JsonEncoder.withIndent('  ').convert(
    exportDocument(
      at: at,
      days: _days.all,
      visits: _visits.stored,
      lines: _lines.all,
      notes: _days.notes,
      sessions: _steady.all,
      inProgress: _progress.all,
      settings: _settings.current,
    ),
  );

  /// Hands one JSON file to the system share sheet, and removes it when the
  /// sharing is over.
  Future<void> shareExport(DateTime at) async {
    final path = await _export.write('bookends-export.json', exportJson(at));
    try {
      await _share.shareFile(path, 'application/json');
    } finally {
      await _export.deleteWritten();
    }
  }

  /// Copies the share sheet kept, or left when the app was closed mid-share.
  Future<void> clearExports() => _export.clear();

  /// Leaves no data, no alarms, no notifications and nothing readable in the
  /// database file.
  Future<void> deleteEverything() async {
    await _reminders.reset();
    await _db.wipe();
    await _db.compact();
    await _export.clear();
    await loadAll();
  }
}
