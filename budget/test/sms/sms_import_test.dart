// SMS → drafts: the start date, de-duplication across the live receiver,
// the catch-up scan and imports, and the rules over a sample inbox.
import 'package:budget/database/tables.dart';
import 'package:budget/services/sms_import.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/host_sqlite.dart';

const momo = 'M-Money';
const bank = 'BK';

// A mobile-money rule with a transaction id, and a bank rule without one.
const momoRegex = r'You have (?:sent|paid) (?<amount>[\d,]+) RWF to '
    r'(?<payee>.+?) at \d{4}-\d\d-\d\d \d\d:\d\d:\d\d\. TxId: (?<txid>\d+)';
const momoIncomeRegex = r'You have received (?<amount>[\d,]+) RWF from '
    r'(?<from>.+?)\. TxId: (?<txid>\d+)';
const bankRegex =
    r'Your account was debited (?<amount>[\d,.]+) RWF at (?<merchant>[A-Z ]+)\.';

DateTime at(int day, [int hour = 12, int minute = 0]) =>
    DateTime(2027, 1, day, hour, minute);

InboxSms sms(String from, String body, DateTime when,
        {Duration delay = Duration.zero}) =>
    InboxSms(
        address: from, body: body, sentAt: when, receivedAt: when.add(delay));

String momoPaid(int amount, String to, int txid, DateTime when) =>
    'You have paid $amount RWF to $to at '
    '${when.toIso8601String().substring(0, 19).replaceFirst('T', ' ')}. '
    'TxId: $txid';

final inbox = [
  sms(momo, momoPaid(5000, 'SIMBA SUPERMARKET', 1001, at(1, 9)), at(1, 9)),
  sms(momo, 'Dial *182# to win a prize!', at(1, 10)),
  sms(momo, 'You have received 20,000 RWF from ALICE. TxId: 1002', at(2, 8)),
  sms(bank, 'Your account was debited 12,500 RWF at KIGALI HEIGHTS.',
      at(2, 19)),
  sms('0788000111', 'Hi, are we still on for dinner?', at(3, 18)),
  sms(momo, momoPaid(3000, 'MOTO TAXI', 1003, at(4, 7)), at(4, 7)),
  sms(bank, 'Your balance is 100,000 RWF.', at(5, 7)),
];

