import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/currency_utils.dart';

/// Prominent hero card showing Total Cash Available (₹) and cash-flow summary pills.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    required this.totalCashPaise,
    this.receivedPaise = 0,
    this.spentPaise = 0,
    this.stashedPaise = 0,
    super.key,
  });

  final int totalCashPaise;
  final int receivedPaise;
  final int spentPaise;
  final int stashedPaise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final isDark = theme.brightness == Brightness.dark;

    final startColor = isDark
        ? const Color(0xFF0F4C46)
        : const Color(0xFF0F766E);
    final endColor = isDark
        ? const Color(0xFF0B3542)
        : const Color(0xFF0E7490);

    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadii.heroCard,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[startColor, endColor],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.primary.withValues(alpha: isDark ? 0.18 : 0.24),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: AppRadii.input,
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  'Total Cash Available',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    'INR · Offline',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                CurrencyUtils.formatINR(totalCashPaise),
                maxLines: 1,
                style: BudgetFlowTheme.currencyStyle(
                  theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: _HeroStatPill(
                    icon: Icons.arrow_downward_rounded,
                    label: 'Received',
                    value: CurrencyUtils.formatINR(receivedPaise),
                    iconColor: const Color(0xFF86EFAC),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _HeroStatPill(
                    icon: Icons.arrow_upward_rounded,
                    label: 'Spent',
                    value: CurrencyUtils.formatINR(spentPaise),
                    iconColor: const Color(0xFFFDA4AF),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _HeroStatPill(
                    icon: Icons.savings_rounded,
                    label: 'Stashed',
                    value: CurrencyUtils.formatINR(stashedPaise),
                    iconColor: const Color(0xFF67E8F9),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  const _HeroStatPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: AppRadii.input,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: iconColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: BudgetFlowTheme.currencyStyle(
              theme.textTheme.labelLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
