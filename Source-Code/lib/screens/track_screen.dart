import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../models/transaction_item.dart';
import '../providers/budget_provider.dart';
import '../theme/theme.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';
import 'add_entry_screen.dart';

enum _TrackTypeFilter { all, spent, received }

/// Grouped transaction history screen with search bar, type/category filter
/// chips, colour indicators, and Spent vs Received summary bar.
class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  static const List<String> _defaultCategories = <String>[
    'Food',
    'Travel',
    'Hostel',
    'Books',
    'Allowance',
    'Freelance',
  ];

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _TrackTypeFilter _typeFilter = _TrackTypeFilter.all;
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _query.trim().isNotEmpty ||
      _typeFilter != _TrackTypeFilter.all ||
      _selectedCategory != null;

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _query = '';
      _typeFilter = _TrackTypeFilter.all;
      _selectedCategory = null;
    });
  }

  List<String> _availableCategories(List<TransactionItem> all) {
    final seen = <String>{..._defaultCategories};
    for (final tx in all) {
      if (tx.category.trim().isNotEmpty) {
        seen.add(tx.category.trim());
      }
    }
    return seen.toList();
  }

  List<TransactionItem> _applyFilters(List<TransactionItem> all) {
    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = all.where((tx) {
      if (_typeFilter == _TrackTypeFilter.spent && tx.type.isInflow) {
        return false;
      }
      if (_typeFilter == _TrackTypeFilter.received && !tx.type.isInflow) {
        return false;
      }
      if (_selectedCategory != null &&
          tx.category.toLowerCase() != _selectedCategory!.toLowerCase()) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final inTitle = tx.title.toLowerCase().contains(normalizedQuery);
        final inCategory = tx.category.toLowerCase().contains(normalizedQuery);
        final inNotes = tx.notes.toLowerCase().contains(normalizedQuery);
        if (!inTitle && !inCategory && !inNotes) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final now = DateTime.now();
    final today = BudgetDateUtils.startOfDay(now);
    final yesterday = today.subtract(const Duration(days: 1));

    final allItems = provider.transactions;
    final categories = _availableCategories(allItems);
    final visibleItems = _applyFilters(allItems);

    var visibleReceivedPaise = 0;
    var visibleSpentPaise = 0;
    final todayItems = <TransactionItem>[];
    final yesterdayItems = <TransactionItem>[];
    final earlierItems = <TransactionItem>[];

    for (final tx in visibleItems) {
      if (tx.type.isInflow) {
        visibleReceivedPaise += tx.amountPaise;
      } else {
        visibleSpentPaise += tx.amountPaise;
      }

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
              receivedPaise: visibleReceivedPaise,
              spentPaise: visibleSpentPaise,
              isFiltered: _hasActiveFilters,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search title, category, or notes',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _typeFilter == _TrackTypeFilter.all,
                    onSelected: (_) =>
                        setState(() => _typeFilter = _TrackTypeFilter.all),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: const Text('Spent'),
                    selected: _typeFilter == _TrackTypeFilter.spent,
                    selectedColor: colors.dangerContainer,
                    onSelected: (_) =>
                        setState(() => _typeFilter = _TrackTypeFilter.spent),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: const Text('Received'),
                    selected: _typeFilter == _TrackTypeFilter.received,
                    selectedColor: colors.successContainer,
                    onSelected: (_) =>
                        setState(() => _typeFilter = _TrackTypeFilter.received),
                  ),
                  Container(
                    width: 1,
                    height: 22,
                    color: colors.border,
                    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  ),
                  for (final category in categories) ...[
                    FilterChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (selected) => setState(
                        () => _selectedCategory = selected ? category : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              ),
            ),
            if (_hasActiveFilters) ...[
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Text(
                    'Showing ${visibleItems.length} of ${allItems.length} entries',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.mutedText,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('Clear filters'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            if (allItems.isEmpty)
              _EmptyTrackState(
                onLoadSample: () => provider.loadSampleData(now: now),
              )
            else if (visibleItems.isEmpty)
              _NoMatchesState(onClearFilters: _clearFilters)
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
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Center(
                  child: Text(
                    '${visibleItems.length} ${visibleItems.length == 1 ? 'entry' : 'entries'} shown · saved offline',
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
    required this.isFiltered,
  });

  final int receivedPaise;
  final int spentPaise;
  final bool isFiltered;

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
                  isFiltered ? 'Filtered Summary' : 'Spent vs Received',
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

  Future<bool> _confirmDelete(BuildContext context) async {
    final colors = context.budgetColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete entry?'),
        content: Text(
          'Remove "${item.title}" (${CurrencyUtils.formatINR(item.amountPaise)}) from your history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  void _deleteWithUndo(BuildContext context) {
    final provider = context.read<BudgetProvider>();
    final removed = provider.deleteTransaction(item.id);
    if (removed == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${removed.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => provider.addTransaction(removed),
          ),
        ),
      );
  }

  void _openEdit(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<TransactionItem>(
        builder: (_) => AddEntryScreen(initialItem: item),
      ),
    );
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

    return Dismissible(
      key: ValueKey<String>('tx_${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.xl),
        color: colors.dangerContainer,
        child: Icon(Icons.delete_outline_rounded, color: colors.danger),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) => _deleteWithUndo(context),
      child: InkWell(
        onTap: () => _openEdit(context),
        child: Padding(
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
                CurrencyUtils.formatINR(
                  item.signedAmountPaise,
                  showPlusSign: true,
                ),
                style: BudgetFlowTheme.currencyStyle(
                  theme.textTheme.titleMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Delete entry',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: colors.mutedText,
                ),
                onPressed: () async {
                  final ok = await _confirmDelete(context);
                  if (ok && context.mounted) {
                    _deleteWithUndo(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoMatchesState extends StatelessWidget {
  const _NoMatchesState({required this.onClearFilters});

  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: [
            Icon(Icons.search_off_rounded, size: 36, color: colors.mutedText),
            const SizedBox(height: AppSpacing.sm),
            Text('No matching entries', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Try a different keyword or reset the active filters.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: onClearFilters,
              child: const Text('Clear filters'),
            ),
          ],
        ),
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
