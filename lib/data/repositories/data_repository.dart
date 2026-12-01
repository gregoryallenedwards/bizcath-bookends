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
import 'settings_repository.dart';
import 'steady_repository.dart';

/// Acts on everything stored at once.
class DataRepository {
  DataRepository({
    required this._db,
    required this._days,
    required this._lines,
    required this._settings,
    required this._steady,
    required this._progress,
    required this._focus,
    required this._export,
    required this._share,
  });

  final AppDatabase _db;
  final DayRepository _days;
  final LineRepository _lines;
  final SettingsRepository _settings;
  final SteadyRepository _steady;
  final ProgressRepository _progress;
  final FocusRepository _focus;
  final ExportService _export;
  final ShareService _share;

  Future<void> loadAll() async {
    await _settings.load();
    await _lines.load();
    await _days.load();
    await _steady.load();
    await _progress.load();
    await _focus.load();
  }

  String exportJson(DateTime at) => const JsonEncoder.withIndent('  ').convert(
    exportDocument(
      at: at,
      days: _days.all,
      lines: _lines.all,
      notes: _days.notes,
      sessions: _steady.all,
      inProgress: _progress.all,
      settings: _settings.current,
    ),
  );

  /// Hands one JSON file to the system share sheet.
  Future<void> shareExport(DateTime at) async {
    final path = await _export.write('bookends-export.json', exportJson(at));
    await _share.shareFile(path, 'application/json');
  }

  Future<void> deleteEverything() async {
    await _db.wipe();
    await _export.clear();
    await loadAll();
  }
}
