// The state behind the Add expense screens (docs/supabase-design.md §9.9).
// Smart defaults: paid by me, everyone in, split equally, so Save is the only
// tap needed after the amount. Everything else (portions, exact amounts,
// percent, several payers, items, tax/tip/discount) is opt-in.
//
// No widgets here: the screens read [issue], [built], [myNet] and call
// [update]. The review screen shows exactly [built], which is exactly what is
// sent (through buildExpense and SharedExpensePayload).

import 'dart:convert';

import 'package:budget/database/tables.dart';
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

class EditorMember {
  const EditorMember(this.id, this.name, {this.isMe = false});
  final String id;
  final String name;
  final bool isMe;
}

/// Why Save is disabled. The primary button shows it as its label instead of
/// an error dialog (§9.9).
enum IssueKind {
  noAmount,
  currencyMismatch, // split from a transaction in another currency
  noTitle,
  nobodyIn,
  leftToAssign, // exact amounts
  overAssigned,
  percentNot100,
  portionsMissing,
  payersLeft, // several payers
  payersOver,
  itemsLeft, // itemized: the items don't reach the bill total yet
  itemsOver,
  noItems,
  allPersonal,
  titleNotAllowed,
  other,
}

class EditorIssue {
  const EditorIssue(this.kind, {this.amountMinor = 0, this.message});
  final IssueKind kind;
  final int amountMinor;

  /// For [IssueKind.other]: plain words from the split rules.
  final String? message;

  @override
  String toString() => 'EditorIssue($kind, $amountMinor, $message)';
}

DateTime _seconds(DateTime t) => t.subtract(
    Duration(milliseconds: t.millisecond, microseconds: t.microsecond));

class ExpenseEditor extends ChangeNotifier {
  ExpenseEditor({
    required this.groupId,
    required this.currency,
    required List<EditorMember> members,
    required this.myId,
    String? id,
    this.editing = false,
    this.linkTransactionPk,
    this.localNote,
    this.sourceCurrency,
    DateTime? spentAt,
    this.amountMinor = 0,
    this.title = '',
    this.categoryKey = 'other',
  })  : id = id ?? const Uuid().v4(),
        members = List.unmodifiable(members),
        // Whole seconds, as stored.
        spentAt = _seconds(spentAt ?? DateTime.now()),
        participants = {for (final m in members) m.id},
        payerId = myId;

  final String id;
  final String groupId;
  final String currency;
  final List<EditorMember> members;
  final String myId;
  final bool editing;

  /// The personal transaction this was split from (an SMS draft, §9.6).
  final String? linkTransactionPk;

  /// That transaction's note: only used by the title guard, never sent.
  final String? localNote;

  /// That transaction's wallet currency; it must be the group's (§9.6).
  final String? sourceCurrency;

  // -------------------------------------------------------------- inputs
  int amountMinor;
  String title;
  String categoryKey;
  DateTime spentAt;

  /// Whole bill: who's in and how.
  Set<String> participants;
  SplitMethod method = SplitMethod.equal;
  final Map<String, double> portions = {};
  final Map<String, int> exact = {};
  final Map<String, double> percent = {};

  /// Who paid: one person (default me) or several.
  String payerId;
  bool severalPayers = false;
  final Map<String, int> paid = {};

  /// Itemized bill: items and adjustments, in order.
  bool itemized = false;
  final List<DraftLine> lines = [];

  /// The shape of the split when the screen opened (edit mode), to tell
  /// whether a personal item is becoming shared.
  Set<String> _personalAtStart = const {};

  void update(void Function() change) {
    change();
    _cache = null;
    notifyListeners();
  }

  // ------------------------------------------------------------ members
  EditorMember? member(String id) {
    for (final m in members) {
      if (m.id == id) return m;
    }
    return null;
  }

  bool get everyone => participants.length == members.length;

  List<DraftLine> get items =>
      lines.where((l) => l.kind == LineKind.item).toList();
  List<DraftLine> get adjustments =>
      lines.where((l) => l.kind != LineKind.item).toList();

  int get itemsTotal => items.fold(0, (a, l) => a + l.amountMinor);

  /// Items plus tax, tip and service, minus discounts.
  int get linesTotal => lines.fold(
      0,
      (a, l) =>
          a + (l.kind == LineKind.discount ? -l.amountMinor : l.amountMinor));

  int get payersTotal => paid.values.fold(0, (a, b) => a + b);

