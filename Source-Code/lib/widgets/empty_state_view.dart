import 'package:flutter/material.dart';

/// Cohesive reusable empty-state view matching CatChat's Material 3 theme.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          padding: EdgeInsets.all(compact ? 12 : 16),
          decoration: BoxDecoration(
            color: colors.primaryContainer.withAlpha(140),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: compact ? 28 : 34,
            color: colors.primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: (compact
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.titleMedium)
              ?.copyWith(fontWeight: FontWeight.w800),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        if (actionLabel != null && onAction != null) ...<Widget>[
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onAction,
            icon: Icon(actionIcon ?? Icons.refresh_rounded, size: 18),
            label: Text(actionLabel!),
          ),
        ],
      ],
    );

    if (compact) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: content,
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: content,
        ),
      ),
    );
  }
}
