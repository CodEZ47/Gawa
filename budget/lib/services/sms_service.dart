import 'dart:async';

import 'package:budget/database/tables.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/initializeNotifications.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

class SmsService {
  SmsService._();
  static final SmsService instance = SmsService._();

  static const MethodChannel _channel = MethodChannel('com.gawa.app/sms');

  bool _started = false;

  /// Call after [initializeSettings] and [initializeNotifications] (Android).
  Future<void> initializeAfterSettingsReady() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (_started) return;
    _started = true;

    await Permission.notification.request();
    await Permission.sms.request();
    await Permission.phone.request();

    _channel.setMethodCallHandler(_onSmsFromPlatform);
  }

  /// Handles native [SmsReceiver] → Flutter via [MethodChannel] (`onSms`).
  static Future<dynamic> _onSmsFromPlatform(MethodCall call) async {
    if (call.method != 'onSms') return null;
    final Object? args = call.arguments;
    if (args is! Map) return null;
    final address = args['address'] as String?;
    final body = args['body'] as String?;
    await ingestSms(database, address, body);
    return null;
  }

  static final Set<String> _dedupeKeys = {};

  /// Match SMS against active rules; on first match insert draft transaction + notification.
  static Future<void> ingestSms(
    FinanceDatabase db,
    String? address,
    String? body,
  ) async {
    final String addr = (address ?? '').trim();
    final String rawBody = body ?? '';
    if (addr.isEmpty || rawBody.isEmpty) return;

    final String dedupeKey = '$addr|${rawBody.hashCode}';
    if (_dedupeKeys.contains(dedupeKey)) return;
    _dedupeKeys.add(dedupeKey);
    if (_dedupeKeys.length > 100) {
      _dedupeKeys.clear();
    }

    final rules = await (db.select(db.smsRules)
          ..where((r) => r.isActive.equals(true))
          ..orderBy([(r) => OrderingTerm.desc(r.dateCreated)]))
        .get();

    for (final SmsRule rule in rules) {
      if (!_senderMatches(rule.senderName, addr)) continue;

      RegExp re;
      try {
        re = RegExp(rule.regexPattern.trim());
      } catch (_) {
        continue;
      }
      final RegExpMatch? match = re.firstMatch(rawBody);
      if (match == null) continue;

      final double? amount = _amountFromMatch(match);
      if (amount == null || amount.isNaN || amount.isInfinite) continue;

      if (await _recentDraftWithSameBody(db, rawBody)) return;

      final bool isIncome = rule.transactionType == 'income';
      final String categoryPk =
          await _pickCategoryPk(db, income: isIncome);
      final String walletPk = await _defaultWalletPk(db);
      final String note = _buildDraftNote(rawBody);
      final String title = rule.senderName.trim().isNotEmpty
          ? rule.senderName.trim()
          : addr;

      final String transactionPk = uuid.v4();
      await db.into(db.transactions).insert(
            TransactionsCompanion.insert(
              transactionPk: Value(transactionPk),
              name: title,
              amount: amount.abs(),
              note: note,
              categoryFk: categoryPk,
              walletFk: Value(walletPk),
              income: Value(isIncome),
              paid: const Value(false),
              skipPaid: const Value(false),
            ),
          );

      await showSmsDraftNotification(
        senderName: title,
        amount: amount.abs(),
        transactionPk: transactionPk,
      );
      return;
    }
  }

  static bool _senderMatches(String ruleSender, String smsAddress) {
    final r = ruleSender.toLowerCase().trim();
    if (r.isEmpty) return false;
    final a = smsAddress.toLowerCase();
    final digitsOnly = a.replaceAll(RegExp(r'[^\d]'), '');
    final rDigits = r.replaceAll(RegExp(r'[^\d]'), '');
    return a.contains(r) ||
        r.contains(a) ||
        (rDigits.isNotEmpty &&
            rDigits.length >= 3 &&
            digitsOnly.contains(rDigits));
  }

  static double? _amountFromMatch(RegExpMatch match) {
    const preferred = <String>[
      'amount',
      'value',
      'total',
      'sum',
      'balance',
      'amt',
    ];
    for (final key in preferred) {
      for (final name in match.groupNames) {
        if (name.toLowerCase() == key) {
          final parsed = _parseMoney(match.namedGroup(name));
          if (parsed != null) return parsed;
        }
      }
    }
    for (final name in match.groupNames) {
      final parsed = _parseMoney(match.namedGroup(name));
      if (parsed != null) return parsed;
    }
    return null;
  }

  static double? _parseMoney(String? raw) {
    if (raw == null) return null;
    String s = raw.trim().replaceAll(',', '').replaceAll(' ', '');
    s = s.replaceAll(RegExp(r'[^\d.\-]'), '');
    if (s.isEmpty) return null;
    return double.tryParse(s);
  }

  static String _buildDraftNote(String rawBody) {
    const prefix = '[sms_draft]\n';
    final maxBody = NOTE_LIMIT - prefix.length;
    final normalized = rawBody.replaceAll('\r\n', '\n');
    if (normalized.length <= maxBody) {
      return '$prefix$normalized';
    }
    return '$prefix${normalized.substring(0, maxBody)}…';
  }

  static Future<String> _pickCategoryPk(
    FinanceDatabase db, {
    required bool income,
  }) async {
    final rows = await (db.select(db.categories)
          ..where((c) => c.mainCategoryPk.isNull())
          ..where((c) => c.categoryPk.equals('0').not())
          ..orderBy([(c) => OrderingTerm.asc(c.order)]))
        .get();
    for (final row in rows) {
      if (row.income == income) return row.categoryPk;
    }
    for (final row in rows) {
      if (!row.income) return row.categoryPk;
    }
    return '1';
  }

  static Future<String> _defaultWalletPk(FinanceDatabase db) async {
    final rows = await (db.select(db.wallets)
          ..orderBy([(w) => OrderingTerm.asc(w.order)]))
        .get();
    if (rows.isEmpty) return '0';
    return rows.first.walletPk;
  }

  static Future<bool> _recentDraftWithSameBody(
    FinanceDatabase db,
    String rawBody,
  ) async {
    final since = DateTime.now().subtract(const Duration(minutes: 2));
    final snippet =
        rawBody.length > 120 ? rawBody.substring(0, 120) : rawBody;
    final rows = await (db.select(db.transactions)
          ..where((t) => t.dateCreated.isBiggerThanValue(since)))
        .get();
    for (final t in rows) {
      if (t.note.startsWith('[sms_draft]') && t.note.contains(snippet)) {
        return true;
      }
    }
    return false;
  }
}
