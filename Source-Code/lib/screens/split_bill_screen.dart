import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/split_bill.dart';
import '../providers/budget_provider.dart';
import '../theme/theme.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_input.dart';

/// Shared-expense calculator screen allowing students to divide a bill equally
/// with exact integer-paise remainder distribution and view saved splits.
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
      setState(() => _validationError = 'Enter a total amount greater than ₹0.');
      return;
    }

    final title = _titleController.text.trim();
    final payerName =
        _paidByMe ? 'You' : (_payerController.text.trim().isEmpty ? 'Friend' : _payerController.text.trim());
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

    // Ensure at least one payer is marked when names didn't match.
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
    final savedSplits = provider.splits;

    return Scaffold(
      appBar: AppBar(title: const Text('Split Bill & IOUs')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.sm,
            AppSpacing.pagePadding,
            AppSpacing.xxl,
          ),
          children: [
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
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() => _validationError = null),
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
                                labelText: i == 0 ? 'Person 1 (You)' : 'Friend $i',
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
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Saved Split Bills (${savedSplits.length})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (savedSplits.isEmpty)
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
                        'No split bills yet.',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Divide a shared hostel, food, or cab bill above to see each person’s exact share.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              )
            else
              for (final bill in savedSplits) ...[
                _SavedSplitCard(bill: bill),
                const SizedBox(height: AppSpacing.sm),
              ],
          ],
        ),
      ),
    );
  }
}

class _SavedSplitCard extends StatelessWidget {
  const _SavedSplitCard({required this.bill});

  final SplitBill bill;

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
                  child: Text(
                    bill.title,
                    style: theme.textTheme.titleMedium,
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
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  'Paid by ${bill.payerName} · ${bill.participants.length} people',
                  style: theme.textTheme.bodySmall,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: settled
                        ? colors.successContainer
                        : colors.warningContainer,
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    settled
                        ? 'Settled'
                        : '${CurrencyUtils.formatINR(bill.pendingPaise)} pending',
                    style: BudgetFlowTheme.currencyStyle(
                      theme.textTheme.bodySmall?.copyWith(
                        color: settled ? colors.success : colors.warning,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final p in bill.participants)
                  Chip(
                    label: Text(
                      '${p.name}: ${CurrencyUtils.formatINR(p.sharePaise)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    backgroundColor: p.isSettled || p.isPayer
                        ? colors.successContainer
                        : colors.cardMuted,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
