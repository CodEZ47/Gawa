// Turning SMS into draft transactions: one path for the live receiver, the
// catch-up scan on app start and "Import past messages".
//
// - Nothing older than the "Track messages from" date is ever imported.
// - Each message gets a key: 'tx:<sender>|<transaction id>' when the rule
//   captures one, else 'msg:<sender>|<sent time>|<amount>|<payee>'. A key is
//   recorded (SmsProcessed) in the same database transaction as its draft,
//   so no path ever makes the same draft twice, including a re-import after
//   the start date is moved earlier. Drafts made before keys existed are
//   recognised by their note (the SMS text).
// - The raw SMS text stays on this phone, in the draft's note only; a phone
//   number never goes into a title.

import 'package:budget/database/tables.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// One message, from the live receiver, the native queue or the inbox.
class InboxSms {
  const InboxSms({
    required this.address,
    required this.body,
    required this.sentAt,
    this.receivedAt,
  });

  final String address;
  final String body;

  /// The service centre's time stamp: the same for the live receiver and
  /// the inbox (date_sent), so it is what the key uses.
  final DateTime sentAt;

  /// When this phone got it (the inbox's date).
  final DateTime? receivedAt;

  /// The date the draft gets, and the one the start date is checked against.
  DateTime get date => receivedAt ?? sentAt;
}

/// A message one of the rules matched.
class SmsCandidate {
  const SmsCandidate({
    required this.sms,
    required this.rule,
    required this.amount,
    required this.key,
    this.txId,
    this.payee,
  });
  final InboxSms sms;
  final SmsRule rule;
  final double amount;
  final String key;
  final String? txId;
  final String? payee;
  bool get isIncome => rule.transactionType == 'income';
}

const String kSmsDraftPrefix = '[sms_draft]\n';

class SmsImporter {
  SmsImporter(this.db, {this.onDraft});

  final FinanceDatabase db;

  /// Called for each new draft (the live receiver and the catch-up scan show
  /// a notification; an import the user started doesn't).
  final Future<void> Function(SmsCandidate c, String transactionPk)? onDraft;

  Future<List<SmsRule>> activeRules() => (db.select(db.smsRules)
        ..where((r) => r.isActive.equals(true))
        ..orderBy([(r) => OrderingTerm.desc(r.dateCreated)]))
      .get();

  // ------------------------------------------------------------ parsing

  /// The first active rule that matches, with what it captured.
  static SmsCandidate? parse(List<SmsRule> rules, InboxSms sms) {
    final String addr = sms.address.trim();
    if (addr.isEmpty || sms.body.isEmpty) return null;
    for (final SmsRule rule in rules) {
      if (!senderMatches(rule.senderName, addr)) continue;
      final RegExp re;
      try {
        re = RegExp(rule.regexPattern.trim());
      } catch (_) {
        continue;
      }
      final RegExpMatch? m = re.firstMatch(sms.body);
      if (m == null) continue;
      final double? amount = _amountFromMatch(m);
      if (amount == null || amount.isNaN || amount.isInfinite) continue;
      final String? txId = _group(m, _txIdGroups);
      final String? payee = _group(m, _payeeGroups);
      return SmsCandidate(
        sms: sms,
        rule: rule,
        amount: amount.abs(),
        txId: txId,
        payee: payee,
        key: keyFor(rule.senderName, sms, amount.abs(), txId, payee),
      );
    }
    return null;
  }

  static String keyFor(
      String sender, InboxSms sms, double amount, String? txId, String? payee) {
    final String who = sender.toLowerCase().trim();
    final String? tx = txId?.replaceAll(RegExp(r'\s'), '').toUpperCase();
    if (tx != null && tx.isNotEmpty) return 'tx:$who|$tx';
    final int seconds = sms.sentAt.toUtc().millisecondsSinceEpoch ~/ 1000;
    final int cents = (amount * 100).round();
    final String to =
        (payee ?? '').toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    return 'msg:$who|$seconds|$cents|$to';
  }

