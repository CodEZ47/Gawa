import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Writes [print] output and explicit lines to a rotating session file so you
/// can inspect `budget/logs/app-latest.log` (desktop debug) or the app support
/// `logs/` directory on mobile.
class AppFileLogger {
  AppFileLogger._();
  static final AppFileLogger instance = AppFileLogger._();

  IOSink? _sink;
  Directory? _logsDirectory;
  bool _initialized = false;

  Directory? get logsDirectory => _logsDirectory;

  /// Whether we attach a file sink (no web; avoid release disk noise by default).
  bool get enabled => !kIsWeb && (kDebugMode || kProfileMode);

  Future<void> init() async {
    if (!enabled || _initialized) return;
    _initialized = true;
    try {
      final Directory dir = await _resolveLogsDirectory();
      await dir.create(recursive: true);
      _logsDirectory = dir;

      final latest = File(p.join(dir.path, 'app-latest.log'));
      if (await latest.exists()) {
        await latest.delete();
      }
      _sink = latest.openWrite(mode: FileMode.writeOnlyAppend);
      _writelnRaw(
        '--- Gawa session ${DateTime.now().toUtc().toIso8601String()} ---',
      );
      if (kDebugMode) {
        debugPrint('AppFileLogger: writing to ${latest.path}');
      }
    } catch (e, st) {
      debugPrint('AppFileLogger.init failed: $e\n$st');
      _sink = null;
    }
  }

  Future<Directory> _resolveLogsDirectory() async {
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS) &&
        kDebugMode) {
      final cwd = Directory.current;
      if (await cwd.exists()) {
        final candidate = Directory(p.join(cwd.path, 'logs'));
        return candidate;
      }
    }
    final support = await getApplicationSupportDirectory();
    return Directory(p.join(support.path, 'logs'));
  }

  void _writelnRaw(String line) {
    try {
      _sink?.writeln(line);
    } catch (_) {}
  }

  void writeLine(String message) {
    if (_sink == null) return;
    try {
      final ts = DateTime.now().toUtc().toIso8601String();
      _sink!.writeln('[$ts] $message');
    } catch (_) {}
  }

  /// Flush to disk (e.g. before reading logs after a crash path).
  Future<void> flush() async {
    try {
      await _sink?.flush();
    } catch (_) {}
  }

  Future<void> dispose() async {
    try {
      await _sink?.flush();
      await _sink?.close();
    } catch (_) {}
    _sink = null;
  }
}
