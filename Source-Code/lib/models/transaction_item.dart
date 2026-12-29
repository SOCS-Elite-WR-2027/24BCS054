import '../utils/currency_utils.dart';

/// Supported cash-flow entry types for BudgetFlow.
enum TransactionType {
  spent,
  received,
  stashDeposit,
  stashWithdraw,
  iouSettlement;

  /// `true` when this entry increases liquid cash available.
  bool get isInflow =>
      this == TransactionType.received ||
      this == TransactionType.stashWithdraw ||
      this == TransactionType.iouSettlement;

  /// `true` when this entry decreases liquid cash available.
  bool get isOutflow => !isInflow;
}

/// A single student ledger entry stored offline using exact integer paise.
///
/// Use [amountPaise] for arithmetic and [amount] for rupee display convenience.
class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.title,
    required this.amountPaise,
    required this.type,
    required this.category,
    required this.date,
    this.notes = '',
    this._createdAt,
    this.stashId,
    this.splitBillId,
  });

  /// Unique offline identifier.
  final String id;

  /// Short human-readable description (e.g., `"Canteen Lunch"`).
  final String title;

  /// Exact monetary amount in integer paise (`₹1 = 100 paise`).
  final int amountPaise;

  /// Entry classification (`spent`, `received`, stash transfer, or settlement).
  final TransactionType type;

  /// Category label (e.g., `"Food"`, `"Travel"`, `"Allowance"`).
  final String category;

  /// Local calendar date/time when the transaction happened.
  final DateTime date;

  /// Optional extra details or receipt note.
  final String notes;

  final DateTime? _createdAt;

  /// Optional link to a [StashGoal.id] for stash transfers.
  final String? stashId;

  /// Optional link to a [SplitBill.id] for split settlements.
  final String? splitBillId;

  /// Convenience rupee value derived from [amountPaise].
  double get amount => amountPaise / 100.0;

  /// Timestamp when this record was created locally.
  DateTime get createdAt => _createdAt ?? date;

  /// Returns a signed paise delta (`+` inflow, `-` outflow).
  int get signedAmountPaise => type.isInflow ? amountPaise : -amountPaise;

  /// Returns a copy with selectively overridden fields.
  TransactionItem copyWith({
    String? id,
    String? title,
    int? amountPaise,
    TransactionType? type,
    String? category,
    DateTime? date,
    String? notes,
    DateTime? createdAt,
    String? stashId,
    String? splitBillId,
  }) =>
      TransactionItem(
        id: id ?? this.id,
        title: title ?? this.title,
        amountPaise: amountPaise ?? this.amountPaise,
        type: type ?? this.type,
        category: category ?? this.category,
        date: date ?? this.date,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? _createdAt,
        stashId: stashId ?? this.stashId,
        splitBillId: splitBillId ?? this.splitBillId,
      );

  /// Serializes this entry to a JSON-compatible map.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'amountPaise': amountPaise,
        'type': type.name,
        'category': category,
        'date': date.toIso8601String(),
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'stashId': stashId,
        'splitBillId': splitBillId,
      };

  /// Deserializes a [TransactionItem] safely from JSON, supporting legacy keys.
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? TransactionType.spent.name;
    final parsedType = TransactionType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => TransactionType.spent,
    );

    final rawPaise = json['amountPaise'];
    final int amountPaise;
    if (rawPaise is num && rawPaise.isFinite) {
      amountPaise = rawPaise.round();
    } else if (json['amount'] is num) {
      amountPaise = CurrencyUtils.roundToPaise(json['amount'] as num);
    } else {
      amountPaise = 0;
    }

    final rawDate =
        (json['date'] ?? json['occurredAt']) as String? ?? '';
    final parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    final parsedCreated = DateTime.tryParse(json['createdAt'] as String? ?? '');
    final category = json['category'] as String? ?? 'Other';
    final rawTitle = (json['title'] as String?)?.trim() ?? '';

    return TransactionItem(
      id: json['id'] as String? ?? '',
      title: rawTitle.isEmpty ? category : rawTitle,
      amountPaise: amountPaise,
      type: parsedType,
      category: category,
      date: parsedDate,
      notes: (json['notes'] ?? json['note']) as String? ?? '',
      createdAt: parsedCreated,
      stashId: json['stashId'] as String?,
      splitBillId: json['splitBillId'] as String?,
    );
  }
}
