import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/care_log_entry.dart';

IconData careLogTypeIcon(CareLogType type) {
  return switch (type) {
    CareLogType.play => Icons.sports_tennis_rounded,
    CareLogType.feeding => Icons.restaurant_rounded,
    CareLogType.litter => Icons.cleaning_services_rounded,
  };
}

class LogEntryCard extends StatelessWidget {
  const LogEntryCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final CareLogEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;

    final (Color iconColor, Color iconBg) = switch (entry.type) {
      CareLogType.play => (status.accent, status.accentContainer),
      CareLogType.feeding => (status.normal, status.normalContainer),
      CareLogType.litter => (colors.primary, colors.primaryContainer),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 68,
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              AppDateUtils.formatTime(entry.timestamp),
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          children: <Widget>[
            const SizedBox(height: 18),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: entry.hasUrgentFlag
                    ? status.urgent
                    : (entry.hasWatchFlag ? status.watch : iconColor),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 2,
              height: 52,
              color: colors.outlineVariant.withAlpha(110),
            ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          careLogTypeIcon(entry.type),
                          size: 19,
                          color: iconColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              entry.headline,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (entry.hasUrgentFlag || entry.hasWatchFlag) ...<Widget>[
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: entry.hasUrgentFlag
                                      ? status.urgentContainer
                                      : status.watchContainer,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  entry.hasUrgentFlag
                                      ? 'Urgent — monitor closely'
                                      : 'Watch pattern',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: entry.hasUrgentFlag
                                        ? status.urgent
                                        : status.watch,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                            if (entry.note.trim().isNotEmpty) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                entry.note.trim(),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.35,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete entry',
                        onPressed: onDelete,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
