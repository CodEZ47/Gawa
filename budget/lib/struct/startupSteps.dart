import 'dart:async';

import 'package:budget/struct/app_file_logger.dart';
import 'package:flutter/foundation.dart';

/// Runs a startup step the app can work without (notifications, SMS, timezone
/// lookup, ...). If it throws, the error is logged and startup carries on: a
/// failing optional feature must never block the app. Returns whether it succeeded.
///
/// Required steps (database, settings) are NOT wrapped: if they fail, main()
/// shows the startup error screen.
Future<bool> runOptionalStartupStep(
  String name,
  FutureOr<void> Function() step,
) async {
  try {
    await step();
    return true;
  } catch (error, stackTrace) {
    logStartupStepFailure(name, error, stackTrace);
    return false;
  }
}

void logStartupStepFailure(String name, Object error, StackTrace stackTrace) {
  final String message =
      'Optional startup step "$name" failed; continuing without it: '
      '$error\n$stackTrace';
  debugPrint(message);
  try {
    if (AppFileLogger.instance.enabled) {
      AppFileLogger.instance.writeLine(message);
    }
  } catch (_) {}
}
