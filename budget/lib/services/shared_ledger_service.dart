// Personal ↔ shared link: share + clearing (docs/supabase-design.md §9).
//
// Writes MY personal transactions from the group cache; nothing flows the other
// way. For each shared expense with my share S and my payment P:
//   share    −S       local category mapped from the expense's category key
//   clearing  S − P   Settlement (only when ≠ 0)
// Wallet effect −P (the real cash), spending effect −S (my fair share).
// Payments: −X / +X in Settlement. Forgiveness: a Settlement line plus an
// offset line, so the wallet doesn't move (§9.4).
//
// The user's own fields on a linked transaction (wallet, category, note) are
// kept when the server copy changes; amount, title and date follow it.

import 'package:budget/database/cloud_tables.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/services/money.dart';
import 'package:budget/struct/settlement_category.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// "Group expenses": the local category for the shared key `other` (§4.2).
const String kGroupExpensesCategoryPk = 'gawa-group-expenses';

abstract final class LedgerRole {
  static const String share = 'share';
  static const String clearing = 'clearing';
  static const String settlement = 'settlement';
  static const String forgivenessOffset = 'forgiveness_offset';

  /// The personal-only items of a bill I paid (§9.8); not reconciled.
  static const String personalPart = 'personal_part';
}

/// Titles for the linked transactions (English defaults; the app passes
/// translated ones).
class LedgerText {
  const LedgerText();
  String paid(String who, String group) => 'Paid $who ($group)';
  String received(String who, String group) => '$who paid you ($group)';
  String forgave(String who, String group) => 'Forgave $who ($group)';
  String wasForgiven(String who, String group) => '$who forgave debt ($group)';
  String get groupExpensesCategory => 'Group expenses';
  String get settlementCategory => 'Settlement';
}

class _Desired {
  _Desired(this.sourceType, this.sourceId, this.role, this.amountMinor,
      this.currency, this.title, this.date, this.version,
      {this.categoryPk, this.categoryKey});
  final String sourceType;
  final String sourceId;
  final String role;
  final int amountMinor;
  final String currency;
  final String title;
  final DateTime date;
  final int version;
  final String? categoryPk;
  final String? categoryKey;
  String get key => '$sourceType|$sourceId|$role';
}

class SharedLedgerService {
  SharedLedgerService(this.db,
      {this.text = const LedgerText(),
      String? Function(String currency)? walletFor})
      : _walletFor = walletFor;

  final FinanceDatabase db;
  final LedgerText text;
  final String? Function(String currency)? _walletFor;
  static const Uuid _uuid = Uuid();

