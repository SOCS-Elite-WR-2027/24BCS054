import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/guide_item.dart';
import 'guide_item_card.dart';

Future<void> showGuideDetailSheet(BuildContext context, GuideItem item) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => GuideDetailSheet(item: item),
  );
}

class GuideDetailSheet extends StatelessWidget {
  const GuideDetailSheet({
    super.key,
    required this.item,
  });

  final GuideItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;
    final severityStyle = GuideSeverityStyle.of(context, item.severity);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                Chip(
                  avatar: Icon(
                    guideCategoryIcon(item.category),
                    size: 16,
                    color: colors.primary,
                  ),
                  label: Text(item.category.label),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  avatar: Icon(
                    severityStyle.icon,
                    size: 16,
                    color: severityStyle.foreground,
                  ),
                  label: Text(
                    item.severity.label,
                    style: TextStyle(
                      color: severityStyle.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  backgroundColor: severityStyle.background,
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              item.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.summary,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            _DetailSection(
              icon: Icons.visibility_outlined,
              iconColor: colors.primary,
              iconBg: colors.primaryContainer,
              title: 'Signal Cue',
              body: item.signalCue,
            ),
            const SizedBox(height: 12),
            _DetailSection(
              icon: Icons.psychology_outlined,
              iconColor: status.accent,
              iconBg: status.accentContainer,
              title: 'What It Means',
              body: item.moodOrMeaning,
            ),
            const SizedBox(height: 12),
            _DetailSection(
              icon: Icons.thumb_up_outlined,
              iconColor: status.normal,
              iconBg: status.normalContainer,
              title: 'What To Do',
              body: item.recommendedAction,
            ),
            if (item.vetFlag != null) ...<Widget>[
              const SizedBox(height: 12),
              Card(
                color: item.severity == GuideSeverity.urgent
                    ? status.urgentContainer
                    : status.watchContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.local_hospital_outlined,
                        color: item.severity == GuideSeverity.urgent
                            ? status.urgent
                            : status.watch,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'When to call a vet',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: item.severity == GuideSeverity.urgent
                                    ? status.urgent
                                    : status.watch,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.vetFlag!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: item.tags
                  .map(
                    (tag) => Chip(
                      label: Text('#$tag'),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            Text(
              AppConstants.vetDisclaimer,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Got it'),
            ),
          ],
        );
      },
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
