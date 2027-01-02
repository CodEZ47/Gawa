// Migration tests for the Drift database (docs/supabase-design.md, §10.4 P2-b).
//
// Each step is checked against its schema snapshot in drift_schemas/ (generated
// into test/generated_migrations/ with
// `dart run drift_dev schema generate drift_schemas/ test/generated_migrations/`).
// When the schema changes: bump schemaVersionGlobal, dump the new snapshot
// (`dart run drift_dev schema dump lib/database/tables.dart drift_schemas/`),
// run `schema steps` and `schema generate`, and add the new step below.
import 'package:budget/database/tables.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../generated_migrations/schema.dart';
import '../helpers/host_sqlite.dart';

/// Cashew's own tables have `DEFAULT <now>` columns (withDefault(Constant(
/// DateTime.now()))), captured when each schema object is built. When a
/// migration crosses a second boundary the expected and actual defaults
/// differ by a second: that one difference, and nothing else, is accepted.
Future<void> migrateAndValidate(
    SchemaVerifier verifier, FinanceDatabase db, int version) async {
  try {
    await verifier.migrateAndValidate(db, version);
  } on SchemaMismatch catch (e) {
    final RegExp clock = RegExp(
        r'Not equal: `NULL DEFAULT (\d+)` \(expected\) and `NULL DEFAULT (\d+)` \(actual\)');
    final List<String> diffs = e.explanation
        .split('\n')
        .where((l) =>
            l.contains('Not equal') ||
            l.contains('Missing') ||
            l.contains('Unexpected') ||
            l.contains('missing') ||
            l.contains('unexpected'))
        .toList();
    final bool onlyClock = diffs.isNotEmpty &&
        diffs.every((l) {
          final RegExpMatch? m = clock.firstMatch(l);
          return m != null &&
              (int.parse(m.group(1)!) - int.parse(m.group(2)!)).abs() <= 5;
        });
    if (!onlyClock) rethrow;
  }
}

