import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/stash_goal.dart';
import '../providers/budget_provider.dart';
import '../theme/theme.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_input.dart';

/// Flexible student Savings Stashes (Goals) screen displaying progress bars,
/// saved vs target amounts (₹), and a floating `+` button to create new stashes.
class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  Future<void> _openCreateStashSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _CreateStashSheet(),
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
        onPressed: () => _openCreateStashSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Stash'),
      ),
      body: SafeArea(
        child: ListView(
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
            if (stashes.isEmpty)
              _EmptyStashesCard(
                onCreate: () => _openCreateStashSheet(context),
                onLoadSample: () => provider.loadSampleData(),
              )
            else
              for (final stash in stashes) ...[
                _StashGoalCard(stash: stash),
                const SizedBox(height: AppSpacing.md),
              ],
          ],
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
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                backgroundColor: colors.cardMuted,
                valueColor: AlwaysStoppedAnimation<Color>(colors.stashAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StashGoalCard extends StatelessWidget {
  const _StashGoalCard({required this.stash});

  final StashGoal stash;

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
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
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
                const SizedBox(width: AppSpacing.xs + 2),
                Text(
                  '/ ${CurrencyUtils.formatINR(stash.targetPaise)}',
                  style: BudgetFlowTheme.currencyStyle(
                    theme.textTheme.bodyMedium?.copyWith(
                      color: colors.mutedText,
                    ),
                  ),
                ),
                const Spacer(),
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
              child: LinearProgressIndicator(
                value: stash.progress,
                minHeight: 8,
                backgroundColor: colors.cardMuted,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStashesCard extends StatelessWidget {
  const _EmptyStashesCard({
    required this.onCreate,
    required this.onLoadSample,
  });

  final VoidCallback onCreate;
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
                color: colors.stashContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.savings_outlined,
                color: colors.stashAccent,
                size: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('No savings stashes yet.', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Set aside money for Exam Fees, Weekend Trip, or New Headphones — dip back in anytime.',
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
                  onPressed: onCreate,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Create Stash'),
                ),
                OutlinedButton.icon(
                  onPressed: onLoadSample,
                  icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                  label: const Text('Load Demo Data'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateStashSheet extends StatefulWidget {
  const _CreateStashSheet();

  @override
  State<_CreateStashSheet> createState() => _CreateStashSheetState();
}

class _CreateStashSheetState extends State<_CreateStashSheet> {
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

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final TextEditingController _initialController = TextEditingController();

  String _selectedEmoji = '📚';
  int _selectedColorHex = 0xFF0E7490;
  DateTime? _deadline;
  String? _error;
  bool _isSaving = false;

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
    final targetPaise = CurrencyUtils.parseRupeesToPaise(_targetController.text) ?? 0;
    final initialRaw = _initialController.text.trim();
    final savedPaise = initialRaw.isEmpty
        ? 0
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
      setState(() => _error = 'Enter a valid starting saved amount.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final now = DateTime.now();
    final stash = StashGoal(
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
        SnackBar(content: Text('Created stash "${stash.name}"')),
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
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New Savings Stash', style: theme.textTheme.headlineSmall),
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
                    label: 'Start with (₹)',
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
                decoration: const InputDecoration(
                  labelText: 'Deadline (optional)',
                  prefixIcon: Icon(Icons.event_outlined, size: 18),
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
                label: 'Create Stash',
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
