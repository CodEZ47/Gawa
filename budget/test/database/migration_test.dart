// Migration tests for the Drift database (docs/supabase-design.md, §10.4 P2-b).
//
// Each step is checked against its schema snapshot in drift_schemas/ (generated
// into test/generated_migrations/ with
// `dart run drift_dev schema generate drift_schemas/ test/generated_migrations/`).
// When the schema changes: bump schemaVersionGlobal, dump the new snapshot
// (`dart run drift_dev schema dump lib/database/tables.dart drift_schemas/`),
// run `schema steps` and `schema generate`, and add the new step below.
import 'dart:ffi';
import 'dart:io';

import 'package:budget/database/tables.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart';

import '../generated_migrations/schema.dart';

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
    for (final (from, to) in [(46, 47), (47, 48), (48, 49), (49, 50)]) {
      test('v$from -> v$to', () async {
        final connection = await verifier.startAt(from);
        final db = FinanceDatabase(connection);
        addTearDown(db.close);
        await verifier.migrateAndValidate(db, to);
      });
    }
  });

  test('v46 -> current in one upgrade', () async {
    final connection = await verifier.startAt(46);
    final db = FinanceDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, schemaVersionGlobal);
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
    await verifier.migrateAndValidate(db, schemaVersionGlobal);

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
    await verifier.migrateAndValidate(db, 50);

    final rows = await db
        .customSelect('SELECT id, owner_device_id_hash, disabled_at FROM groups '
            'ORDER BY id')
        .get();
    expect(rows.map((r) => r.read<String?>('owner_device_id_hash')).toList(),
        ['hash-first', null]);
    expect(rows.map((r) => r.read<DateTime?>('disabled_at')).toList(),
        [null, null]);
  });
}
