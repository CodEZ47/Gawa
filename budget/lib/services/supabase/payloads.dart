// Payloads sent to the server, built field by field from an allowlist
// (docs/supabase-design.md §2.3, §4.6, §9.6). Never from a local row's toJson().
// The server enforces the same allowlists and refuses anything else (22023).

import 'package:budget/services/split_calculator.dart';

const List<String> kExpensePayloadKeys = [
  'id', 'group_id', 'title', 'amount_minor', 'currency', 'category_key',
  'spent_at', 'split_method', 'payers', 'shares', 'items', //
];
const List<String> kPayerKeys = ['member_id', 'paid_minor'];
const List<String> kShareKeys = ['member_id', 'owed_minor', 'share_input'];
const List<String> kItemKeys = [
  'id', 'position', 'kind', 'split', 'name', 'amount_minor', 'category_key',
  'shares', //
];
const List<String> kItemShareKeys = ['member_id', 'weight', 'exact_minor'];
const List<String> kSettlementPayloadKeys = [
  'id', 'group_id', 'kind', 'from_member_id', 'to_member_id', 'amount_minor',
  'currency', 'settled_at', 'method', //
];

/// Shared category keys the server accepts (§4.2).
const List<String> kSharedCategoryKeys = [
  'food',
  'transport',
  'rent',
  'utilities',
  'entertainment',
  'other',
];

/// Refused before sending (§9.6 guard): titles must never carry SMS text.
class PayloadException implements Exception {
  const PayloadException(this.message);
  final String message;
  @override
  String toString() => 'PayloadException($message)';
}

class PayloadPayer {
  const PayloadPayer(this.memberId, this.paidMinor);
  final String memberId;
  final int paidMinor;
  Map<String, dynamic> toJson() =>
      {'member_id': memberId, 'paid_minor': paidMinor};
}

class PayloadShare {
  const PayloadShare(this.memberId, this.owedMinor, {this.shareInput});
  final String memberId;
  final int owedMinor;
  final double? shareInput;
  Map<String, dynamic> toJson() => {
        'member_id': memberId,
        'owed_minor': owedMinor,
        'share_input': shareInput
      };
}

/// A shared expense exactly as `save_expense` takes it. Only SHARED lines go
/// in [items]: personal-only lines stay in LocalExpenseItems (D24).
class SharedExpensePayload {
  SharedExpensePayload({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amountMinor,
    required this.currency,
    required this.categoryKey,
    required this.spentAt,
    required this.splitMethod,
    required this.payers,
    required this.shares,
    this.items = const [],
    String? localNote,
  }) {
    _guardTitle(title, localNote);
    if (!kSharedCategoryKeys.contains(categoryKey)) {
      throw PayloadException('Unknown category key "$categoryKey".');
    }
  }

  final String id;
  final String groupId;
  final String title;
  final int amountMinor;
  final String currency;
  final String categoryKey;
  final DateTime spentAt;
  final SplitMethod splitMethod;
  final List<PayloadPayer> payers;
  final List<PayloadShare> shares;
  final List<SplitLine> items;

  Map<String, dynamic> toJson() => {
        'id': id,
        'group_id': groupId,
        'title': title,
        'amount_minor': amountMinor,
        'currency': currency,
        'category_key': categoryKey,
        'spent_at': spentAt.toUtc().toIso8601String(),
        'split_method': splitMethod.name,
        'payers': [for (final p in payers) p.toJson()],
        'shares': [for (final s in shares) s.toJson()],
        'items': [
          for (final SplitLine line in items)
            {
              'id': line.id,
              'position': line.position,
              'kind': line.kind.name,
              'split': line.split.name,
              'name': line.name,
              'amount_minor': line.amountMinor,
              'category_key':
                  line.kind == LineKind.item ? line.categoryKey : null,
              'shares': [
                for (final LineShare s in line.shares)
                  {
                    'member_id': s.memberId,
                    'weight': line.split == LineSplit.shares ? s.weight : null,
                    'exact_minor':
                        line.split == LineSplit.exact ? s.exactMinor : null,
                  }
              ],
            }
        ],
      };
}

/// A payment or forgiveness as `save_settlement` takes it.
class SettlementPayload {
  SettlementPayload({
    required this.id,
    required this.groupId,
    required this.kind,
    required this.fromMemberId,
    required this.toMemberId,
    required this.amountMinor,
    required this.currency,
    required this.settledAt,
    this.method,
  }) {
    if (kind != 'payment' && kind != 'forgiveness') {
      throw PayloadException('Unknown settlement kind "$kind".');
    }
    if (kind == 'forgiveness' && method != null) {
      throw const PayloadException('A forgiveness has no payment method.');
    }
  }

  final String id;
  final String groupId;

  /// payment | forgiveness
  final String kind;
  final String fromMemberId;
  final String toMemberId;
  final int amountMinor;
  final String currency;
  final DateTime settledAt;

  /// cash | mobile_money | bank | other (payments only)
  final String? method;

  Map<String, dynamic> toJson() => {
        'id': id,
        'group_id': groupId,
        'kind': kind,
        'from_member_id': fromMemberId,
        'to_member_id': toMemberId,
        'amount_minor': amountMinor,
        'currency': currency,
        'settled_at': settledAt.toUtc().toIso8601String(),
        'method': method,
      };
}

/// §9.6: the title is refused if it contains the SMS-draft marker, equals the
/// local note, or is too long.
void _guardTitle(String title, String? localNote) {
  final String trimmed = title.trim();
  if (trimmed.isEmpty) throw const PayloadException('Add a title.');
  if (trimmed.length > 120) {
    throw const PayloadException('The title can be at most 120 characters.');
  }
  if (trimmed.contains('[sms_draft]')) {
    throw const PayloadException("The title can't contain SMS text.");
  }
  if (localNote != null &&
      localNote.trim().isNotEmpty &&
      trimmed == localNote.trim()) {
    throw const PayloadException("The title can't be the transaction's note.");
  }
}
