import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/enrichment_idea.dart';

IconData enrichmentCategoryIcon(EnrichmentCategory category) {
  return switch (category) {
    EnrichmentCategory.foodPuzzle => Icons.extension_outlined,
    EnrichmentCategory.chaseToy => Icons.sports_tennis_rounded,
    EnrichmentCategory.climbingHiding => Icons.cabin_outlined,
    EnrichmentCategory.sensory => Icons.spa_outlined,
  };
}

class EnrichmentCard extends StatelessWidget {
  const EnrichmentCard({
    super.key,
    required this.idea,
    required this.isFavorite,
    required this.timesCompleted,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final EnrichmentIdea idea;
  final bool isFavorite;
  final int timesCompleted;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;

    final (Color iconColor, Color iconBg) = switch (idea.category) {
      EnrichmentCategory.foodPuzzle => (status.normal, status.normalContainer),
      EnrichmentCategory.chaseToy => (status.accent, status.accentContainer),
      EnrichmentCategory.climbingHiding => (
          colors.primary,
          colors.primaryContainer,
        ),
      EnrichmentCategory.sensory => (status.watch, status.watchContainer),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  enrichmentCategoryIcon(idea.category),
                  size: 22,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      idea.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      idea.summary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: <Widget>[
                        _MetaPill(label: idea.category.label),
                        _MetaPill(label: idea.difficulty.label),
                        _MetaPill(label: '${idea.durationMinutes} min'),
                        if (timesCompleted > 0)
                          _MetaPill(
                            label: 'Tried ×$timesCompleted',
                            background: status.normalContainer,
                            foreground: status.normal,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isFavorite ? 'Remove favorite' : 'Add favorite',
                onPressed: onToggleFavorite,
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? status.accent : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    this.background,
    this.foreground,
  });

  final String label;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background ?? colors.surfaceContainerHighest.withAlpha(110),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: foreground ?? colors.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
