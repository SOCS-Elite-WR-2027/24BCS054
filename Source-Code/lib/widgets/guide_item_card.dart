import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/guide_item.dart';

class GuideSeverityStyle {
  const GuideSeverityStyle({
    required this.foreground,
    required this.background,
    required this.icon,
  });

  final Color foreground;
  final Color background;
  final IconData icon;

  static GuideSeverityStyle of(BuildContext context, GuideSeverity severity) {
    final status = context.statusColors;
    return switch (severity) {
      GuideSeverity.normal => GuideSeverityStyle(
          foreground: status.normal,
          background: status.normalContainer,
          icon: Icons.check_circle_outline_rounded,
        ),
      GuideSeverity.watch => GuideSeverityStyle(
          foreground: status.watch,
          background: status.watchContainer,
          icon: Icons.visibility_outlined,
        ),
      GuideSeverity.urgent => GuideSeverityStyle(
          foreground: status.urgent,
          background: status.urgentContainer,
          icon: Icons.warning_amber_rounded,
        ),
    };
  }
}

IconData guideCategoryIcon(GuideCategory category) {
  return switch (category) {
    GuideCategory.bodyLanguage => Icons.pets_rounded,
    GuideCategory.meow => Icons.record_voice_over_rounded,
    GuideCategory.litter => Icons.cleaning_services_rounded,
  };
}

class GuideItemCard extends StatelessWidget {
  const GuideItemCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  final GuideItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final severityStyle = GuideSeverityStyle.of(context, item.severity);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: severityStyle.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  guideCategoryIcon(item.category),
                  size: 22,
                  color: severityStyle.foreground,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            item.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: severityStyle.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                severityStyle.icon,
                                size: 13,
                                color: severityStyle.foreground,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                item.severity.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: severityStyle.foreground,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.summary,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: item.tags.take(3).map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest.withAlpha(110),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '#$tag',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