  /// Brings my linked transactions in line with the cache (§9.3, §9.5).
  Future<void> reconcile() async {
    final Map<String, CloudGroup> groups = {
      for (final g in await db.select(db.cloudGroups).get()) g.id: g
    };
    final Map<String, String> names = {
      for (final m in await db.select(db.cloudGroupMembers).get())
        m.id: m.displayName
    };
    final List<_Desired> desired = [];

    final expenses = await db.select(db.cloudExpenses).get();
    final payers = await db.select(db.cloudExpensePayers).get();
    final shares = await db.select(db.cloudExpenseShares).get();
    for (final CloudExpense e in expenses) {
      final CloudGroup? g = groups[e.groupId];
      final String? me = g?.myMemberId;
      if (g == null || me == null || e.deletedAt != null) continue;
      final int s = shares
          .where((x) => x.expenseId == e.id && x.memberId == me)
          .fold(0, (a, x) => a + x.owedMinor);
      final int p = payers
          .where((x) => x.expenseId == e.id && x.memberId == me)
          .fold(0, (a, x) => a + x.paidMinor);
      if (s > 0) {
        desired.add(_Desired('expense', e.id, LedgerRole.share, -s, e.currency,
            e.title, e.spentAt, e.version,
            categoryKey: e.categoryKey));
      }
      if (s - p != 0 && (s > 0 || p > 0)) {
        desired.add(_Desired('expense', e.id, LedgerRole.clearing, s - p,
            e.currency, e.title, e.spentAt, e.version,
            categoryPk: SettlementCategory.categoryPk));
      }
    }

    for (final CloudSettlement s
        in await db.select(db.cloudSettlements).get()) {
      final CloudGroup? g = groups[s.groupId];
      final String? me = g?.myMemberId;
      if (g == null || me == null || s.deletedAt != null) continue;
      if (s.fromMemberId != me && s.toMemberId != me) continue;
      final bool iPay = s.fromMemberId == me;
      final String other = names[iPay ? s.toMemberId : s.fromMemberId] ?? '?';
      final int x = s.amountMinor;
      if (s.kind == 'payment') {
        desired.add(_Desired(
            'settlement',
            s.id,
            LedgerRole.settlement,
            iPay ? -x : x,
            s.currency,
            iPay ? text.paid(other, g.name) : text.received(other, g.name),
            s.settledAt,
            s.version,
            categoryPk: SettlementCategory.categoryPk));
      } else {
        // Forgiveness moves no cash (§9.4).
        final String title = iPay
            ? text.wasForgiven(other, g.name)
            : text.forgave(other, g.name);
        desired.add(_Desired('settlement', s.id, LedgerRole.settlement,
            iPay ? -x : x, s.currency, title, s.settledAt, s.version,
            categoryPk: SettlementCategory.categoryPk));
        desired.add(_Desired('settlement', s.id, LedgerRole.forgivenessOffset,
            iPay ? x : -x, s.currency, title, s.settledAt, s.version,
            categoryKey: 'other'));
      }
    }

    await db.transaction(() async {
      final List<SharedLedgerLink> links =
          await db.select(db.sharedLedgerLinks).get();
      final Map<String, SharedLedgerLink> byKey = {
        for (final l in links) '${l.sourceType}|${l.sourceId}|${l.role}': l
      };
      final Set<String> wanted = {};
      for (final _Desired d in desired) {
        wanted.add(d.key);
        final SharedLedgerLink? link = byKey[d.key];
        if (link != null && link.hiddenByUser) continue;
        if (link == null) {
          await _create(d);
          continue;
        }
        final Transaction? tx = await (db.select(db.transactions)
              ..where((t) => t.transactionPk.equals(link.transactionPk)))
            .getSingleOrNull();
        if (tx == null) {
          // The user deleted it in Cashew: don't bring it back (§9.7 "hide").
          await (db.update(db.sharedLedgerLinks)
                ..where((t) => t.transactionPk.equals(link.transactionPk)))
              .write(
                  const SharedLedgerLinksCompanion(hiddenByUser: Value(true)));
          continue;
        }
        final double amount = fromMinor(d.amountMinor, d.currency);
        if (tx.amount != amount ||
            tx.name != d.title ||
            tx.dateCreated != d.date) {
          await (db.update(db.transactions)
                ..where((t) => t.transactionPk.equals(tx.transactionPk)))
              .write(TransactionsCompanion(
            amount: Value(amount),
            income: Value(amount > 0),
            name: Value(d.title),
            dateCreated: Value(d.date),
            dateTimeModified: Value(DateTime.now()),
          ));
        }
        if (link.appliedVersion != d.version) {
          await (db.update(db.sharedLedgerLinks)
                ..where((t) => t.transactionPk.equals(link.transactionPk)))
              .write(
                  SharedLedgerLinksCompanion(appliedVersion: Value(d.version)));
        }
      }
      // Sources that are gone, deleted, or no longer include me (§9.3 step 4).
      for (final SharedLedgerLink link in links) {
        final String key = '${link.sourceType}|${link.sourceId}|${link.role}';
        if (wanted.contains(key)) continue;
        if (link.role == LedgerRole.personalPart) {
          final bool expenseGone = !expenses
              .any((e) => e.id == link.sourceId && e.deletedAt == null);
          // The personal part stays a personal expense (§9.8 default: keep).
          if (expenseGone) await _unlink(link.transactionPk);
          continue;
        }
        if (!link.hiddenByUser) {
          await (db.delete(db.transactions)
                ..where((t) => t.transactionPk.equals(link.transactionPk)))
              .go();
        }
        await _unlink(link.transactionPk);
      }
    });
  }

  Future<void> _unlink(String transactionPk) => (db.delete(db.sharedLedgerLinks)
        ..where((t) => t.transactionPk.equals(transactionPk)))
      .go();

  Future<void> _create(_Desired d) async {
    final String category = d.categoryPk == SettlementCategory.categoryPk
        ? await _ensureSettlementCategory()
        : await localCategoryFor(d.categoryKey ?? 'other');
    final String pk = _uuid.v4();
    final double amount = fromMinor(d.amountMinor, d.currency);
    await db.into(db.transactions).insert(TransactionsCompanion.insert(
          transactionPk: Value(pk),
          name: d.title,
          amount: amount,
          note: '',
          categoryFk: category,
          walletFk: Value(await walletFor(d.currency)),
          dateCreated: Value(d.date),
          income: Value(amount > 0),
          paid: const Value(true),
        ));
    await db
        .into(db.sharedLedgerLinks)
        .insert(SharedLedgerLinksCompanion.insert(
          transactionPk: pk,
          sourceType: d.sourceType,
          sourceId: d.sourceId,
          role: d.role,
          appliedVersion: d.version,
        ));
  }