  Map<String, int> get payers => severalPayers
      ? {
          for (final e in paid.entries)
            if (e.value > 0) e.key: e.value
        }
      : {payerId: amountMinor};

  /// An item only I'm in, while I'm the only payer: stays on the phone (D24).
  bool isPersonal(DraftLine l) =>
      l.kind == LineKind.item &&
      !severalPayers &&
      payerId == myId &&
      l.shares.length == 1 &&
      l.shares.single.memberId == myId;

  bool isJustMe(DraftLine l) =>
      l.kind == LineKind.item &&
      l.shares.length == 1 &&
      l.shares.single.memberId == myId;

  /// "Just me" items that will be shared because someone else paid (§9.9,
  /// Sheet 6). Shown before anything is sent.
  List<DraftLine> get justMeItemsShared =>
      itemized && (severalPayers || payerId != myId)
          ? items.where(isJustMe).toList()
          : const [];

  /// Items that were only on my phone when editing started and now will be
  /// sent.
  List<DraftLine> get becomingShared => itemized
      ? items
          .where((l) => _personalAtStart.contains(l.id) && !isPersonal(l))
          .toList()
      : const [];

  /// The review screen is shown only when the bill isn't the simple case.
  bool get needsReview => itemized || severalPayers;

  ExpenseDraft get draft => ExpenseDraft(
        id: id,
        groupId: groupId,
        title: title,
        currency: currency,
        categoryKey: categoryKey,
        spentAt: spentAt,
        payers: payers,
        method: itemized ? SplitMethod.itemized : method,
        totalMinor: amountMinor,
        participants: [
          for (final m in members)
            if (participants.contains(m.id))
              SplitParticipant(
                m.id,
                shareInput: switch (method) {
                  SplitMethod.shares => portions[m.id] ?? 1,
                  SplitMethod.percent => percent[m.id],
                  _ => null,
                },
                exactMinor: method == SplitMethod.exact ? exact[m.id] : null,
              ),
        ],
        lines: itemized ? lines : const [],
        localNote: localNote,
      );

  // ------------------------------------------------------------ results
  (EditorIssue?, BuiltExpense?)? _cache;

  EditorIssue? get issue => (_cache ??= _evaluate()).$1;
  BuiltExpense? get built => (_cache ??= _evaluate()).$2;

  (EditorIssue?, BuiltExpense?) _evaluate() {
    if (sourceCurrency != null &&
        sourceCurrency!.toUpperCase() != currency.toUpperCase()) {
      return (const EditorIssue(IssueKind.currencyMismatch), null);
    }
    if (amountMinor <= 0) return (const EditorIssue(IssueKind.noAmount), null);
    if (title.trim().isEmpty) {
      return (const EditorIssue(IssueKind.noTitle), null);
    }
    final String t = title.trim();
    if (t.contains('[sms_draft]') ||
        t.length > 120 ||
        (localNote != null &&
            (t == localNote!.trim() ||
                t == localNote!.replaceFirst('[sms_draft]', '').trim()))) {
      return (const EditorIssue(IssueKind.titleNotAllowed), null);
    }
    if (itemized) {
      if (items.isEmpty) return (const EditorIssue(IssueKind.noItems), null);
      final int left = amountMinor - linesTotal;
      if (left > 0) {
        return (EditorIssue(IssueKind.itemsLeft, amountMinor: left), null);
      }
      if (left < 0) {
        return (EditorIssue(IssueKind.itemsOver, amountMinor: -left), null);
      }
      if (items.every(isPersonal)) {
        return (const EditorIssue(IssueKind.allPersonal), null);
      }
    } else {
      if (participants.isEmpty) {
        return (const EditorIssue(IssueKind.nobodyIn), null);
      }
      switch (method) {
        case SplitMethod.exact:
          final int sum = participants.fold(0, (a, id) => a + (exact[id] ?? 0));
          if (sum < amountMinor) {
            return (
              EditorIssue(IssueKind.leftToAssign,
                  amountMinor: amountMinor - sum),
              null
            );
          }
          if (sum > amountMinor) {
            return (
              EditorIssue(IssueKind.overAssigned,
                  amountMinor: sum - amountMinor),
              null
            );
          }
        case SplitMethod.percent:
          final int total = participants.fold(
              0, (a, id) => a + scaleWeight(percent[id] ?? 0));
          if (total != 100 * 10000 ||
              participants.any((id) => (percent[id] ?? 0) <= 0)) {
            return (
              EditorIssue(IssueKind.percentNot100,
                  amountMinor: 100 * 10000 - total),
              null
            );
          }
        case SplitMethod.shares:
          if (participants.any((id) => (portions[id] ?? 1) <= 0)) {
            return (const EditorIssue(IssueKind.portionsMissing), null);
          }
        default:
      }
    }
    if (severalPayers) {
      final int target = amountMinor;
      if (payersTotal < target) {
        return (
          EditorIssue(IssueKind.payersLeft, amountMinor: target - payersTotal),
          null
        );
      }
      if (payersTotal > target) {
        return (
          EditorIssue(IssueKind.payersOver, amountMinor: payersTotal - target),
          null
        );
      }
    }
    try {
      return (null, buildExpense(draft, myMemberId: myId));
    } on SplitException catch (e) {
      return (EditorIssue(IssueKind.other, message: e.message), null);
    }
  }

