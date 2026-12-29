/// Flexible savings stash goal model using integer paise.
class StashGoal {
  const StashGoal({
    required this.id,
    required this.name,
    required this.targetPaise,
    required this.savedPaise,
    required this.createdAt,
    required this.updatedAt,
    this.deadline,
    this.colorHex = 0xFF0E7490,
  });

  final String id;
  final String name;
  final int targetPaise;
  final int savedPaise;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deadline;
  final int colorHex;

  double get progress =>
      targetPaise <= 0 ? 0.0 : (savedPaise / targetPaise).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'targetPaise': targetPaise,
        'savedPaise': savedPaise,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'deadline': deadline?.toIso8601String(),
        'colorHex': colorHex,
      };

  factory StashGoal.fromJson(Map<String, dynamic> json) => StashGoal(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Savings',
        targetPaise: (json['targetPaise'] as num?)?.round() ?? 0,
        savedPaise: (json['savedPaise'] as num?)?.round() ?? 0,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        deadline: json['deadline'] != null
            ? DateTime.tryParse(json['deadline'] as String)
            : null,
        colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFF0E7490,
      );
}
