import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../models/transaction_item.dart';
import '../providers/budget_provider.dart';
import '../theme/theme.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';
import '../widgets/balance_card.dart';

/// Primary BudgetFlow dashboard showing balance, Daily Safe-to-Spend,
/// quick actions, and recent student activity.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    this.onNavigateToAdd,
    this.onNavigateToTrack,
    super.key,
  });

  final VoidCallback? onNavigateToAdd;
  final VoidCallback? onNavigateToTrack;

  static const List<String> _weekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final now = DateTime.now();

    final weekday = _weekdays[now.weekday - 1];
    final dateLabel =
        '$weekday, ${BudgetDateUtils.formatShortDate(now, includeYear: true)}';
    final totalCash = provider.totalCashPaise;
    final daysLeft = provider.remainingCycleDays(now: now);
    final safePerDay = provider.dailySafeToSpendPaise(now: now);

    final recent = provider.transactions.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final previewItems = recent.take(3).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.md,
            AppSpacing.pagePadding,
            AppSpacing.xxl,
          ),
          children: [
            _DashboardHeader(
              dateLabel: dateLabel,
              isDark: theme.brightness == Brightness.dark,
              onToggleTheme: () => provider.setThemeMode(
                theme.brightness == Brightness.dark
                    ? ThemeMode.light
                    : ThemeMode.dark,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            BalanceCard(
              totalCashPaise: totalCash,
              receivedPaise: provider.totalReceivedPaise,
              spentPaise: provider.totalSpentPaise,
              stashedPaise: provider.totalStashedPaise,
            ),
            const SizedBox(height: AppSpacing.md),
            _DailySafeToSpendCard(
              safePerDayPaise: safePerDay,
              totalCashPaise: totalCash,
              daysLeft: daysLeft,
              cycleEndDate: provider.cycleEndDate,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Quick Actions', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.remove_circle_outline_rounded,
                    label: 'Add Spent',
                    accentColor: colors.danger,
                    containerColor: colors.dangerContainer,
                    onTap: () {
                      provider.setPendingEntryType(TransactionType.spent);
                      onNavigateToAdd?.call();
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.add_circle_outline_rounded,
                    label: 'Add Received',
                    accentColor: colors.success,
                    containerColor: colors.successContainer,
                    onTap: () {
                      provider.setPendingEntryType(TransactionType.received);
                      onNavigateToAdd?.call();
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.group_outlined,
                    label: 'Split Bill',
                    accentColor: colors.stashAccent,
                    containerColor: colors.stashContainer,
                    onTap: () => Navigator.of(context)
                        .pushNamed(BudgetFlowApp.splitBillRoute),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Text('Recent Activity', style: theme.textTheme.titleMedium),
                const Spacer(),
                if (previewItems.isNotEmpty && onNavigateToTrack != null)
                  TextButton(
                    onPressed: onNavigateToTrack,
                    child: const Text('See all'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (previewItems.isEmpty)
              _EmptyActivityCard(
                onLoadSample: () => provider.loadSampleData(now: now),
                onAddFirst: () {
                  provider.setPendingEntryType(TransactionType.received);
                  onNavigateToAdd?.call();
                },
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < previewItems.length; i++) ...[
                      if (i > 0) const Divider(indent: 64),
                      _RecentTransactionRow(
                        item: previewItems[i],
                        referenceDate: now,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.dateLabel,
    required this.isDark,
    required this.onToggleTheme,
  });

  final String dateLabel;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BudgetFlow',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 13,
                    color: colors.mutedText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Hey there · $dateLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.mutedText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton.outlined(
          tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
          onPressed: onToggleTheme,
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            size: 20,
          ),
        ),
      ],
    );
  }
}

class _DailySafeToSpendCard extends StatelessWidget {
  const _DailySafeToSpendCard({
    required this.safePerDayPaise,
    required this.totalCashPaise,
    required this.daysLeft,
    required this.cycleEndDate,
  });

  final int safePerDayPaise;
  final int totalCashPaise;
  final int daysLeft;
  final DateTime cycleEndDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;

    final String statusLabel;
    final Color statusColor;
    final Color statusContainer;
    final IconData statusIcon;

    if (totalCashPaise <= 0) {
      statusLabel = 'Add pocket money';
      statusColor = colors.warning;
      statusContainer = colors.warningContainer;
      statusIcon = Icons.info_outline_rounded;
    } else if (safePerDayPaise < 10000) {
      statusLabel = 'Tight budget';
      statusColor = colors.danger;
      statusContainer = colors.dangerContainer;
      statusIcon = Icons.warning_amber_rounded;
    } else if (safePerDayPaise < 25000) {
      statusLabel = 'Pace steadily';
      statusColor = colors.warning;
      statusContainer = colors.warningContainer;
      statusIcon = Icons.trending_flat_rounded;
    } else {
      statusLabel = 'On track';
      statusColor = colors.success;
      statusContainer = colors.successContainer;
      statusIcon = Icons.check_circle_outline_rounded;
    }

    final cycleLabel = BudgetDateUtils.formatShortDate(cycleEndDate);
    final dayWord = daysLeft == 1 ? 'day' : 'days';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: statusContainer,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 20),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Safe-to-Spend',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '$daysLeft $dayWord left · ends $cycleLabel',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs + 1,
                  ),
                  decoration: BoxDecoration(
                    color: statusContainer,
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    statusLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  CurrencyUtils.formatINR(safePerDayPaise),
                  style: BudgetFlowTheme.currencyStyle(
                    theme.textTheme.headlineLarge?.copyWith(
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs + 2),
                Text(
                  '/ day',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.mutedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              totalCashPaise <= 0
                  ? 'Record your allowance or pocket money to unlock your daily guide.'
                  : 'Calculated evenly across $daysLeft remaining $dayWord of this budget cycle.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.containerColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final Color containerColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;

    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.card,
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: containerColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyActivityCard extends StatelessWidget {
  const _EmptyActivityCard({
    required this.onLoadSample,
    required this.onAddFirst,
  });

  final VoidCallback onLoadSample;
  final VoidCallback onAddFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.cardMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                color: colors.mutedText,
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No entries yet',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Add pocket money or daily spending offline — everything stays on your device.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: onAddFirst,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add First Entry'),
                ),
                OutlinedButton.icon(
                  onPressed: onLoadSample,
                  icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                  label: const Text('Preview Demo Data'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentTransactionRow extends StatelessWidget {
  const _RecentTransactionRow({
    required this.item,
    required this.referenceDate,
  });

  final TransactionItem item;
  final DateTime referenceDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final isInflow = item.type.isInflow;
    final accent = isInflow ? colors.success : colors.danger;
    final container = isInflow ? colors.successContainer : colors.dangerContainer;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: container,
          borderRadius: AppRadii.input,
        ),
        child: Icon(
          isInflow
              ? Icons.south_west_rounded
              : Icons.north_east_rounded,
          color: accent,
          size: 18,
        ),
      ),
      title: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${item.category} · ${BudgetDateUtils.friendlyDayLabel(item.date, reference: referenceDate)}',
        style: theme.textTheme.bodySmall,
      ),
      trailing: Text(
        CurrencyUtils.formatINR(item.signedAmountPaise, showPlusSign: true),
        style: BudgetFlowTheme.currencyStyle(
          theme.textTheme.titleMedium?.copyWith(
            color: accent,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