  static bool senderMatches(String ruleSender, String smsAddress) {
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

  static const List<String> _amountGroups = [
    'amount',
    'value',
    'total',
    'sum',
    'amt',
  ];
  static const List<String> _txIdGroups = [
    'txid',
    'tx_id',
    'txnid',
    'txn',
    'transactionid',
    'transaction_id',
    'trxid',
    'ref',
    'reference',
    'id',
  ];
  static const List<String> _payeeGroups = [
    'payee',
    'to',
    'merchant',
    'recipient',
    'name',
    'from',
  ];

  static String? _group(RegExpMatch m, List<String> names) {
    for (final String key in names) {
      for (final String name in m.groupNames) {
        if (name.toLowerCase() != key) continue;
        final String? v = m.namedGroup(name)?.trim();
        if (v != null && v.isNotEmpty) return v;
      }
    }
    return null;
  }

  static double? _amountFromMatch(RegExpMatch match) {
    for (final String key in _amountGroups) {
      for (final String name in match.groupNames) {
        if (name.toLowerCase() == key) {
          final double? parsed = _parseMoney(match.namedGroup(name));
          if (parsed != null) return parsed;
        }
      }
    }
    final Set<String> other = {..._txIdGroups, ..._payeeGroups, 'balance'};
    for (final String name in match.groupNames) {
      if (other.contains(name.toLowerCase())) continue;
      final double? parsed = _parseMoney(match.namedGroup(name));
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

  /// A title with no phone number in it (§2.3): the payee, else the rule's
  /// sender name, with digit runs that look like a phone number removed.
  static String titleFor(SmsCandidate c) {
    String clean(String? s) => (s ?? '')
        .replaceAll(RegExp(r'\+?\d[\d\s\-]{5,}\d'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    for (final String t in [clean(c.payee), clean(c.rule.senderName)]) {
      if (t.isNotEmpty) return t;
    }
    return c.isIncome ? 'Money received' : 'Payment';
  }

  static String noteFor(String body) {
    final String normalized = body.replaceAll('\r\n', '\n');
    final int maxBody = NOTE_LIMIT - kSmsDraftPrefix.length;
    return normalized.length <= maxBody
        ? '$kSmsDraftPrefix$normalized'
        : '$kSmsDraftPrefix${normalized.substring(0, maxBody)}…';
  }

  // ------------------------------------------------------- finding new

  /// The messages that would become new drafts: matched by a rule, not
  /// before [trackFrom], from one of [senders] (rule sender names; null:
  /// all), and not already processed. Duplicates within [messages] count
  /// once.
  Future<List<SmsCandidate>> findNew(
    Iterable<InboxSms> messages, {
    required DateTime trackFrom,
    Set<String>? senders,
  }) async {
    final List<SmsRule> rules = (await activeRules())
        .where((r) =>
            senders == null ||
            senders.contains(r.senderName.toLowerCase().trim()))
        .toList();
    if (rules.isEmpty) return const [];
    final List<SmsCandidate> found = [];
    final Set<String> seen = {};
    for (final InboxSms sms in messages) {
      if (sms.date.isBefore(trackFrom)) continue;
      final SmsCandidate? c = parse(rules, sms);
      if (c == null || !seen.add(c.key)) continue;
      found.add(c);
    }
    if (found.isEmpty) return found;
    final Set<String> done = {
      for (final row in await (db.select(db.smsProcessed)
            ..where((t) => t.key.isIn(found.map((c) => c.key))))
          .get())
        row.key
    };
    found.removeWhere((c) => done.contains(c.key));
    found.sort((a, b) => a.sms.date.compareTo(b.sms.date));
    return found;
  }

  /// Creates a draft for each candidate not processed meanwhile; returns
  /// how many were made.
  Future<int> createDrafts(List<SmsCandidate> candidates) async {
    int made = 0;
    for (final SmsCandidate c in candidates) {
      final String? pk = await _createOne(c);
      if (pk == null) continue;
      made++;
      await onDraft?.call(c, pk);
    }
    return made;
  }

  /// The live receiver: one message, right now.
  Future<bool> ingest(InboxSms sms, {required DateTime trackFrom}) async {
    final List<SmsCandidate> c = await findNew([sms], trackFrom: trackFrom);
    return await createDrafts(c) > 0;
  }

  Future<String?> _createOne(SmsCandidate c) => db.transaction(() async {
        // Checked again inside the transaction: the live receiver and a scan
        // may race for the same message.
        final bool done = await (db.select(db.smsProcessed)
                  ..where((t) => t.key.equals(c.key)))
                .getSingleOrNull() !=
            null;
        if (done) return null;
        final String note = noteFor(c.sms.body);
        // A draft made before keys existed (same SMS text, no key yet).
        final Transaction? legacy = await _legacyDraft(note);
        if (legacy != null) {
          await _record(c, legacy.transactionPk);
          return null;
        }
        final String pk = const Uuid().v4();
        await db.into(db.transactions).insert(TransactionsCompanion.insert(
              transactionPk: Value(pk),
              name: titleFor(c),
              amount: c.amount,
              note: note,
              categoryFk: await _pickCategoryPk(income: c.isIncome),
              walletFk: Value(await _defaultWalletPk()),
              dateCreated: Value(c.sms.date),
              income: Value(c.isIncome),
              paid: const Value(false),
              skipPaid: const Value(false),
            ));
        await _record(c, pk);
        return pk;
      });

  Future<void> _record(SmsCandidate c, String transactionPk) =>
      db.into(db.smsProcessed).insert(SmsProcessedCompanion.insert(
            key: c.key,
            smsDate: c.sms.date,
            transactionPk: Value(transactionPk),
          ));

  Future<Transaction?> _legacyDraft(String note) async {
    final List<Transaction> same = await (db.select(db.transactions)
          ..where((t) => t.note.equals(note)))
        .get();
    if (same.isEmpty) return null;
    final Set<String> keyed = {
      for (final row in await (db.select(db.smsProcessed)
            ..where(
                (t) => t.transactionPk.isIn(same.map((x) => x.transactionPk))))
          .get())
        row.transactionPk ?? ''
    };
    for (final Transaction t in same) {
      if (!keyed.contains(t.transactionPk)) return t;
    }
    return null;
  }

  Future<String> _pickCategoryPk({required bool income}) async {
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

  Future<String> _defaultWalletPk() async {
    final rows = await (db.select(db.wallets)
          ..orderBy([(w) => OrderingTerm.asc(w.order)]))
        .get();
    if (rows.isEmpty) return '0';
    return rows.first.walletPk;
  }
}
