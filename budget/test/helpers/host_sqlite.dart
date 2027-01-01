import 'dart:ffi';
import 'dart:io';

import 'package:sqlite3/open.dart';

/// Host tests need a SQLite library. Linux and macOS CI runners have one; on
/// Windows, use sqlite3.dll if it's on PATH, otherwise Windows' own winsqlite3.dll.
void useHostSqlite() {
  if (!Platform.isWindows) return;
  open.overrideFor(OperatingSystem.windows, () {
    try {
      return DynamicLibrary.open('sqlite3.dll');
    } catch (_) {
      return DynamicLibrary.open('winsqlite3.dll');
    }
  });
}
