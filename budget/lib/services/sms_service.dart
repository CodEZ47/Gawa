// SMS on Android: the live receiver, messages kept while the app was closed,
// the catch-up scan on app start, and "Import past messages". The matching,
// the start date and de-duplication are in SmsImporter (sms_import.dart).
//
// Permissions: RECEIVE_SMS only once there are SMS rules; READ_SMS only when
// the user opens Import past messages or turns on the catch-up scan.
//
// Settings (this phone only):
//   smsTrackFrom   ISO date: nothing older is ever imported (default: the day
//                  SMS parsing was first turned on, i.e. the first rule)
//   smsCatchUp     bool: scan the inbox on app start (needs READ_SMS)
//   smsLastScan    ms: when the catch-up scan last ran

import 'dart:async';

import 'package:budget/database/tables.dart';
import 'package:budget/services/sms_import.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/initializeNotifications.dart';
import 'package:budget/struct/settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

enum SmsPermission { receive, read }

class SmsService {
  SmsService._();
  static final SmsService instance = SmsService._();

  static const MethodChannel _channel = MethodChannel('com.gawa.app/sms');

  bool _started = false;

  static bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  SmsImporter importer({bool notify = true}) => SmsImporter(database,
      onDraft: notify
          ? (c, pk) => showSmsDraftNotification(
              senderName: SmsImporter.titleFor(c),
              amount: c.amount,
              transactionPk: pk)
          : null);

  /// Call after [initializeSettings] and [initializeNotifications] (Android).
  Future<void> initializeAfterSettingsReady() async {
    if (!_android || _started) return;
    _started = true;
    _channel.setMethodCallHandler(_onSmsFromPlatform);
    await Permission.notification.request();
    if ((await importer().activeRules()).isEmpty) return;
    await smsParsingTurnedOn();
    await _drainPending();
    if (appStateSettings["smsCatchUp"] == true) {
      unawaited(catchUp());
    }
  }

  /// SMS parsing is on (there are rules): ask for RECEIVE_SMS and set the
  /// start date if it isn't set yet. Called on start and when a rule is saved.
  Future<void> smsParsingTurnedOn() async {
    if (!_android) return;
    if (appStateSettings["smsTrackFrom"] == null) {
      final DateTime now = DateTime.now();
      await setTrackFrom(DateTime(now.year, now.month, now.day));
    }
    await requestPermission(SmsPermission.receive);
  }

  // ----------------------------------------------------------- settings

  DateTime get trackFrom {
    final String? raw = appStateSettings["smsTrackFrom"]?.toString();
    final DateTime? parsed = raw == null ? null : DateTime.tryParse(raw);
    if (parsed != null) return parsed;
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> setTrackFrom(DateTime day) => updateSettings(
      "smsTrackFrom", DateTime(day.year, day.month, day.day).toIso8601String(),
      updateGlobalState: false);

  // --------------------------------------------------------- permissions

  Future<bool> hasPermission(SmsPermission p) async {
    if (!_android) return false;
    try {
      return await _channel
              .invokeMethod<bool>('hasPermission', {'which': p.name}) ==
          true;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> requestPermission(SmsPermission p) async {
    if (!_android) return false;
    try {
      return await _channel
              .invokeMethod<bool>('requestPermission', {'which': p.name}) ==
          true;
    } on PlatformException {
      return false;
    }
  }

  // -------------------------------------------------------------- inbox

  /// Inbox messages from [since] on (needs READ_SMS).
  Future<List<InboxSms>> readInbox(DateTime since) async {
    final List<dynamic>? rows = await _channel.invokeMethod<List<dynamic>>(
        'readInbox', {'since': since.millisecondsSinceEpoch});
    return [for (final dynamic r in rows ?? const []) _fromMap(r as Map)];
  }

  static InboxSms _fromMap(Map m) {
    DateTime? t(Object? ms) => ms is num && ms > 0
        ? DateTime.fromMillisecondsSinceEpoch(ms.toInt())
        : null;
    final DateTime? received = t(m['receivedAt']);
    return InboxSms(
      address: (m['address'] as String? ?? '').trim(),
      body: m['body'] as String? ?? '',
      sentAt: t(m['sentAt']) ?? received ?? DateTime.now(),
      receivedAt: received,
    );
  }

  /// "Import past messages": what would be imported, for the preview.
  Future<List<SmsCandidate>> previewImport(Set<String> senders) async =>
      importer(notify: false).findNew(await readInbox(trackFrom),
          trackFrom: trackFrom, senders: senders);

  Future<int> runImport(List<SmsCandidate> candidates) =>
      importer(notify: false).createDrafts(candidates);

  /// Messages received while the app was closed, since the later of the
  /// start date and the last scan (the keys make the overlap harmless).
  Future<int> catchUp() async {
    if (!await hasPermission(SmsPermission.read)) return 0;
    final int? last = appStateSettings["smsLastScan"] is int
        ? appStateSettings["smsLastScan"] as int
        : null;
    final DateTime lastScan = last == null
        ? trackFrom
        : DateTime.fromMillisecondsSinceEpoch(last)
            .subtract(const Duration(hours: 1));
    final DateTime since = lastScan.isAfter(trackFrom) ? lastScan : trackFrom;
    final DateTime startedAt = DateTime.now();
    try {
      final SmsImporter i = importer();
      final int made = await i.createDrafts(
          await i.findNew(await readInbox(since), trackFrom: trackFrom));
      await updateSettings("smsLastScan", startedAt.millisecondsSinceEpoch,
          updateGlobalState: false);
      return made;
    } on PlatformException catch (e) {
      debugPrint('[GawaSms] catch-up failed: ${e.code}');
      return 0;
    }
  }

  /// Messages the native receiver kept while no engine was running.
  Future<void> _drainPending() async {
    try {
      final List<dynamic>? rows =
          await _channel.invokeMethod<List<dynamic>>('drainPending');
      if (rows == null || rows.isEmpty) return;
      final SmsImporter i = importer();
      await i.createDrafts(await i.findNew(
          [for (final dynamic r in rows) _fromMap(r as Map)],
          trackFrom: trackFrom));
    } on PlatformException catch (e) {
      debugPrint('[GawaSms] queue failed: ${e.code}');
    }
  }

  /// Handles native [SmsReceiver] → Flutter via [MethodChannel] (`onSms`).
  static Future<dynamic> _onSmsFromPlatform(MethodCall call) async {
    if (call.method != 'onSms') return null;
    final Object? args = call.arguments;
    if (args is! Map) return null;
    await instance
        .importer()
        .ingest(_fromMap(args), trackFrom: instance.trackFrom);
    return null;
  }

  /// For tests and old callers: one message, now.
  static Future<void> ingestSms(
      FinanceDatabase db, String? address, String? body) async {
    await SmsImporter(db).ingest(
        InboxSms(
            address: address ?? '',
            body: body ?? '',
            sentAt: DateTime.now(),
            receivedAt: DateTime.now()),
        trackFrom: instance.trackFrom);
  }
}
