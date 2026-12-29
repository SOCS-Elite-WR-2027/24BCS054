import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/split_bill.dart';
import '../providers/budget_provider.dart';
import '../theme/theme.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_input.dart';

enum _SplitFilter { all, pending, settled }

/// Shared-expense calculator and IOU tracker screen connected to [BudgetProvider].
class SplitBillScreen extends StatefulWidget {
  const SplitBillScreen({super.key});

  @override
  State<SplitBillScreen> createState() => _SplitBillScreenState();
}

class _SplitBillScreenState extends State<SplitBillScreen> {
  static const int _minParticipants = 2;
  static const int _maxParticipants = 12;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _payerController = TextEditingController();
  final List<TextEditingController> _nameControllers = <TextEditingController>[];

  bool _paidByMe = true;
  bool _isSaving = false;
  bool _showCalculator = true;
  _SplitFilter _filter = _SplitFilter.all;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _nameControllers.addAll(<TextEditingController>[
      TextEditingController(text: 'You'),
      TextEditingController(text: 'Friend 1'),
      TextEditingController(text: 'Friend 2'),
    ]);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _payerController.dispose();
    for (final c in _nameControllers) {
      c.dispose();
    }
    super.dispose();
  }

  int get _participantCount => _nameControllers.length;

  int get _totalPaise =>
      CurrencyUtils.parseRupeesToPaise(_amountController.text) ?? 0;

  List<int> get _sharesPaise =>
      _totalPaise > 0
          ? SplitBill.equalSharesPaise(_totalPaise, _participantCount)
          : List<int>.filled(_participantCount, 0);

  void _changeCount(int delta) {
    final target =
        (_participantCount + delta).clamp(_minParticipants, _maxParticipants);
    if (target == _participantCount) return;

    setState(() {
      if (target > _participantCount) {
        for (var i = _participantCount; i < target; i++) {
          _nameControllers.add(TextEditingController(text: 'Friend $i'));
        }
      } else {
        while (_nameControllers.length > target) {
          _nameControllers.removeLast().dispose();
        }
      }
      _validationError = null;
    });
  }

  void _handleSaveSplit() {
    if (_isSaving) return;
    final totalPaise = _totalPaise;
    if (totalPaise <= 0) {
      setState(
        () => _validationError = 'Enter a total amount greater than ₹0.',
      );
      return;
    }

    final title = _titleController.text.trim();
    final payerName = _paidByMe
        ? 'You'
        : (_payerController.text.trim().isEmpty
            ? 'Friend'
            : _payerController.text.trim());
    final shares = SplitBill.equalSharesPaise(totalPaise, _participantCount);
    final now = DateTime.now();

    final participants = <SplitParticipant>[];
    for (var i = 0; i < _participantCount; i++) {
      final rawName = _nameControllers[i].text.trim();
      final name = rawName.isEmpty ? (i == 0 ? 'You' : 'Friend $i') : rawName;
      final isPayer = _paidByMe
          ? (i == 0 || name.toLowerCase() == 'you')
          : name.toLowerCase() == payerName.toLowerCase();
      participants.add(
        SplitParticipant(
          id: 'p_${now.microsecondsSinceEpoch}_$i',
          name: name,
          sharePaise: shares[i],
          isPayer: isPayer,
          isSettled: isPayer,
          settledAt: isPayer ? now : null,
        ),
      );
    }

    if (!participants.any((p) => p.isPayer) && participants.isNotEmpty) {
      final idx = _paidByMe ? 0 : 1.clamp(0, participants.length - 1);
      participants[idx] = participants[idx].copyWith(
        isPayer: true,
        isSettled: true,
        settledAt: now,
      );
    }

    setState(() {
      _isSaving = true;
      _validationError = null;
    });

    final bill = SplitBill(
      id: 'split_${now.microsecondsSinceEpoch}',
      title: title.isEmpty ? 'Shared Expense' : title,
      totalPaise: totalPaise,
      paidByMe: _paidByMe,
      payerName: payerName,
      splitMode: SplitMode.equal,
      participants: participants,
      date: BudgetDateUtils.startOfDay(now),
    );

    context.read<BudgetProvider>().saveSplitBill(bill);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Saved split "${bill.title}" · ${CurrencyUtils.formatINR(bill.totalPaise)}',
          ),
        ),
      );

    setState(() {
      _isSaving = false;
      _titleController.clear();
      _amountController.clear();
      _payerController.clear();
    });
  }

  List<SplitBill> _filteredSplits(List<SplitBill> all) {
    final items = all.where((b) {
      if (_filter == _SplitFilter.pending) return !b.isFullySettled;
      if (_filter == _SplitFilter.settled) return b.isFullySettled;
      return true;
    }).toList();
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final totalPaise = _totalPaise;
    final shares = _sharesPaise;
    final sumPaise = shares.fold<int>(0, (acc, v) => acc + v);
    final hasRemainder =
        totalPaise > 0 && (totalPaise % _participantCount) != 0;

    final allSplits = provider.splits;
    final visibleSplits = _filteredSplits(allSplits);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Split Bill & IOUs'),
        actions: [
          IconButton(
            tooltip: _showCalculator ? 'Hide calculator' : 'New split bill',
            icon: Icon(
              _showCalculator
                  ? Icons.expand_less_rounded
                  : Icons.add_circle_outline_rounded,
            ),
            onPressed: () =>
                setState(() => _showCalculator = !_showCalculator),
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
            _IouSummaryCard(
              owedToMePaise: provider.owedToMePaise,
              iOwePaise: provider.iOwePaise,
              pendingCount: provider.pendingSplitCount,
              settledCount: provider.settledSplitCount,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Text(
                  'IOU Tracker',
                  style: theme.textTheme.titleMedium,
                ),
                const Spacer(),
                Text(
                  '${allSplits.length} total',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('All (${allSplits.length})'),
                    selected: _filter == _SplitFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _SplitFilter.all),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: Text('Pending (${provider.pendingSplitCount})'),
                    selected: _filter == _SplitFilter.pending,
                    selectedColor: colors.warningContainer,
                    onSelected: (_) =>
                        setState(() => _filter = _SplitFilter.pending),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: Text('Settled (${provider.settledSplitCount})'),
                    selected: _filter == _SplitFilter.settled,
                    selectedColor: colors.successContainer,
                    onSelected: (_) =>
                        setState(() => _filter = _SplitFilter.settled),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (visibleSplits.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      Icon(
                        Icons.group_outlined,
                        size: 30,
                        color: colors.mutedText,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        allSplits.isEmpty
                            ? 'No split bills yet.'
                            : 'No splits match this filter.',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        allSplits.isEmpty
                            ? 'Use the Equal Split Calculator below to log a shared bill and track IOUs.'
                            : 'Switch filter chips to view other split bills.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              )
            else
              for (final bill in visibleSplits) ...[
                _SavedSplitCard(bill: bill),
                const SizedBox(height: AppSpacing.sm + 2),
              ],
            const SizedBox(height: AppSpacing.lg),
            if (_showCalculator)
              Card(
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
                              Icons.calculate_outlined,
                              color: colors.stashAccent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            'Equal Split Calculator',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextInput(
                        label: 'Bill title',
                        controller: _titleController,
                        hintText: 'e.g., Hostel Pizza Night',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextInput(
                        label: 'Total amount (₹)',
                        controller: _amountController,
                        hintText: 'e.g., 750',
                        prefixText: '₹ ',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) =>
                            setState(() => _validationError = null),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Paid by me'),
                        subtitle: Text(
                          _paidByMe
                              ? 'Friends owe you their share'
                              : 'Someone else paid this bill',
                          style: theme.textTheme.bodySmall,
                        ),
                        value: _paidByMe,
                        onChanged: (value) => setState(() => _paidByMe = value),
                      ),
                      if (!_paidByMe) ...[
                        const SizedBox(height: AppSpacing.xs),
                        AppTextInput(
                          label: 'Who paid?',
                          controller: _payerController,
                          hintText: 'e.g., Rohan',
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Text(
                            'Participants',
                            style: theme.textTheme.titleMedium,
                          ),
                          const Spacer(),
                          IconButton.outlined(
                            tooltip: 'Remove participant',
                            onPressed: _participantCount > _minParticipants
                                ? () => _changeCount(-1)
                                : null,
                            icon: const Icon(Icons.remove_rounded, size: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: Text(
                              '$_participantCount',
                              style: BudgetFlowTheme.currencyStyle(
                                theme.textTheme.titleLarge,
                              ),
                            ),
                          ),
                          IconButton.outlined(
                            tooltip: 'Add participant',
                            onPressed: _participantCount < _maxParticipants
                                ? () => _changeCount(1)
                                : null,
                            icon: const Icon(Icons.add_rounded, size: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (var i = 0; i < _participantCount; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _nameControllers[i],
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText:
                                      i == 0 ? 'Person 1 (You)' : 'Friend $i',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Container(
                              constraints: const BoxConstraints(minWidth: 94),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm + 2,
                              ),
                              decoration: BoxDecoration(
                                color: totalPaise > 0
                                    ? colors.stashContainer
                                    : colors.cardMuted,
                                borderRadius: AppRadii.input,
                              ),
                              child: Text(
                                CurrencyUtils.formatINR(
                                  shares[i],
                                  showDecimals: hasRemainder,
                                ),
                                textAlign: TextAlign.right,
                                style: BudgetFlowTheme.currencyStyle(
                                  theme.textTheme.labelLarge?.copyWith(
                                    color: totalPaise > 0
                                        ? colors.stashAccent
                                        : colors.mutedText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_validationError != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _validationError!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (totalPaise > 0) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: colors.successContainer,
                            borderRadius: AppRadii.input,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.verified_outlined,
                                size: 18,
                                color: colors.success,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  hasRemainder
                                      ? 'Exact split verified: ${CurrencyUtils.formatINR(sumPaise, showDecimals: true)} (+₹0.01 remainder adjusted)'
                                      : 'Exact split: ${CurrencyUtils.formatINR(shares.first)} each · total ${CurrencyUtils.formatINR(sumPaise)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: AppButton(
                          label: 'Save Split Bill',
                          icon: Icons.group_add_outlined,
                          isBusy: _isSaving,
                          onPressed: _handleSaveSplit,
                        ),
                      ),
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

class _IouSummaryCard extends StatelessWidget {
  const _IouSummaryCard({
    required this.owedToMePaise,
    required this.iOwePaise,
    required this.pendingCount,
    required this.settledCount,
  });

  final int owedToMePaise;
  final int iOwePaise;
  final int pendingCount;
  final int settledCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('IOU Balance', style: theme.textTheme.titleMedium),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: pendingCount > 0
                        ? colors.warningContainer
                        : colors.successContainer,
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    '$pendingCount pending · $settledCount settled',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: pendingCount > 0 ? colors.warning : colors.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _IouBox(
                    label: 'Owed to Me',
                    amountPaise: owedToMePaise,
                    accent: colors.success,
                    container: colors.successContainer,
                    icon: Icons.south_west_rounded,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _IouBox(
                    label: 'I Owe',
                    amountPaise: iOwePaise,
                    accent: iOwePaise > 0 ? colors.danger : colors.mutedText,
                    container: iOwePaise > 0
                        ? colors.dangerContainer
                        : colors.cardMuted,
                    icon: Icons.north_east_rounded,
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

class _IouBox extends StatelessWidget {
  const _IouBox({
    required this.label,
    required this.amountPaise,
    required this.accent,
    required this.container,
    required this.icon,
  });

  final String label;
  final int amountPaise;
  final Color accent;
  final Color container;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: container,
        borderRadius: AppRadii.input,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accent),
              const SizedBox(width: 4),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyUtils.formatINR(amountPaise),
            style: BudgetFlowTheme.currencyStyle(
              theme.textTheme.headlineSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedSplitCard extends StatelessWidget {
  const _SavedSplitCard({required this.bill});

  final SplitBill bill;

  Future<void> _confirmToggleBill(BuildContext context) async {
    final provider = context.read<BudgetProvider>();
    final markSettled = !bill.isFullySettled;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(markSettled ? 'Mark bill settled?' : 'Reopen split bill?'),
        content: Text(
          markSettled
              ? 'Mark all pending IOUs in "${bill.title}" as settled?'
              : 'Reopen "${bill.title}" and mark friend shares as pending again?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(markSettled ? 'Mark Settled' : 'Reopen'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      provider.toggleSplitBillSettled(bill.id);
    }
  }

  Future<void> _confirmToggleParticipant(
    BuildContext context,
    SplitParticipant participant,
  ) async {
    if (participant.isPayer) return;
    final provider = context.read<BudgetProvider>();
    final nextSettled = !participant.isSettled;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          nextSettled
              ? 'Settle ${participant.name}’s share?'
              : 'Mark ${participant.name} pending?',
        ),
        content: Text(
          nextSettled
              ? 'Confirm ${CurrencyUtils.formatINR(participant.sharePaise)} for "${bill.title}" is settled.'
              : 'Switch ${participant.name}’s ${CurrencyUtils.formatINR(participant.sharePaise)} share back to pending.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      provider.toggleParticipantSettled(bill.id, participant.id);
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final provider = context.read<BudgetProvider>();
    final colors = context.budgetColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete split bill?'),
        content: Text('Remove "${bill.title}" and its IOU records?'),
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
      provider.deleteSplitBill(bill.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final settled = bill.isFullySettled;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bill.title,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Paid by ${bill.payerName} · ${BudgetDateUtils.formatShortDate(bill.date)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  CurrencyUtils.formatINR(bill.totalPaise),
                  style: BudgetFlowTheme.currencyStyle(
                    theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete split bill',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: colors.mutedText,
                  ),
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final p in bill.participants)
                  ActionChip(
                    avatar: Icon(
                      p.isPayer
                          ? Icons.verified_rounded
                          : (p.isSettled
                              ? Icons.check_circle_rounded
                              : Icons.schedule_rounded),
                      size: 15,
                      color: p.isPayer || p.isSettled
                          ? colors.success
                          : colors.warning,
                    ),
                    label: Text(
                      '${p.name}: ${CurrencyUtils.formatINR(p.sharePaise)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    backgroundColor: p.isSettled || p.isPayer
                        ? colors.successContainer
                        : colors.warningContainer,
                    onPressed: p.isPayer
                        ? null
                        : () => _confirmToggleParticipant(context, p),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: settled
                        ? colors.successContainer
                        : colors.warningContainer,
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    settled
                        ? 'All settled'
                        : '${CurrencyUtils.formatINR(bill.pendingPaise)} pending',
                    style: BudgetFlowTheme.currencyStyle(
                      theme.textTheme.bodySmall?.copyWith(
                        color: settled ? colors.success : colors.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                if (settled)
                  OutlinedButton.icon(
                    onPressed: () => _confirmToggleBill(context),
                    icon: const Icon(Icons.undo_rounded, size: 16),
                    label: const Text('Reopen'),
                  )
                else
                  FilledButton.icon(
                    onPressed: () => _confirmToggleBill(context),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Mark Settled'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
