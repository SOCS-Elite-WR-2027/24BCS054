import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../models/transaction_item.dart';
import '../providers/budget_provider.dart';
import '../theme/theme.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';

/// Grouped transaction history screen showing Today, Yesterday, and Earlier
/// entries with category badges, colour indicators, and Spent vs Received summary.
class TrackScreen extends StatelessWidget {
  const TrackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final now = DateTime.now();
    final today = BudgetDateUtils.startOfDay(now);
    final yesterday = today.subtract(const Duration(days: 1));

    final sorted = provider.transactions.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final todayItems = <TransactionItem>[];
    final yesterdayItems = <TransactionItem>[];
    final earlierItems = <TransactionItem>[];

    for (final tx in sorted) {
      final txDay = BudgetDateUtils.startOfDay(tx.date);
      if (txDay == today) {
        todayItems.add(tx);
      } else if (txDay == yesterday) {
        yesterdayItems.add(tx);
      } else {
        earlierItems.add(tx);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Track'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: TextButton.icon(
              onPressed: () => Navigator.of(context)
                  .pushNamed(BudgetFlowApp.splitBillRoute),
              icon: const Icon(Icons.group_outlined, size: 18),
              label: const Text('Split Bill'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.sm,
            AppSpacing.pagePadding,
            AppSpacing.xxl,
          ),
          children: [
            _SummaryBar(
              receivedPaise: provider.totalReceivedPaise,
              spentPaise: provider.totalSpentPaise,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (sorted.isEmpty)
              _EmptyTrackState(
                onLoadSample: () => provider.loadSampleData(now: now),
              )
            else ...[
              if (todayItems.isNotEmpty)
                _TransactionGroupSection(
                  label: 'Today',
                  items: todayItems,
                  referenceDate: now,
                  showDateInSubtitle: false,
                ),
              if (yesterdayItems.isNotEmpty)
                _TransactionGroupSection(
                  label: 'Yesterday',
                  items: yesterdayItems,
                  referenceDate: now,
                  showDateInSubtitle: false,
                ),
              if (earlierItems.isNotEmpty)
                _TransactionGroupSection(
                  label: 'Earlier',
                  items: earlierItems,
                  referenceDate: now,
                  showDateInSubtitle: true,
                ),
              if (sorted.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Center(
                    child: Text(
                      '${sorted.length} ${sorted.length == 1 ? 'entry' : 'entries'} saved offline',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.mutedText,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({
    required this.receivedPaise,
    required this.spentPaise,
  });

  final int receivedPaise;
  final int spentPaise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final totalVolume = receivedPaise + spentPaise;
    final receivedRatio =
        totalVolume <= 0 ? 0.5 : (receivedPaise / totalVolume).clamp(0.0, 1.0);
    final netPaise = receivedPaise - spentPaise;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Spent vs Received',
                  style: theme.textTheme.titleMedium,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: netPaise >= 0
                        ? colors.successContainer
                        : colors.dangerContainer,
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    'Net ${CurrencyUtils.formatINR(netPaise, showPlusSign: true)}',
                    style: BudgetFlowTheme.currencyStyle(
                      theme.textTheme.labelMedium?.copyWith(
                        color: netPaise >= 0 ? colors.success : colors.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _SummaryMetric(
                    label: 'Received',
                    amountPaise: receivedPaise,
                    color: colors.success,
                    icon: Icons.south_west_rounded,
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: colors.border,
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                ),
                Expanded(
                  child: _SummaryMetric(
                    label: 'Spent',
                    amountPaise: spentPaise,
                    color: colors.danger,
                    icon: Icons.north_east_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: AppRadii.chip,
              child: SizedBox(
                height: 8,
                child: Row(
                  children: [
                    if (totalVolume <= 0)
                      Expanded(child: ColoredBox(color: colors.cardMuted))
                    else ...[
                      if (receivedRatio > 0)
                        Expanded(
                          flex: (receivedRatio * 1000).round().clamp(1, 1000),
                          child: ColoredBox(color: colors.success),
                        ),
                      if (receivedRatio < 1)
                        Expanded(
                          flex: ((1 - receivedRatio) * 1000)
                              .round()
                              .clamp(1, 1000),
                          child: ColoredBox(color: colors.danger),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.amountPaise,
    required this.color,
    required this.icon,
  });

  final String label;
  final int amountPaise;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.mutedText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          CurrencyUtils.formatINR(amountPaise),
          style: BudgetFlowTheme.currencyStyle(
            theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _TransactionGroupSection extends StatelessWidget {
  const _TransactionGroupSection({
    required this.label,
    required this.items,
    required this.referenceDate,
    required this.showDateInSubtitle,
  });

  final String label;
  final List<TransactionItem> items;
  final DateTime referenceDate;
  final bool showDateInSubtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    var netPaise = 0;
    for (final tx in items) {
      netPaise += tx.signedAmountPaise;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              children: [
                Text(label, style: theme.textTheme.titleMedium),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '(${items.length})',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.mutedText,
                  ),
                ),
                const Spacer(),
                Text(
                  CurrencyUtils.formatINR(netPaise, showPlusSign: true),
                  style: BudgetFlowTheme.currencyStyle(
                    theme.textTheme.labelMedium?.copyWith(
                      color: netPaise >= 0 ? colors.success : colors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const Divider(indent: 68),
                  _TransactionRow(
                    item: items[i],
                    referenceDate: referenceDate,
                    showDateInSubtitle: showDateInSubtitle,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.item,
    required this.referenceDate,
    required this.showDateInSubtitle,
  });

  final TransactionItem item;
  final DateTime referenceDate;
  final bool showDateInSubtitle;

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant_rounded;
      case 'travel':
        return Icons.directions_bus_rounded;
      case 'hostel':
        return Icons.bed_rounded;
      case 'books':
      case 'study':
        return Icons.menu_book_rounded;
      case 'allowance':
        return Icons.account_balance_wallet_rounded;
      case 'freelance':
        return Icons.work_outline_rounded;
      case 'stash':
      case 'savings':
        return Icons.savings_rounded;
      case 'split':
      case 'iou':
        return Icons.group_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final isInflow = item.type.isInflow;
    final accent = isInflow ? colors.success : colors.danger;
    final container = isInflow ? colors.successContainer : colors.dangerContainer;
    final dateText = showDateInSubtitle
        ? BudgetDateUtils.formatShortDate(
            item.date,
            includeYear: item.date.year != referenceDate.year,
          )
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: container,
              borderRadius: AppRadii.input,
            ),
            child: Icon(
              _categoryIcon(item.category),
              color: accent,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.cardMuted,
                        borderRadius: AppRadii.chip,
                      ),
                      child: Text(
                        item.category,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.text,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    if (dateText != null)
                      Text(
                        dateText,
                        style: theme.textTheme.bodySmall,
                      ),
                    if (item.notes.isNotEmpty)
                      Text(
                        item.notes,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.mutedText,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            CurrencyUtils.formatINR(item.signedAmountPaise, showPlusSign: true),
            style: BudgetFlowTheme.currencyStyle(
              theme.textTheme.titleMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTrackState extends StatelessWidget {
  const _EmptyTrackState({required this.onLoadSample});

  final VoidCallback onLoadSample;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: colors.cardMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                color: colors.mutedText,
                size: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No transactions recorded yet.',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Add a Spent or Received entry using the keypad, or preview sample student entries.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              onPressed: onLoadSample,
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: const Text('Load Demo Data'),
            ),
          ],
        ),
      ),
    );
  }
}
