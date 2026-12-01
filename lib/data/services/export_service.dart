// Copyright the BizCath contributors.
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Writes the export file to the cache, ready to be shared.
class ExportService {
  ExportService({Future<Directory> Function()? cacheDirectory})
    : _cache = cacheDirectory ?? getTemporaryDirectory;

  final Future<Directory> Function() _cache;

  Future<String> write(String name, String contents) async {
    final folder = Directory('${(await _cache()).path}/export');
    await folder.create(recursive: true);
    final file = File('${folder.path}/$name');
    await file.writeAsString(contents);
    return file.path;
  }

  /// Removes the file written here, once it has been shared.
  Future<void> deleteWritten() => _delete(['export']);

  /// Removes exported copies, including the ones the share sheet made.
  Future<void> clear() => _delete(['export', 'share_plus']);

  Future<void> _delete(List<String> folders) async {
    final cache = await _cache();
    for (final name in folders) {
      final folder = Directory('${cache.path}/$name');
      if (await folder.exists()) await folder.delete(recursive: true);
    }
  }
}