void main() {
  useHostSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('the newest snapshot is the current schema version', () {
    expect(GeneratedHelper.versions.last, schemaVersionGlobal);
  });

  group('each step matches its snapshot', () {
    for (final (from, to) in [
      (46, 47),
      (47, 48),
      (48, 49),
      (49, 50),
      (50, 51),
      (51, 52),
      (52, 53)
    ]) {
      test('v$from -> v$to', () async {
        final connection = await verifier.startAt(from);
        final db = FinanceDatabase(connection);
        addTearDown(db.close);
        await migrateAndValidate(verifier, db, to);
      });
    }
  });

  test('v46 -> current in one upgrade', () async {
    final connection = await verifier.startAt(46);
    final db = FinanceDatabase(connection);
    addTearDown(db.close);
    await migrateAndValidate(verifier, db, schemaVersionGlobal);
  });

  test('v46 -> current keeps existing rows', () async {
    final schema = await verifier.schemaAt(46);
    schema.rawDatabase.execute(
      "INSERT INTO wallets (wallet_pk, name, colour, date_created, "
      "date_time_modified, \"order\", currency, decimals) "
      "VALUES ('w1', 'Cash', NULL, 0, 0, 0, 'rwf', 0)",
    );
    schema.rawDatabase.execute(
      "INSERT INTO categories (category_pk, name, date_created, "
      "date_time_modified, \"order\", income) "
      "VALUES ('c1', 'Food', 0, 0, 0, 0)",
    );
    schema.rawDatabase.execute(
      "INSERT INTO transactions (transaction_pk, name, amount, note, "
      "category_fk, wallet_fk, date_created, income, paid) "
      "VALUES ('t1', 'Lunch', -5000, '', 'c1', 'w1', 0, 0, 1)",
    );

    final db = FinanceDatabase(schema.newConnection());
    addTearDown(db.close);
    await migrateAndValidate(verifier, db, schemaVersionGlobal);

    final transaction = await db.getTransactionFromPk('t1');
    expect(transaction.name, 'Lunch');
    expect(transaction.amount, -5000);
    expect(transaction.itemsJson, isNull); // added in v49
  });

  test('v49 -> v50 backfills groups.owner_device_id_hash from the first member',
      () async {
    final schema = await verifier.schemaAt(49);
    final raw = schema.rawDatabase;
    raw.execute(
      "INSERT INTO groups (id, name, group_key, color_hex, date_created, "
      "date_time_modified) VALUES ('g1', 'Trip', 'k1', '#000000', 0, 0)",
    );
    raw.execute(
      "INSERT INTO group_members (id, group_id, name, device_id_hash, "
      "is_current_device, date_joined) VALUES "
      "('m2', 'g1', 'Second', 'hash-second', 0, 200), "
      "('m1', 'g1', 'First', 'hash-first', 1, 100)",
    );
    // A group with no members stays NULL.
    raw.execute(
      "INSERT INTO groups (id, name, group_key, color_hex, date_created, "
      "date_time_modified) VALUES ('g2', 'Empty', 'k2', '#000000', 0, 0)",
    );

    final db = FinanceDatabase(schema.newConnection());
    addTearDown(db.close);
    await migrateAndValidate(verifier, db, 50);

    final rows = await db
        .customSelect(
            'SELECT id, owner_device_id_hash, disabled_at FROM groups '
            'ORDER BY id')
        .get();
    expect(rows.map((r) => r.read<String?>('owner_device_id_hash')).toList(),
        ['hash-first', null]);
    expect(rows.map((r) => r.read<DateTime?>('disabled_at')).toList(),
        [null, null]);
  });

  test('v50 -> v51 adds the group cache and seeds the category map', () async {
    final schema = await verifier.schemaAt(50);
    final raw = schema.rawDatabase;
    // Cashew's default Groceries ("2") and Transit ("4") exist; the others don't.
    raw.execute(
      "INSERT INTO categories (category_pk, name, date_created, "
      "date_time_modified, \"order\", income) "
      "VALUES ('2', 'Groceries', 0, 0, 0, 0), ('4', 'Transit', 0, 0, 1, 0)",
    );
    // A legacy group stays as it is (read-only in the UI, §3.5).
    raw.execute(
      "INSERT INTO groups (id, name, group_key, color_hex, date_created, "
      "date_time_modified) VALUES ('g1', 'Trip', 'k1', '#000000', 0, 0)",
    );

    final db = FinanceDatabase(schema.newConnection());
    addTearDown(db.close);
    await migrateAndValidate(verifier, db, 51);

    final mappings = await (db.select(db.sharedCategoryMap)
          ..orderBy([(t) => OrderingTerm(expression: t.categoryKey)]))
        .get();
    expect({for (final m in mappings) m.categoryKey: m.localCategoryPk},
        {'food': '2', 'transport': '4'});
    expect(await db.select(db.cloudGroups).get(), isEmpty);
    expect(await db.select(db.syncOutbox).get(), isEmpty);
    final legacy = await db.customSelect('SELECT id FROM groups').get();
    expect(legacy.map((r) => r.read<String>('id')), ['g1']);
  });

  test('v51 -> v52 keeps personal items and marks them as items', () async {
    final schema = await verifier.schemaAt(51);
    schema.rawDatabase.execute(
      "INSERT INTO local_expense_items (id, expense_id, name, amount_minor, "
      "position) VALUES ('i1', 'e1', 'Salad', 6600, 0)",
    );
    final db = FinanceDatabase(schema.newConnection());
    addTearDown(db.close);
    await migrateAndValidate(verifier, db, 52);
    final items = await db.select(db.localExpenseItems).get();
    expect(items.single.kind, 'item');
    expect(items.single.amountMinor, 6600);
    expect(items.single.baseAmountMinor, isNull);
  });

  test('v52 -> v53 keeps ledger links; no original amount', () async {
    final schema = await verifier.schemaAt(52);
    schema.rawDatabase.execute(
      "INSERT INTO shared_ledger_links (transaction_pk, source_type, source_id, "
      "role, applied_version, hidden_by_user) "
      "VALUES ('t1', 'expense', 'e1', 'share', 3, 0)",
    );
    final db = FinanceDatabase(schema.newConnection());
    addTearDown(db.close);
    await migrateAndValidate(verifier, db, 53);
    final links = await db.select(db.sharedLedgerLinks).get();
    expect(links.single.role, 'share');
    expect(links.single.appliedVersion, 3);
    expect(links.single.originalAmount, isNull);
  });
}
