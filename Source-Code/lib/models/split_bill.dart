/// How a shared bill is divided across participants.
enum SplitMode { equal, custom }

/// One participant's share in a split bill (integer paise).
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

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'sharePaise': sharePaise,
        'isPayer': isPayer,
        'isSettled': isSettled,
        'settledAt': settledAt?.toIso8601String(),
      };

  factory SplitParticipant.fromJson(Map<String, dynamic> json) =>
      SplitParticipant(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        sharePaise: (json['sharePaise'] as num?)?.round() ?? 0,
        isPayer: json['isPayer'] as bool? ?? false,
        isSettled: json['isSettled'] as bool? ?? false,
        settledAt: json['settledAt'] != null
            ? DateTime.tryParse(json['settledAt'] as String)
            : null,
      );
}

/// Shared expense with participant shares and IOU tracking.
class SplitBill {
  const SplitBill({
    required this.id,
    required this.title,
    required this.totalPaise,
    required this.splitMode,
    required this.paidBySelf,
    required this.payerName,
    required this.participants,
    required this.occurredAt,
    this.note = '',
  });

  final String id;
  final String title;
  final int totalPaise;
  final SplitMode splitMode;
  final bool paidBySelf;
  final String payerName;
  final List<SplitParticipant> participants;
  final DateTime occurredAt;
  final String note;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'totalPaise': totalPaise,
        'splitMode': splitMode.name,
        'paidBySelf': paidBySelf,
        'payerName': payerName,
        'participants': participants.map((p) => p.toJson()).toList(),
        'occurredAt': occurredAt.toIso8601String(),
        'note': note,
      };

  factory SplitBill.fromJson(Map<String, dynamic> json) {
    final modeName = json['splitMode'] as String? ?? SplitMode.equal.name;
    final parsedMode = SplitMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => SplitMode.equal,
    );
    final rawParticipants = json['participants'] as List<dynamic>? ?? const [];
    return SplitBill(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Split Bill',
      totalPaise: (json['totalPaise'] as num?)?.round() ?? 0,
      splitMode: parsedMode,
      paidBySelf: json['paidBySelf'] as bool? ?? true,
      payerName: json['payerName'] as String? ?? 'You',
      participants: rawParticipants
          .whereType<Map<String, dynamic>>()
          .map(SplitParticipant.fromJson)
          .toList(),
      occurredAt: DateTime.tryParse(json['occurredAt'] as String? ?? '') ??
          DateTime.now(),
      note: json['note'] as String? ?? '',
    );
  }
}
