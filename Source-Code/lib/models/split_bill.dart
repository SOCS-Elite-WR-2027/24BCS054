import '../utils/currency_utils.dart';

/// How a shared bill is divided across participants.
enum SplitMode { equal, custom }

/// One participant's share in a split bill stored in integer paise.
class SplitParticipant {
  const SplitParticipant({
    required this.id,
    required this.name,
    required this.sharePaise,
    this.isPayer = false,
    this.isSettled = false,
    this.settledAt,
  });

  final String id;
  final String name;
  final int sharePaise;
  final bool isPayer;
  final bool isSettled;
  final DateTime? settledAt;

  /// Convenience rupee value derived from [sharePaise].
  double get shareAmount => sharePaise / 100.0;

  SplitParticipant copyWith({
    String? id,
    String? name,
    int? sharePaise,
    bool? isPayer,
    bool? isSettled,
    DateTime? settledAt,
    bool clearSettledAt = false,
  }) =>
      SplitParticipant(
        id: id ?? this.id,
        name: name ?? this.name,
        sharePaise: sharePaise ?? this.sharePaise,
        isPayer: isPayer ?? this.isPayer,
        isSettled: isSettled ?? this.isSettled,
        settledAt: clearSettledAt ? null : (settledAt ?? this.settledAt),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'sharePaise': sharePaise,
        'isPayer': isPayer,
        'isSettled': isSettled,
        'settledAt': settledAt?.toIso8601String(),
      };

  factory SplitParticipant.fromJson(Map<String, dynamic> json) {
    final rawPaise = json['sharePaise'];
    final int sharePaise;
    if (rawPaise is num && rawPaise.isFinite) {
      sharePaise = rawPaise.round();
    } else if (json['shareAmount'] is num) {
      sharePaise = CurrencyUtils.roundToPaise(json['shareAmount'] as num);
    } else {
      sharePaise = 0;
    }

    return SplitParticipant(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      sharePaise: sharePaise,
      isPayer: json['isPayer'] as bool? ?? false,
      isSettled: json['isSettled'] as bool? ?? false,
      settledAt: json['settledAt'] != null
          ? DateTime.tryParse(json['settledAt'] as String)
          : null,
    );
  }
}

/// Shared student expense with exact integer-paise shares and IOU tracking.
class SplitBill {
  const SplitBill({
    required this.id,
    required this.title,
    required this.totalPaise,
    required this.paidByMe,
    required this.participants,
    this.splitMode = SplitMode.equal,
    this.payerName = 'You',
    this.settled = false,
    this._date,
    this.notes = '',
  });

  /// Unique offline identifier.
  final String id;

  /// Short bill description (e.g., `"Hostel Pizza Night"`).
  final String title;

  /// Exact bill total in integer paise (`₹1 = 100 paise`).
  final int totalPaise;

  /// `true` when the current user paid upfront (others owe me).
  final bool paidByMe;

  /// All participants and their individual share amounts.
  final List<SplitParticipant> participants;

  /// Whether shares were divided equally or entered manually.
  final SplitMode splitMode;

  /// Display name of the person who paid the bill.
  final String payerName;

  /// Manual override flag indicating the bill is fully settled.
  final bool settled;

  final DateTime? _date;

  /// Optional note about the bill.
  final String notes;

  /// Convenience rupee value derived from [totalPaise].
  double get totalAmount => totalPaise / 100.0;

  /// Local date when the bill occurred.
  DateTime get date => _date ?? DateTime.fromMillisecondsSinceEpoch(0);

  /// `true` when explicitly marked [settled] or all non-payer shares are settled.
  bool get isFullySettled =>
      settled || participants.every((p) => p.isPayer || p.isSettled);

  /// Total unsettled amount (in paise) across non-payer participants.
  int get pendingPaise {
    if (settled) return 0;
    var total = 0;
    for (final p in participants) {
      if (!p.isPayer && !p.isSettled) total += p.sharePaise;
    }
    return total;
  }

  /// Splits [totalPaise] evenly across [count] people, distributing remainder
  /// paise (`+1` paisa each to the first `totalPaise % count` shares) so the
  /// returned list always sums strictly to [totalPaise].
  static List<int> equalSharesPaise(int totalPaise, int count) {
    if (count <= 0) return const <int>[];
    final base = totalPaise ~/ count;
    final remainder = totalPaise % count;
    return List<int>.generate(
      count,
      (index) => index < remainder ? base + 1 : base,
      growable: false,
    );
  }

  SplitBill copyWith({
    String? id,
    String? title,
    int? totalPaise,
    bool? paidByMe,
    List<SplitParticipant>? participants,
    SplitMode? splitMode,
    String? payerName,
    bool? settled,
    DateTime? date,
    String? notes,
  }) =>
      SplitBill(
        id: id ?? this.id,
        title: title ?? this.title,
        totalPaise: totalPaise ?? this.totalPaise,
        paidByMe: paidByMe ?? this.paidByMe,
        participants: participants ?? this.participants,
        splitMode: splitMode ?? this.splitMode,
        payerName: payerName ?? this.payerName,
        settled: settled ?? this.settled,
        date: date ?? _date,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'totalPaise': totalPaise,
        'paidByMe': paidByMe,
        'participants': participants.map((p) => p.toJson()).toList(),
        'splitMode': splitMode.name,
        'payerName': payerName,
        'settled': isFullySettled,
        'date': _date?.toIso8601String(),
        'notes': notes,
      };

  factory SplitBill.fromJson(Map<String, dynamic> json) {
    final modeName = json['splitMode'] as String? ?? SplitMode.equal.name;
    final parsedMode = SplitMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => SplitMode.equal,
    );
    final rawPaise = json['totalPaise'];
    final int totalPaise;
    if (rawPaise is num && rawPaise.isFinite) {
      totalPaise = rawPaise.round();
    } else if (json['totalAmount'] is num) {
      totalPaise = CurrencyUtils.roundToPaise(json['totalAmount'] as num);
    } else {
      totalPaise = 0;
    }

    final rawParticipants = json['participants'] as List<dynamic>? ?? const [];
    final rawDate = (json['date'] ?? json['occurredAt']) as String?;
    return SplitBill(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Split Bill',
      totalPaise: totalPaise,
      paidByMe: (json['paidByMe'] ?? json['paidBySelf']) as bool? ?? true,
      participants: rawParticipants
          .whereType<Map<String, dynamic>>()
          .map(SplitParticipant.fromJson)
          .toList(),
      splitMode: parsedMode,
      payerName: json['payerName'] as String? ?? 'You',
      settled: json['settled'] as bool? ?? false,
      date: rawDate != null ? DateTime.tryParse(rawDate) : null,
      notes: (json['notes'] ?? json['note']) as String? ?? '',
    );
  }
}