void main() {
  useHostSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FinanceDatabase db;
  late SmsImporter importer;
  late List<String> notified;

  Future<void> rule(String sender, String regex, {String type = 'expense'}) =>
      db.into(db.smsRules).insert(SmsRulesCompanion.insert(
          senderName: sender,
          regexPattern: regex,
          captureMapJson: '{}',
          transactionType: type));

  Future<List<Transaction>> drafts() => (db.select(db.transactions)
        ..orderBy([(t) => OrderingTerm.asc(t.dateCreated)]))
      .get();

  setUp(() async {
    db = FinanceDatabase(NativeDatabase.memory());
    notified = [];
    importer = SmsImporter(db, onDraft: (c, pk) async => notified.add(pk));
    await db.into(db.wallets).insert(WalletsCompanion.insert(
        walletPk: const Value('w'), name: 'Cash', order: 0));
    await db.into(db.categories).insert(CategoriesCompanion.insert(
        categoryPk: const Value('2'), name: 'Groceries', order: 0));
    await db.into(db.categories).insert(CategoriesCompanion.insert(
        categoryPk: const Value('3'),
        name: 'Salary',
        order: 1,
        income: const Value(true)));
    await rule(momo, momoRegex);
    await rule(momo, momoIncomeRegex, type: 'income');
    await rule(bank, bankRegex);
  });
  tearDown(() => db.close());

  group('the rules over a sample inbox', () {
    test('finds the four payments, previews before creating', () async {
      final found = await importer.findNew(inbox, trackFrom: at(1, 0));
      expect(found, hasLength(4), reason: '"34 messages found" preview');
      expect(await drafts(), isEmpty, reason: 'the preview creates nothing');

      expect(await importer.createDrafts(found), 4);
      final d = await drafts();
      expect(d.map((t) => t.name),
          ['SIMBA SUPERMARKET', 'ALICE', 'KIGALI HEIGHTS', 'MOTO TAXI']);
      expect(d.map((t) => t.amount), [5000, 20000, 12500, 3000]);
      expect(d.map((t) => t.income), [false, true, false, false]);
      expect(d.map((t) => t.paid), everyElement(isFalse));
      expect(d.first.dateCreated, at(1, 9), reason: 'the SMS date');
      expect(d.first.note, startsWith(kSmsDraftPrefix));
      expect(d.first.note, contains('TxId: 1001'),
          reason: 'the raw text stays in the note, on this phone');
      expect(d[1].categoryFk, '3', reason: 'an income category');
      expect(notified, hasLength(4));
    });

    test('only the chosen senders', () async {
      final found =
          await importer.findNew(inbox, trackFrom: at(1, 0), senders: {'bk'});
      expect(found.map((c) => c.payee), ['KIGALI HEIGHTS']);
    });

    test('a phone number never becomes the title', () async {
      await importer.createDrafts(await importer.findNew([
        sms(momo, momoPaid(2000, '0788 123 456', 1010, at(6)), at(6)),
        sms(momo, momoPaid(2500, 'JEAN +250788123456', 1011, at(6, 13)),
            at(6, 13)),
      ], trackFrom: at(1, 0)));
      final names = (await drafts()).map((t) => t.name).toList();
      expect(names, ['M-Money', 'JEAN']);
      for (final n in names) {
        expect(RegExp(r'\d{4}').hasMatch(n), isFalse, reason: n);
      }
    });
  });

  group('"Track messages from"', () {
    test('nothing older than the start date, by any path', () async {
      final found = await importer.findNew(inbox, trackFrom: at(2, 12));
      expect(found.map((c) => c.payee), ['KIGALI HEIGHTS', 'MOTO TAXI']);
      // The live receiver too.
      final old = sms(momo, momoPaid(999, 'OLD SHOP', 900, at(1)), at(1));
      expect(await importer.ingest(old, trackFrom: at(2)), isFalse);
      expect(await drafts(), isEmpty);
    });

    test('the date a message arrived on this phone counts', () async {
      // Sent late on the 1st, delivered on the 2nd.
      final late = sms(
          momo, momoPaid(700, 'KIOSK', 1020, at(1, 23, 59)), at(1, 23, 59),
          delay: const Duration(minutes: 5));
      expect(await importer.findNew([late], trackFrom: at(2, 0)), hasLength(1));
    });
  });

  group('never the same draft twice', () {
    test('by transaction id, even if the text differs', () async {
      final a = sms(
          momo, momoPaid(5000, 'SIMBA SUPERMARKET', 1001, at(1, 9)), at(1, 9));
      final again = sms(
          momo,
          'You have paid 5,000 RWF to SIMBA SUPERMARKET at '
          '2027-01-01 09:00:00. TxId: 1001',
          at(1, 9, 1));
      await importer
          .createDrafts(await importer.findNew([a, again], trackFrom: at(1, 0)));
      expect(await drafts(), hasLength(1));
    });

    test('without an id: by sender + time + amount + payee', () async {
      final a = sms(bank,
          'Your account was debited 12,500 RWF at KIGALI HEIGHTS.', at(2, 19));
      final delivered2x = sms(bank,
          'Your account was debited 12,500 RWF at KIGALI HEIGHTS.', at(2, 19),
          delay: const Duration(seconds: 40));
      final anotherSameDay = sms(bank,
          'Your account was debited 12,500 RWF at KIGALI HEIGHTS.', at(2, 21));
      await importer.createDrafts(await importer
          .findNew([a, delivered2x, anotherSameDay], trackFrom: at(1, 0)));
      expect(await drafts(), hasLength(2),
          reason: 'the same message twice is one; a second purchase is not');
    });

    test('the live receiver, then the catch-up scan', () async {
      final live = inbox[5];
      expect(await importer.ingest(live, trackFrom: at(1, 0)), isTrue);
      // The inbox copy has the same sent time; delivery time differs.
      final fromInbox = InboxSms(
          address: live.address,
          body: live.body,
          sentAt: live.sentAt,
          receivedAt: live.sentAt.add(const Duration(seconds: 3)));
      final found = await importer.findNew([fromInbox], trackFrom: at(1, 0));
      expect(found, isEmpty);
      expect(await importer.ingest(live, trackFrom: at(1, 0)), isFalse);
      expect(await drafts(), hasLength(1));
    });

    test('moving the start date earlier and importing again', () async {
      await importer
          .createDrafts(await importer.findNew(inbox, trackFrom: at(2, 12)));
      expect(await drafts(), hasLength(2));
      final more = await importer.findNew(inbox, trackFrom: at(1, 0));
      expect(more.map((c) => c.payee), ['SIMBA SUPERMARKET', 'ALICE']);
      await importer.createDrafts(more);
      expect(await drafts(), hasLength(4));
      expect(await importer.findNew(inbox, trackFrom: at(1, 0)), isEmpty);
    });

    test('a draft made before keys existed is recognised by its text',
        () async {
      final m = inbox[0];
      await db.into(db.transactions).insert(TransactionsCompanion.insert(
          name: 'M-Money',
          amount: 5000,
          note: SmsImporter.noteFor(m.body),
          categoryFk: '2',
          walletFk: const Value('w')));
      await importer
          .createDrafts(await importer.findNew([m], trackFrom: at(1, 0)));
      expect(await drafts(), hasLength(1));
      expect(await db.select(db.smsProcessed).get(), hasLength(1),
          reason: 'now keyed');
    });

    test('a scan and the receiver at the same time make one draft', () async {
      final m = inbox[0];
      final c1 = await importer.findNew([m], trackFrom: at(1, 0));
      final c2 = await importer.findNew([m], trackFrom: at(1, 0));
      await Future.wait([importer.createDrafts(c1), importer.createDrafts(c2)]);
      expect(await drafts(), hasLength(1));
    });
  });
}
