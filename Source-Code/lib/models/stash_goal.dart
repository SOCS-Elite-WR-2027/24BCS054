import '../utils/currency_utils.dart';

/// Flexible student savings stash goal stored offline using integer paise.
class StashGoal {
  const StashGoal({
    required this.id,
    required this.name,
    required this.targetPaise,
    required this.savedPaise,
    this.emoji = '💰',
    this.colorHex = 0xFF0E7490,
    this.deadline,
    this._createdAt,
    this._updatedAt,
  });

  /// Unique offline identifier.
  final String id;

  /// Short goal label (e.g., `"Textbooks"` or `"Goa Trip"`).
  final String name;

  /// Target amount in integer paise (`₹1 = 100 paise`).
  final int targetPaise;

  /// Currently stashed amount in integer paise.
  final int savedPaise;

  /// Visual emoji badge shown on stash cards.
  final String emoji;

  /// Accent color integer (ARGB) for progress bars and chips.
  final int colorHex;

  /// Optional target completion date.
  final DateTime? deadline;

  final DateTime? _createdAt;
  final DateTime? _updatedAt;

  /// Convenience rupee value of [targetPaise].
  double get targetAmount => targetPaise / 100.0;

  /// Convenience rupee value of [savedPaise].
  double get savedAmount => savedPaise / 100.0;

  /// Amount left to reach [targetPaise], clamped to `>= 0`.
  int get remainingPaise =>
      targetPaise > savedPaise ? targetPaise - savedPaise : 0;

  /// Progress ratio in `[0.0, 1.0]`.
  double get progress =>
      targetPaise <= 0 ? 0.0 : (savedPaise / targetPaise).clamp(0.0, 1.0);

  /// `true` once [savedPaise] meets or exceeds a positive [targetPaise].
  bool get isCompleted => targetPaise > 0 && savedPaise >= targetPaise;

  /// Timestamp when the stash was created (defaults to epoch fallback).
  DateTime get createdAt =>
      _createdAt ?? _updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  /// Timestamp when the stash was last updated.
  DateTime get updatedAt => _updatedAt ?? createdAt;

  /// Returns a copy with selectively overridden fields.
  StashGoal copyWith({
    String? id,
    String? name,
    int? targetPaise,
    int? savedPaise,
    String? emoji,
    int? colorHex,
    DateTime? deadline,
    bool clearDeadline = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      StashGoal(
        id: id ?? this.id,
        name: name ?? this.name,
        targetPaise: targetPaise ?? this.targetPaise,
        savedPaise: savedPaise ?? this.savedPaise,
        emoji: emoji ?? this.emoji,
        colorHex: colorHex ?? this.colorHex,
        deadline: clearDeadline ? null : (deadline ?? this.deadline),
        createdAt: createdAt ?? _createdAt,
        updatedAt: updatedAt ?? _updatedAt,
      );

  /// Serializes this goal to a JSON-compatible map.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'targetPaise': targetPaise,
        'savedPaise': savedPaise,
        'emoji': emoji,
        'colorHex': colorHex,
        'deadline': deadline?.toIso8601String(),
        'createdAt': _createdAt?.toIso8601String(),
        'updatedAt': _updatedAt?.toIso8601String(),
      };

  /// Deserializes a [StashGoal] safely from JSON, supporting legacy keys.
  factory StashGoal.fromJson(Map<String, dynamic> json) {
    final targetPaise = _readPaise(json, 'targetPaise', 'targetAmount');
    final savedPaise = _readPaise(json, 'savedPaise', 'savedAmount');
    final rawEmoji = (json['emoji'] as String?)?.trim() ?? '';
    return StashGoal(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Savings',
      targetPaise: targetPaise,
      savedPaise: savedPaise,
      emoji: rawEmoji.isEmpty ? '💰' : rawEmoji,
      colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFF0E7490,
      deadline: json['deadline'] != null
          ? DateTime.tryParse(json['deadline'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  static int _readPaise(
    Map<String, dynamic> json,
    String paiseKey,
    String rupeeKey,
  ) {
    final rawPaise = json[paiseKey];
    if (rawPaise is num && rawPaise.isFinite) return rawPaise.round();
    final rawRupees = json[rupeeKey];
    if (rawRupees is num && rawRupees.isFinite) {
      return CurrencyUtils.roundToPaise(rawRupees);
    }
    return 0;
  }
}
