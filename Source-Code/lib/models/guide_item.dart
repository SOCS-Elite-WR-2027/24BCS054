enum GuideCategory {
  bodyLanguage('Body Language'),
  meow('Meow Decoder'),
  litter('Litter Habits');

  const GuideCategory(this.label);
  final String label;
}

enum GuideSeverity {
  normal('Normal'),
  watch('Watch'),
  urgent('Urgent');

  const GuideSeverity(this.label);
  final String label;
}

class GuideItem {
  const GuideItem({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.signalCue,
    required this.moodOrMeaning,
    required this.recommendedAction,
    required this.severity,
    required this.tags,
    this.vetFlag,
  });

  final String id;
  final GuideCategory category;
  final String title;
  final String summary;
  final String signalCue;
  final String moodOrMeaning;
  final String recommendedAction;
  final String? vetFlag;
  final GuideSeverity severity;
  final List<String> tags;

  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    return title.toLowerCase().contains(query) ||
        summary.toLowerCase().contains(query) ||
        signalCue.toLowerCase().contains(query) ||
        moodOrMeaning.toLowerCase().contains(query) ||
        tags.any((tag) => tag.toLowerCase().contains(query));
  }
}