  /// What the group owes me for this expense (positive) or I owe (negative).
  int get myNet {
    final BuiltExpense? b = built;
    if (b == null) return 0;
    int paidByMe = 0, owedByMe = 0;
    for (final p in b.payload.payers) {
      if (p.memberId == myId) paidByMe += p.paidMinor;
    }
    for (final s in b.payload.shares) {
      if (s.memberId == myId) owedByMe += s.owedMinor;
    }
    return paidByMe - owedByMe;
  }

  /// My share of the group's part (what my personal ledger counts as shared
  /// spending).
  int get myShare {
    final BuiltExpense? b = built;
    if (b == null) return 0;
    return b.payload.shares
        .where((s) => s.memberId == myId)
        .fold(0, (a, s) => a + s.owedMinor);
  }

  // --------------------------------------------------------- operations

  /// "Itemize the bill": starts with one empty item for everyone.
  void startItemizing() => update(() {
        itemized = true;
      });

  void stopItemizing() => update(() {
        itemized = false;
      });

  /// Who's in for a new item: the previous item's people, or everyone.
  List<LineShare> get defaultItemShares {
    final List<DraftLine> list = items;
    if (list.isNotEmpty) {
      return [for (final s in list.last.shares) LineShare(s.memberId)];
    }
    return [for (final m in members) LineShare(m.id)];
  }

  DraftLine newItem(String name, int amount) => DraftLine(
        id: const Uuid().v4(),
        kind: LineKind.item,
        split: LineSplit.equal,
        name: name,
        amountMinor: amount,
        shares: defaultItemShares,
      );

  void putLine(DraftLine line) => update(() {
        final int i = lines.indexWhere((l) => l.id == line.id);
        if (i < 0) {
          // Items before adjustments.
          if (line.kind == LineKind.item) {
            final int firstAdj =
                lines.indexWhere((l) => l.kind != LineKind.item);
            lines.insert(firstAdj < 0 ? lines.length : firstAdj, line);
          } else {
            lines.add(line);
          }
        } else {
          lines[i] = line;
        }
      });

  DraftLine? removeLine(String id) {
    final int i = lines.indexWhere((l) => l.id == id);
    if (i < 0) return null;
    late DraftLine removed;
    update(() => removed = lines.removeAt(i));
    return removed;
  }

  void insertLine(int index, DraftLine line) =>
      update(() => lines.insert(index.clamp(0, lines.length), line));

  /// The proportional adjustment for [kind] applied to everyone with items.
  DraftLine newAdjustment(LineKind kind, int amount, String name) => DraftLine(
        id: const Uuid().v4(),
        kind: kind,
        split: LineSplit.proportional,
        name: name,
        amountMinor: amount,
        shares: _peopleWithItems(),
      );

  List<LineShare> _peopleWithItems() {
    final Set<String> ids = {
      for (final l in items)
        for (final s in l.shares) s.memberId
    };
    return [
      for (final m in members)
        if (ids.contains(m.id)) LineShare(m.id)
    ];
  }

  /// Proportional adjustments follow whoever has items (after edits).
  void refreshAdjustmentPeople() => update(() {
        for (int i = 0; i < lines.length; i++) {
          final DraftLine l = lines[i];
          if (l.kind != LineKind.item && l.split == LineSplit.proportional) {
            lines[i] = l.copyWith(shares: _peopleWithItems());
          }
        }
      });

  // ----------------------------------------------------------- editing

