import 'dart:convert';

/// One named line item on a transaction (stored in [Transaction.itemsJson]).
class TransactionItem {
  TransactionItem({
    required this.name,
    required this.amount,
    this.categoryId,
    this.isGroupItem = false,
  });

  final String name;
  final double amount;
  final String? categoryId;
  final bool isGroupItem;

  Map<String, dynamic> toJson() => {
        'name': name,
        'amount': amount,
        if (categoryId != null && categoryId!.isNotEmpty) 'categoryId': categoryId,
        'isGroupItem': isGroupItem,
      };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      name: json['name']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      categoryId: json['categoryId']?.toString(),
      isGroupItem: json['isGroupItem'] == true || json['isGroupItem'] == 1,
    );
  }

  TransactionItem copyWith({
    String? name,
    double? amount,
    String? categoryId,
    bool? isGroupItem,
  }) {
    return TransactionItem(
      name: name ?? this.name,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      isGroupItem: isGroupItem ?? this.isGroupItem,
    );
  }
}

List<TransactionItem> parseTransactionItemsJson(String? raw) {
  if (raw == null) return [];
  final t = raw.trim();
  if (t.isEmpty || t == '[]') return [];
  try {
    final decoded = json.decode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((e) => TransactionItem.fromJson(
              Map<String, dynamic>.from(
                e.map((k, v) => MapEntry(k.toString(), v)),
              ),
            ))
        .toList();
  } catch (_) {
    return [];
  }
}

String transactionItemsToJson(List<TransactionItem> items) {
  if (items.isEmpty) return '[]';
  return json.encode(items.map((e) => e.toJson()).toList());
}

double sumTransactionItemAmounts(List<TransactionItem> items) {
  double s = 0;
  for (final e in items) {
    s += e.amount;
  }
  return s;
}

double sumGroupTaggedItemAmounts(List<TransactionItem> items) {
  double s = 0;
  for (final e in items) {
    if (e.isGroupItem) s += e.amount;
  }
  return s;
}
