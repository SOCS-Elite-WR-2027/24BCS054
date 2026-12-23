enum EnrichmentCategory {
  foodPuzzle('Food Puzzles'),
  chaseToy('Chase Toys'),
  climbingHiding('Climbing & Hiding'),
  sensory('Sensory');

  const EnrichmentCategory(this.label);
  final String label;
}

enum EnrichmentDifficulty {
  easy('Easy'),
  medium('Medium');

  const EnrichmentDifficulty(this.label);
  final String label;
}

enum EnrichmentEnergy {
  calm('Calm'),
  moderate('Moderate'),
  high('Active');

  const EnrichmentEnergy(this.label);
  final String label;
}

class EnrichmentIdeaState {
  const EnrichmentIdeaState({
    this.isFavorite = false,
    this.timesCompleted = 0,
  });

  final bool isFavorite;
  final int timesCompleted;

  EnrichmentIdeaState copyWith({
    bool? isFavorite,
    int? timesCompleted,
  }) {
    return EnrichmentIdeaState(
      isFavorite: isFavorite ?? this.isFavorite,
      timesCompleted: timesCompleted ?? this.timesCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'isFavorite': isFavorite,
      'timesCompleted': timesCompleted,
    };
  }

  factory EnrichmentIdeaState.fromJson(Map<String, dynamic> json) {
    return EnrichmentIdeaState(
      isFavorite: (json['isFavorite'] as bool?) ?? false,
      timesCompleted: (json['timesCompleted'] as num?)?.toInt() ?? 0,
    );
  }
}

class EnrichmentIdea {
  const EnrichmentIdea({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.difficulty,
    required this.energyLevel,
    required this.durationMinutes,
    required this.materials,
    required this.steps,
    required this.safetyTip,
  });

  final String id;
  final String title;
  final String summary;
  final EnrichmentCategory category;
  final EnrichmentDifficulty difficulty;
  final EnrichmentEnergy energyLevel;
  final int durationMinutes;
  final List<String> materials;
  final List<String> steps;
  final String safetyTip;

  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    return title.toLowerCase().contains(query) ||
        summary.toLowerCase().contains(query) ||
        category.label.toLowerCase().contains(query) ||
        materials.any((m) => m.toLowerCase().contains(query));
  }
}
