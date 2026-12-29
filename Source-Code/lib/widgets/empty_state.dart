import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Shared, gently animated empty state card for BudgetFlow screens.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    required this.icon,
    required this.title,
    required this.message,
    this.iconColor,
    this.iconContainerColor,
    this.primaryLabel,
    this.primaryIcon,
    this.onPrimary,
    this.secondaryLabel,
    this.secondaryIcon,
    this.onSecondary,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color? iconColor;
  final Color? iconContainerColor;
  final String? primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final IconData? secondaryIcon;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final fg = iconColor ?? colors.mutedText;
    final bg = iconContainerColor ?? colors.cardMuted;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.94, end: 1.0),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (_, scale, child) => Transform.scale(
        scale: scale,
        child: child,
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 30, color: fg),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              if (onPrimary != null || onSecondary != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    if (onPrimary != null && primaryLabel != null)
                      FilledButton.icon(
                        onPressed: onPrimary,
                        icon: Icon(primaryIcon ?? Icons.add_rounded, size: 18),
                        label: Text(primaryLabel!),
                      ),
                    if (onSecondary != null && secondaryLabel != null)
                      OutlinedButton.icon(
                        onPressed: onSecondary,
                        icon: Icon(
                          secondaryIcon ?? Icons.auto_awesome_outlined,
                          size: 18,
                        ),
                        label: Text(secondaryLabel!),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