  /// Opens a saved expense: the shared part from the cache, my personal
  /// items (and the personal parts of adjustments) from this phone.
  static ExpenseEditor fromSaved({
    required CloudExpense expense,
    required Map<String, int> payers,
    required List<CloudExpenseShare> shares,
    required List<CloudExpenseItem> items,
    required List<LocalExpenseItem> personal,
    required List<EditorMember> members,
    required String myId,
  }) {
    // Members who left still appear if they're in this expense.
    final ExpenseEditor e = ExpenseEditor(
      id: expense.id,
      editing: true,
      groupId: expense.groupId,
      currency: expense.currency,
      members: members,
      myId: myId,
      spentAt: expense.spentAt,
      amountMinor: expense.amountMinor,
      title: expense.title,
      categoryKey: expense.categoryKey,
    );
    final SplitMethod m = splitMethodFromName(expense.splitMethod);
    if (payers.length == 1) {
      e.payerId = payers.keys.single;
    } else {
      e.severalPayers = true;
      e.paid.addAll(payers);
    }
    if (m != SplitMethod.itemized) {
      e.method = m;
      e.participants = {for (final s in shares) s.memberId};
      for (final s in shares) {
        if (m == SplitMethod.shares) e.portions[s.memberId] = s.shareInput ?? 1;
        if (m == SplitMethod.percent) e.percent[s.memberId] = s.shareInput ?? 0;
        if (m == SplitMethod.exact) e.exact[s.memberId] = s.owedMinor;
      }
      return e;
    }
    e.itemized = true;
    final Map<String, LocalExpenseItem> personalAdj = {
      for (final p in personal)
        if (p.kind != 'item') p.id: p
    };
    final List<LocalExpenseItem> personalItems =
        personal.where((p) => p.kind == 'item').toList();
    int personalTotal = 0;
    final Set<String> seenAdj = {};
    for (final CloudExpenseItem it in items) {
      final LineKind kind = LineKind.values
          .firstWhere((k) => k.name == it.kind, orElse: () => LineKind.item);
      int amount = it.amountMinor;
      if (kind != LineKind.item) {
        seenAdj.add(it.id);
        // The personal part was kept on this phone; the whole adjustment is
        // what the user entered.
        final int part = personalAdj[it.id]?.amountMinor ?? 0;
        amount += part.abs();
      }
      e.lines.add(DraftLine(
        id: it.id,
        kind: kind,
        split: LineSplit.values.firstWhere((s) => s.name == it.split,
            orElse: () => LineSplit.equal),
        name: it.name,
        amountMinor: amount,
        categoryKey: it.categoryKey,
        shares: [
          for (final Map s in (jsonDecode(it.sharesJson) as List).cast<Map>())
            LineShare(s['memberId'] as String,
                weight: (s['weight'] as num?)?.toDouble(),
                exactMinor: s['exactMinor'] as int?),
        ],
      ));
    }
    // Adjustments whose shared part was 0 exist only on this phone.
    for (final LocalExpenseItem p in personalAdj.values) {
      if (seenAdj.contains(p.id)) continue;
      final LineKind kind = LineKind.values
          .firstWhere((k) => k.name == p.kind, orElse: () => LineKind.tax);
      e.lines.add(DraftLine(
        id: p.id,
        kind: kind,
        split: LineSplit.proportional,
        name: p.name,
        amountMinor: p.amountMinor.abs(),
        shares: const [],
      ));
    }
    final List<DraftLine> mine = [
      for (final p in personalItems)
        DraftLine(
          id: p.id,
          kind: LineKind.item,
          split: LineSplit.equal,
          name: p.name,
          amountMinor: p.baseAmountMinor ?? p.amountMinor,
          shares: [LineShare(myId)],
          localCategoryFk: p.categoryFk,
        ),
    ];
    for (final p in personalItems) {
      personalTotal += p.amountMinor;
    }
    // Items first (mine after the shared ones), then adjustments.
    final int firstAdj = e.lines.indexWhere((l) => l.kind != LineKind.item);
    e.lines.insertAll(firstAdj < 0 ? e.lines.length : firstAdj, mine);
    e.amountMinor = expense.amountMinor + personalTotal;
    e._personalAtStart = {for (final p in personalItems) p.id};
    // An adjustment kept only on this phone: everyone with items.
    final List<LineShare> withItems = e._peopleWithItems();
    for (int i = 0; i < e.lines.length; i++) {
      if (e.lines[i].kind != LineKind.item && e.lines[i].shares.isEmpty) {
        e.lines[i] = e.lines[i].copyWith(shares: withItems);
      }
    }
    return e;
  }
}