  /// "Split with group" from an existing transaction (an SMS draft, §9.6):
  /// it becomes my share, or — with personal-only items — the personal part.
  /// Its note (the SMS) stays on it, on this phone.
  Future<void> linkExisting({
    required String transactionPk,
    required String expenseId,
    required bool asPersonalPart,
    int? personalTotalMinor,
    String? currency,
  }) async {
    await db
        .into(db.sharedLedgerLinks)
        .insertOnConflictUpdate(SharedLedgerLinksCompanion.insert(
          transactionPk: transactionPk,
          sourceType: 'expense',
          sourceId: expenseId,
          role: asPersonalPart ? LedgerRole.personalPart : LedgerRole.share,
          appliedVersion: -1,
        ));
    if (asPersonalPart && personalTotalMinor != null && currency != null) {
      await setPersonalPart(expenseId, personalTotalMinor, currency);
    }
  }

  /// Creates or updates the personal-part transaction of a bill with
  /// personal-only items; removes it when there are none left (keeping the
  /// transaction as an ordinary personal one).
  Future<void> setPersonalPart(
      String expenseId, int totalMinor, String currency,
      {String? title, DateTime? date, String? categoryFk}) async {
    final SharedLedgerLink? link = await (db.select(db.sharedLedgerLinks)
          ..where((t) =>
              t.sourceId.equals(expenseId) &
              t.role.equals(LedgerRole.personalPart)))
        .getSingleOrNull();
    if (totalMinor <= 0) {
      if (link != null) await _unlink(link.transactionPk);
      return;
    }
    final double amount = -fromMinor(totalMinor, currency);
    if (link != null) {
      await (db.update(db.transactions)
            ..where((t) => t.transactionPk.equals(link.transactionPk)))
          .write(TransactionsCompanion(
              amount: Value(amount), income: const Value(false)));
      return;
    }
    final String pk = _uuid.v4();
    await db.into(db.transactions).insert(TransactionsCompanion.insert(
          transactionPk: Value(pk),
          name: title ?? '',
          amount: amount,
          note: '',
          categoryFk: categoryFk ?? await localCategoryFor('other'),
          walletFk: Value(await walletFor(currency)),
          dateCreated: Value(date ?? DateTime.now()),
          income: const Value(false),
          paid: const Value(true),
        ));
    await db
        .into(db.sharedLedgerLinks)
        .insert(SharedLedgerLinksCompanion.insert(
          transactionPk: pk,
          sourceType: 'expense',
          sourceId: expenseId,
          role: LedgerRole.personalPart,
          appliedVersion: -1,
        ));
  }

  /// "Hide from my ledger" (§9.7): the transaction goes and isn't recreated.
  Future<void> hide(String transactionPk) async {
    await (db.update(db.sharedLedgerLinks)
          ..where((t) => t.transactionPk.equals(transactionPk)))
        .write(const SharedLedgerLinksCompanion(hiddenByUser: Value(true)));
    await (db.delete(db.transactions)
          ..where((t) => t.transactionPk.equals(transactionPk)))
        .go();
  }

  Future<SharedLedgerLink?> linkOf(String transactionPk) =>
      (db.select(db.sharedLedgerLinks)
            ..where((t) => t.transactionPk.equals(transactionPk)))
          .getSingleOrNull();

  /// §4.2: the device's mapping, else Cashew's default, else "Group expenses".
  Future<String> localCategoryFor(String categoryKey) async {
    final SharedCategoryMapping? mapped = await (db.select(db.sharedCategoryMap)
          ..where((t) => t.categoryKey.equals(categoryKey)))
        .getSingleOrNull();
    for (final String? pk in [
      mapped?.localCategoryPk,
      kDefaultSharedCategoryPks[categoryKey]
    ]) {
      if (pk != null && await _categoryExists(pk)) return pk;
    }
    return _ensureCategory(
        kGroupExpensesCategoryPk, text.groupExpensesCategory, 13);
  }

  /// The wallet for a group's currency: one in that currency if it exists,
  /// else the app's choice (the selected wallet).
  Future<String> walletFor(String currency) async {
    final wallets = await db.select(db.wallets).get();
    for (final w in wallets) {
      if ((w.currency ?? '').toLowerCase() == currency.toLowerCase())
        return w.walletPk;
    }
    final String? chosen = _walletFor?.call(currency);
    if (chosen != null) return chosen;
    return wallets.isEmpty ? '0' : wallets.first.walletPk;
  }

  Future<bool> _categoryExists(String pk) async =>
      await (db.select(db.categories)..where((t) => t.categoryPk.equals(pk)))
          .getSingleOrNull() !=
      null;

  Future<String> _ensureSettlementCategory() => _ensureCategory(
      SettlementCategory.categoryPk, text.settlementCategory, 12);

  Future<String> _ensureCategory(String pk, String name, int order) async {
    if (!await _categoryExists(pk)) {
      await db.into(db.categories).insert(CategoriesCompanion.insert(
            categoryPk: Value(pk),
            name: name,
            order: order,
            income: const Value(false),
            colour: const Value('0xff1565c0'),
            iconName: const Value('exchange-arrows.png'),
          ));
    }
    return pk;
  }
}
