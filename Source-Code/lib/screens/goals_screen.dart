import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/stash_goal.dart';
import '../providers/budget_provider.dart';
import '../theme/theme.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_input.dart';
import '../widgets/empty_state.dart';

/// Flexible student Savings Stashes (Goals) screen displaying smooth animated
/// progress bars, saved vs target amounts (₹), deposit/withdraw/edit/delete
/// actions, and a floating `+` button to create new stashes.
class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  Future<void> _openStashFormSheet(
    BuildContext context, {
    StashGoal? existing,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _StashFormSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final stashes = provider.stashes;

    var totalTargetPaise = 0;
    var totalSavedPaise = 0;
    var completedCount = 0;
    for (final stash in stashes) {
      totalTargetPaise += stash.targetPaise;
      totalSavedPaise += stash.savedPaise;
      if (stash.isCompleted) completedCount++;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Goals & Stashes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openStashFormSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Stash'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => provider.loadFromStorage(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.sm,
              AppSpacing.pagePadding,
              96,
            ),
            children: [
              _StashesSummaryCard(
                totalSavedPaise: totalSavedPaise,
                totalTargetPaise: totalTargetPaise,
                stashCount: stashes.length,
                completedCount: completedCount,
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Text('Your Savings Stashes', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Text(
                    '${stashes.length} ${stashes.length == 1 ? 'goal' : 'goals'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.mutedText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: stashes.isEmpty
                    ? EmptyStateCard(
                        key: const ValueKey<String>('goals_empty'),
                        icon: Icons.savings_outlined,
                        iconColor: colors.stashAccent,
                        iconContainerColor: colors.stashContainer,
                        title: 'No savings stashes yet.',
                        message:
                            'Set aside money for Exam Fees, Weekend Trip, or New Headphones — dip back in anytime.',
                        primaryLabel: 'Create Stash',
                        primaryIcon: Icons.add_rounded,
                        onPrimary: () => _openStashFormSheet(context),
                        secondaryLabel: 'Load Demo Data',
                        onSecondary: () => provider.loadSampleData(),
                      )
                    : Column(
                        key: ValueKey<String>('goals_list_${stashes.length}'),
                        children: [
                          for (final stash in stashes) ...[
                            _StashGoalCard(
                              stash: stash,
                              onEdit: () => _openStashFormSheet(
                                context,
                                existing: stash,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StashesSummaryCard extends StatelessWidget {
  const _StashesSummaryCard({
    required this.totalSavedPaise,
    required this.totalTargetPaise,
    required this.stashCount,
    required this.completedCount,
  });

  final int totalSavedPaise;
  final int totalTargetPaise;
  final int stashCount;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final progress = totalTargetPaise <= 0
        ? 0.0
        : (totalSavedPaise / totalTargetPaise).clamp(0.0, 1.0);
    final percent = (progress * 100).round();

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
                    color: colors.stashContainer,
                    borderRadius: AppRadii.input,
                  ),
                  child: Icon(
                    Icons.savings_rounded,
                    color: colors.stashAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Stashed', style: theme.textTheme.titleMedium),
                      Text(
                        stashCount == 0
                            ? 'Create a flexible goal anytime'
                            : '$completedCount of $stashCount goals reached',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.stashContainer,
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    '$percent%',
                    style: BudgetFlowTheme.currencyStyle(
                      theme.textTheme.labelMedium?.copyWith(
                        color: colors.stashAccent,
                        fontWeight: FontWeight.w800,
                      ),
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
                  CurrencyUtils.formatINR(totalSavedPaise),
                  style: BudgetFlowTheme.currencyStyle(
                    theme.textTheme.headlineLarge?.copyWith(
                      color: colors.stashAccent,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'of ${CurrencyUtils.formatINR(totalTargetPaise)}',
                  style: BudgetFlowTheme.currencyStyle(
                    theme.textTheme.bodyMedium?.copyWith(
                      color: colors.mutedText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: AppRadii.chip,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: progress),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                builder: (_, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 9,
                  backgroundColor: colors.cardMuted,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.stashAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StashGoalCard extends StatelessWidget {
  const _StashGoalCard({
    required this.stash,
    required this.onEdit,
  });

  final StashGoal stash;
  final VoidCallback onEdit;

  Future<void> _openAdjustSheet(
    BuildContext context, {
    required bool isDeposit,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _AdjustStashSheet(
        stash: stash,
        isDeposit: isDeposit,
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final provider = context.read<BudgetProvider>();
    final colors = context.budgetColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete stash?'),
        content: Text(
          'Delete "${stash.name}" (${CurrencyUtils.formatINR(stash.savedPaise)} saved)?',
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
    if (confirmed == true) {
      provider.deleteStash(stash.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Deleted "${stash.name}"')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final accent = stash.isCompleted ? colors.success : Color(stash.colorHex);
    final percent = (stash.progress * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: AppRadii.input,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    stash.emoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stash.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      if (stash.deadline != null)
                        Text(
                          'Target by ${BudgetDateUtils.formatShortDate(stash.deadline!, includeYear: true)}',
                          style: theme.textTheme.bodySmall,
                        )
                      else
                        Text(
                          'Flexible stash · withdraw anytime',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: stash.isCompleted
                        ? colors.successContainer
                        : accent.withValues(alpha: 0.14),
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    stash.isCompleted ? 'Goal reached' : '$percent%',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: stash.isCompleted ? colors.success : accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'More actions',
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      _confirmDelete(context);
                    }
                  },
                  itemBuilder: (_) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: AppSpacing.sm),
                          Text('Edit goal'),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 18),
                          SizedBox(width: AppSpacing.sm),
                          Text('Delete stash'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.xs + 2,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        CurrencyUtils.formatINR(stash.savedPaise),
                        style: BudgetFlowTheme.currencyStyle(
                          theme.textTheme.titleLarge?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '/ ${CurrencyUtils.formatINR(stash.targetPaise)}',
                        style: BudgetFlowTheme.currencyStyle(
                          theme.textTheme.bodyMedium?.copyWith(
                            color: colors.mutedText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  stash.isCompleted
                      ? 'Saved in full'
                      : '${CurrencyUtils.formatINR(stash.remainingPaise)} left',
                  style: BudgetFlowTheme.currencyStyle(
                    theme.textTheme.bodySmall?.copyWith(
                      color: stash.isCompleted
                          ? colors.success
                          : colors.mutedText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: AppRadii.chip,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: stash.progress),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                builder: (_, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: colors.cardMuted,
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () =>
                        _openAdjustSheet(context, isDeposit: true),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Money'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: stash.savedPaise > 0
                        ? () => _openAdjustSheet(context, isDeposit: false)
                        : null,
                    icon: const Icon(Icons.remove_rounded, size: 18),
                    label: const Text('Withdraw'),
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

class _AdjustStashSheet extends StatefulWidget {
  const _AdjustStashSheet({
    required this.stash,
    required this.isDeposit,
  });

  final StashGoal stash;
  final bool isDeposit;

  @override
  State<_AdjustStashSheet> createState() => _AdjustStashSheetState();
}

class _AdjustStashSheetState extends State<_AdjustStashSheet> {
  static const List<int> _quickRupees = <int>[100, 250, 500, 1000];
  final TextEditingController _amountController = TextEditingController();
  String? _error;
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _apply() {
    if (_isSaving) return;
    final amountPaise =
        CurrencyUtils.parseRupeesToPaise(_amountController.text) ?? 0;
    if (amountPaise <= 0) {
      setState(() => _error = 'Enter an amount greater than ₹0.');
      return;
    }
    if (!widget.isDeposit && amountPaise > widget.stash.savedPaise) {
      setState(
        () => _error =
            'You only have ${CurrencyUtils.formatINR(widget.stash.savedPaise)} in this stash.',
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final delta = widget.isDeposit ? amountPaise : -amountPaise;
    final ok =
        context.read<BudgetProvider>().adjustStashBalance(widget.stash.id, delta);
    if (!ok) {
      setState(() {
        _isSaving = false;
        _error = 'Could not update this stash. Please retry.';
      });
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            widget.isDeposit
                ? 'Added ${CurrencyUtils.formatINR(amountPaise)} to "${widget.stash.name}"'
                : 'Withdrew ${CurrencyUtils.formatINR(amountPaise)} from "${widget.stash.name}"',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        bottomInset + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isDeposit
                ? 'Add to ${widget.stash.emoji} ${widget.stash.name}'
                : 'Withdraw from ${widget.stash.emoji} ${widget.stash.name}',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Currently saved: ${CurrencyUtils.formatINR(widget.stash.savedPaise)} / ${CurrencyUtils.formatINR(widget.stash.targetPaise)}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final rupees in _quickRupees)
                ActionChip(
                  label: Text('${widget.isDeposit ? '+' : '-'}₹$rupees'),
                  onPressed: () => setState(() {
                    _amountController.text = '$rupees';
                    _error = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextInput(
            label: 'Amount (₹)',
            controller: _amountController,
            hintText: 'e.g., 250',
            prefixText: '₹ ',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() => _error = null),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: widget.isDeposit ? 'Add Money' : 'Withdraw',
              icon: widget.isDeposit
                  ? Icons.add_rounded
                  : Icons.remove_rounded,
              isBusy: _isSaving,
              onPressed: _apply,
            ),
          ),
        ],
      ),
    );
  }
}

class _StashFormSheet extends StatefulWidget {
  const _StashFormSheet({this.existing});

  final StashGoal? existing;

  @override
  State<_StashFormSheet> createState() => _StashFormSheetState();
}

class _StashFormSheetState extends State<_StashFormSheet> {
  static const List<String> _emojis = <String>[
    '📚',
    '🎒',
    '🎧',
    '📝',
    '🛡️',
    '💻',
    '🎉',
    '💰',
  ];

  static const List<int> _accentColors = <int>[
    0xFF0E7490,
    0xFF0F766E,
    0xFF15803D,
    0xFF4338CA,
    0xFFC2410C,
    0xFFBE123C,
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _initialController;

  late String _selectedEmoji;
  late int _selectedColorHex;
  DateTime? _deadline;
  String? _error;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _targetController = TextEditingController(
      text: e != null ? (e.targetPaise / 100).toStringAsFixed(0) : '',
    );
    _initialController = TextEditingController(
      text: e != null ? (e.savedPaise / 100).toStringAsFixed(0) : '',
    );
    _selectedEmoji = e?.emoji ?? '📚';
    _selectedColorHex = e?.colorHex ?? 0xFF0E7490;
    _deadline = e?.deadline;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _initialController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 30)),
      firstDate: BudgetDateUtils.startOfDay(now),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() => _deadline = BudgetDateUtils.startOfDay(picked));
  }

  void _save() {
    if (_isSaving) return;
    final name = _nameController.text.trim();
    final targetPaise =
        CurrencyUtils.parseRupeesToPaise(_targetController.text) ?? 0;
    final initialRaw = _initialController.text.trim();
    final savedPaise = initialRaw.isEmpty
        ? (widget.existing?.savedPaise ?? 0)
        : (CurrencyUtils.parseRupeesToPaise(initialRaw) ?? -1);

    if (name.isEmpty) {
      setState(() => _error = 'Enter a stash name (e.g., Exam Fees).');
      return;
    }
    if (targetPaise <= 0) {
      setState(() => _error = 'Enter a target amount greater than ₹0.');
      return;
    }
    if (savedPaise < 0) {
      setState(() => _error = 'Enter a valid saved amount.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final now = DateTime.now();
    final isEditing = widget.existing != null;
    final stash = isEditing
        ? widget.existing!.copyWith(
            name: name,
            targetPaise: targetPaise,
            savedPaise: savedPaise,
            emoji: _selectedEmoji,
            colorHex: _selectedColorHex,
            deadline: _deadline,
            clearDeadline: _deadline == null,
            updatedAt: now,
          )
        : StashGoal(
            id: 'stash_${now.microsecondsSinceEpoch}',
            name: name,
            targetPaise: targetPaise,
            savedPaise: savedPaise,
            emoji: _selectedEmoji,
            colorHex: _selectedColorHex,
            deadline: _deadline,
            createdAt: now,
            updatedAt: now,
          );

    context.read<BudgetProvider>().saveStash(stash);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Updated "${stash.name}"'
                : 'Created stash "${stash.name}"',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEditing = widget.existing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        bottomInset + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEditing ? 'Edit Savings Stash' : 'New Savings Stash',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextInput(
              label: 'Goal name',
              controller: _nameController,
              hintText: 'e.g., Exam Fees, Weekend Trip',
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppTextInput(
                    label: 'Target (₹)',
                    controller: _targetController,
                    hintText: '2500',
                    prefixText: '₹ ',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextInput(
                    label: isEditing ? 'Saved (₹)' : 'Start with (₹)',
                    controller: _initialController,
                    hintText: '0',
                    prefixText: '₹ ',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Icon', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final emoji in _emojis)
                  ChoiceChip(
                    label: Text(emoji, style: const TextStyle(fontSize: 18)),
                    selected: _selectedEmoji == emoji,
                    onSelected: (_) => setState(() => _selectedEmoji = emoji),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Accent Color', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final hex in _accentColors)
                  InkWell(
                    borderRadius: AppRadii.chip,
                    onTap: () => setState(() => _selectedColorHex = hex),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Color(hex),
                        shape: BoxShape.circle,
                        border: _selectedColorHex == hex
                            ? Border.all(color: colors.text, width: 3)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            InkWell(
              borderRadius: AppRadii.input,
              onTap: _pickDeadline,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Deadline (optional)',
                  prefixIcon: const Icon(Icons.event_outlined, size: 18),
                  suffixIcon: _deadline != null
                      ? IconButton(
                          tooltip: 'Clear deadline',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => setState(() => _deadline = null),
                        )
                      : null,
                ),
                child: Text(
                  _deadline == null
                      ? 'Flexible (no deadline)'
                      : BudgetDateUtils.formatShortDate(
                          _deadline!,
                          includeYear: true,
                        ),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: isEditing ? 'Save Changes' : 'Create Stash',
                icon: Icons.savings_outlined,
                isBusy: _isSaving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
