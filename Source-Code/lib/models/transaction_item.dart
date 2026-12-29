/// Supported cash-flow entry types for BudgetFlow.
enum TransactionType {
  spent,
  received,
  stashDeposit,
  stashWithdraw,
  iouSettlement,
}

/// A single ledger entry stored offline using integer paise.
class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.type,
    required this.amountPaise,
    required this.category,
    required this.occurredAt,
    required this.createdAt,
    this.note = '',
    this.stashId,
    this.splitBillId,
  });

  final String id;
  final TransactionType type;
  final int amountPaise;
  final String category;
  final DateTime occurredAt;
  final DateTime createdAt;
  final String note;
  final String? stashId;
  final String? splitBillId;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'type': type.name,
        'amountPaise': amountPaise,
        'category': category,
        'occurredAt': occurredAt.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'note': note,
        'stashId': stashId,
        'splitBillId': splitBillId,
      };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? TransactionType.spent.name;
    final parsedType = TransactionType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => TransactionType.spent,
    );
    return TransactionItem(
      id: json['id'] as String? ?? '',
      type: parsedType,
      amountPaise: (json['amountPaise'] as num?)?.round() ?? 0,
      category: json['category'] as String? ?? 'Other',
      occurredAt: DateTime.tryParse(json['occurredAt'] as String? ?? '') ??
          DateTime.now(),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      note: json['note'] as String? ?? '',
      stashId: json['stashId'] as String?,
      splitBillId: json['splitBillId'] as String?,
    );
  }
}
