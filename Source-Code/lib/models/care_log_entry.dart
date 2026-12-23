enum CareLogType {
  play('Play'),
  feeding('Feeding'),
  litter('Litter');

  const CareLogType(this.label);
  final String label;

  static CareLogType fromName(String? value) {
    return CareLogType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => CareLogType.play,
    );
  }
}

enum AppetiteLevel {
  eager('Eager'),
  normal('Normal'),
  low('Low'),
  refused('Refused');

  const AppetiteLevel(this.label);
  final String label;

  bool get isWatch => this == AppetiteLevel.low || this == AppetiteLevel.refused;

  static AppetiteLevel fromName(String? value) {
    return AppetiteLevel.values.firstWhere(
      (level) => level.name == value,
      orElse: () => AppetiteLevel.normal,
    );
  }
}

enum LitterStatus {
  normal('Normal'),
  soft('Soft stool'),
  hard('Hard stool'),
  frequent('Frequent'),
  infrequent('Infrequent'),
  straining('Straining'),
  bloodOrUnusual('Blood / unusual');

  const LitterStatus(this.label);
  final String label;

  bool get isUrgent =>
      this == LitterStatus.straining || this == LitterStatus.bloodOrUnusual;

  bool get isWatch =>
      this == LitterStatus.soft ||
      this == LitterStatus.hard ||
      this == LitterStatus.frequent ||
      this == LitterStatus.infrequent;

  static LitterStatus fromName(String? value) {
    return LitterStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => LitterStatus.normal,
    );
  }
}

class CareLogEntry {
  const CareLogEntry({
    required this.id,
    required this.type,
    required this.timestamp,
    this.durationMinutes,
    this.amountLabel,
    this.appetiteLevel,
    this.litterStatus,
    this.note = '',
  });

  final String id;
  final CareLogType type;
  final DateTime timestamp;
  final int? durationMinutes;
  final String? amountLabel;
  final AppetiteLevel? appetiteLevel;
  final LitterStatus? litterStatus;
  final String note;

  String get headline {
    return switch (type) {
      CareLogType.play => 'Play session • ${durationMinutes ?? 10} min',
      CareLogType.feeding =>
        'Meal • ${amountLabel ?? 'Normal'} (${(appetiteLevel ?? AppetiteLevel.normal).label})',
      CareLogType.litter =>
        'Litter visit • ${(litterStatus ?? LitterStatus.normal).label}',
    };
  }

  bool get hasUrgentFlag =>
      type == CareLogType.litter && (litterStatus?.isUrgent ?? false);

  bool get hasWatchFlag =>
      (type == CareLogType.litter && (litterStatus?.isWatch ?? false)) ||
      (type == CareLogType.feeding && (appetiteLevel?.isWatch ?? false));

  CareLogEntry copyWith({
    String? id,
    CareLogType? type,
    DateTime? timestamp,
    int? durationMinutes,
    String? amountLabel,
    AppetiteLevel? appetiteLevel,
    LitterStatus? litterStatus,
    String? note,
  }) {
    return CareLogEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      amountLabel: amountLabel ?? this.amountLabel,
      appetiteLevel: appetiteLevel ?? this.appetiteLevel,
      litterStatus: litterStatus ?? this.litterStatus,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'durationMinutes': durationMinutes,
      'amountLabel': amountLabel,
      'appetiteLevel': appetiteLevel?.name,
      'litterStatus': litterStatus?.name,
      'note': note,
    };
  }

  factory CareLogEntry.fromJson(Map<String, dynamic> json) {
    final type = CareLogType.fromName(json['type'] as String?);
    final rawTime = json['timestamp'] as String?;
    return CareLogEntry(
      id: (json['id'] as String?) ??
          'log_${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      timestamp: DateTime.tryParse(rawTime ?? '') ?? DateTime.now(),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      amountLabel: json['amountLabel'] as String?,
      appetiteLevel: json['appetiteLevel'] != null
          ? AppetiteLevel.fromName(json['appetiteLevel'] as String?)
          : null,
      litterStatus: json['litterStatus'] != null
          ? LitterStatus.fromName(json['litterStatus'] as String?)
          : null,
      note: (json['note'] as String?) ?? '',
    );
  }
}
