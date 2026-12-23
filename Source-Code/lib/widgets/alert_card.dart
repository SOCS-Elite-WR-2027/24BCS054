import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/wellness_alert.dart';

class AlertSeverityPalette {
  const AlertSeverityPalette({
    required this.foreground,
    required this.background,
    required this.icon,
  });

  final Color foreground;
  final Color background;
  final IconData icon;

  static AlertSeverityPalette of(BuildContext context, AlertSeverity severity) {
    final status = context.statusColors;
    final colors = Theme.of(context).colorScheme;
    return switch (severity) {
      AlertSeverity.urgent => AlertSeverityPalette(
          foreground: status.urgent,
          background: status.urgentContainer,
          icon: Icons.local_hospital_outlined,
        ),
      AlertSeverity.watch => AlertSeverityPalette(
          foreground: status.watch,
          background: status.watchContainer,
          icon: Icons.visibility_outlined,
        ),
      AlertSeverity.info => AlertSeverityPalette(
          foreground: colors.primary,
          background: colors.primaryContainer,
          icon: Icons.lightbulb_outline_rounded,
        ),
    };
  }
}

class AlertCard extends StatelessWidget {
  const AlertCard({
    super.key,
    required this.alert,
    required this.onToggleAcknowledge,
  });

  final WellnessAlert alert;
  final VoidCallback onToggleAcknowledge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = AlertSeverityPalette.of(context, alert.severity);

    return Opacity(
      opacity: alert.acknowledged ? 0.72 : 1.0,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(palette.icon, size: 14, color: palette.foreground),
                        const SizedBox(width: 4),
                        Text(
                          alert.severity.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.foreground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    alert.metricType.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (alert.acknowledged)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Reviewed',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                alert.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                alert.explanation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              if (alert.baselineLabel != null &&
                  alert.recentLabel != null) ...<Widget>[
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _MetricPill(
                        label: 'Baseline',
                        value: alert.baselineLabel!,
                        background:
                            colors.surfaceContainerHighest.withAlpha(110),
                        foreground: colors.onSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetricPill(
                        label: 'Recent',
                        value: alert.recentLabel!,
                        background: palette.background,
                        foreground: palette.foreground,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withAlpha(75),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Suggested next step',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      alert.recommendedStep,
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onToggleAcknowledge,
                  icon: Icon(
                    alert.acknowledged
                        ? Icons.undo_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 18,
                  ),
                  label: Text(
                    alert.acknowledged ? 'Move back to active' : 'Mark reviewed',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
  });

  final String label;
  final String value;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
