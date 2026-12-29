import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaction_item.dart';
import '../providers/budget_provider.dart';
import '../theme/theme.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_input.dart';
import '../widgets/keypad_widget.dart';

/// Category metadata displayed as selectable chips on [AddEntryScreen].
class _EntryCategory {
  const _EntryCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Add / Edit Entry screen with Spent/Received toggle, custom calculator
/// keypad (`+`, `-`, `=`, clear, backspace), categories, date picker, and notes.
class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({
    this.initialItem,
    this.onSaved,
    super.key,
  });

  final TransactionItem? initialItem;
  final ValueChanged<TransactionItem>? onSaved;

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  static const int _maxExpressionLength = 24;

  static const List<_EntryCategory> _categories = <_EntryCategory>[
    _EntryCategory('Food', Icons.restaurant_rounded),
    _EntryCategory('Travel', Icons.directions_bus_rounded),
    _EntryCategory('Hostel', Icons.bed_rounded),
    _EntryCategory('Books', Icons.menu_book_rounded),
    _EntryCategory('Allowance', Icons.account_balance_wallet_rounded),
    _EntryCategory('Freelance', Icons.work_outline_rounded),
  ];

  late TransactionType _type;
  late String _expression;
  late String _selectedCategory;
  late DateTime _selectedDate;
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;

  TransactionType? _lastObservedPendingType;
  String? _validationError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    if (item != null) {
      _type = item.type == TransactionType.received
          ? TransactionType.received
          : TransactionType.spent;
      _expression = CalculatorExpression.paiseToEditable(item.amountPaise);
      _selectedCategory = item.category;
      _selectedDate = BudgetDateUtils.startOfDay(item.date);
      _titleController = TextEditingController(text: item.title);
      _notesController = TextEditingController(text: item.notes);
    } else {
      _type = TransactionType.spent;
      _expression = '';
      _selectedCategory = 'Food';
      _selectedDate = BudgetDateUtils.startOfDay(DateTime.now());
      _titleController = TextEditingController();
      _notesController = TextEditingController();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.initialItem != null) return;
    final pending = context.watch<BudgetProvider>().pendingEntryType;
    if (_lastObservedPendingType != pending) {
      _lastObservedPendingType = pending;
      if (_type != pending) {
        _type = pending;
        _selectedCategory =
            _type == TransactionType.received ? 'Allowance' : 'Food';
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int get _evaluatedPaise =>
      CalculatorExpression.evaluateToPaise(_expression) ?? 0;

  void _handleKeyPress(String key) {
    setState(() {
      _validationError = null;
      if (key == KeypadWidget.clearKey) {
        _expression = '';
        return;
      }
      if (key == KeypadWidget.backspaceKey) {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
        return;
      }
      if (key == KeypadWidget.equalsKey) {
        final result = CalculatorExpression.evaluateToPaise(_expression);
        if (result == null) {
          _validationError = 'Enter a valid amount expression first.';
          return;
        }
        _expression = CalculatorExpression.paiseToEditable(result);
        return;
      }

      if (_expression.length >= _maxExpressionLength) return;

      if (key == '+' || key == '-') {
        if (_expression.isEmpty) return;
        final lastChar = _expression[_expression.length - 1];
        if (lastChar == '+' || lastChar == '-') {
          _expression =
              '${_expression.substring(0, _expression.length - 1)}$key';
        } else {
          _expression += key;
        }
        return;
      }

      if (key == '.') {
        final currentSegment = _expression.split(RegExp(r'[+-]')).last;
        if (currentSegment.contains('.')) return;
        _expression += currentSegment.isEmpty ? '0.' : '.';
        return;
      }

      // Limit fractional digits per operand to 2 (paise precision).
      final currentSegment = _expression.split(RegExp(r'[+-]')).last;
      if (currentSegment.contains('.')) {
        final decimals = currentSegment.split('.').last;
        if (decimals.length >= 2) return;
      }
      _expression += key;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDate = BudgetDateUtils.startOfDay(picked));
  }

  void _handleSave() {
    if (_isSaving) return;
    final amountPaise = CalculatorExpression.evaluateToPaise(_expression);
    if (amountPaise == null || amountPaise <= 0) {
      setState(() {
        _validationError = 'Enter an amount greater than ₹0.';
      });
      return;
    }
    if (_selectedCategory.trim().isEmpty) {
      setState(() {
        _validationError = 'Select a category before saving.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _validationError = null;
    });

    final titleText = _titleController.text.trim();
    final notesText = _notesController.text.trim();
    final now = DateTime.now();
    final isEditing = widget.initialItem != null;
    final entry = TransactionItem(
      id: widget.initialItem?.id ?? 'tx_${now.microsecondsSinceEpoch}',
      title: titleText.isEmpty ? _selectedCategory : titleText,
      amountPaise: amountPaise,
      type: _type,
      category: _selectedCategory,
      date: _selectedDate,
      notes: notesText,
      createdAt: widget.initialItem?.createdAt ?? now,
    );

    final provider = context.read<BudgetProvider>();
    final saved = isEditing
        ? provider.updateTransaction(entry)
        : provider.addTransaction(entry);

    if (!saved) {
      setState(() {
        _isSaving = false;
        _validationError = 'Could not save this entry. Please try again.';
      });
      return;
    }

    final typeLabel = _type == TransactionType.received ? 'Received' : 'Spent';
    final amountLabel = CurrencyUtils.formatINR(entry.amountPaise);
    final verb = isEditing ? 'Updated' : 'Saved';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$verb $typeLabel $amountLabel · ${entry.category}'),
        ),
      );

    setState(() {
      _isSaving = false;
      if (!isEditing) {
        _expression = '';
        _titleController.clear();
        _notesController.clear();
      }
    });

    if (widget.onSaved != null) {
      widget.onSaved!.call(entry);
    } else if (isEditing && Navigator.of(context).canPop()) {
      Navigator.of(context).pop(entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final isReceived = _type == TransactionType.received;
    final accentColor = isReceived ? colors.success : colors.danger;
    final containerColor =
        isReceived ? colors.successContainer : colors.dangerContainer;
    final isEditing = widget.initialItem != null;
    final dateText = BudgetDateUtils.isToday(_selectedDate)
        ? 'Today · ${BudgetDateUtils.formatShortDate(_selectedDate)}'
        : BudgetDateUtils.formatShortDate(_selectedDate, includeYear: true);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Entry' : 'Add Entry'),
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
            _TypeToggle(
              selectedType: _type,
              onChanged: (next) {
                setState(() {
                  _type = next;
                  _validationError = null;
                  if (next == TransactionType.received &&
                      (_selectedCategory == 'Food' ||
                          _selectedCategory == 'Travel')) {
                    _selectedCategory = 'Allowance';
                  } else if (next == TransactionType.spent &&
                      (_selectedCategory == 'Allowance' ||
                          _selectedCategory == 'Freelance')) {
                    _selectedCategory = 'Food';
                  }
                });
                context.read<BudgetProvider>().setPendingEntryType(next);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              color: containerColor,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.card,
                side: BorderSide(color: accentColor.withValues(alpha: 0.35)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Text(
                          isReceived ? 'Money Received' : 'Money Spent',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: accentColor,
                          ),
                        ),
                        const Spacer(),
                        if (_expression.contains('+') ||
                            _expression.contains('-'))
                          Text(
                            _expression,
                            style: BudgetFlowTheme.currencyStyle(
                              theme.textTheme.bodyMedium?.copyWith(
                                color: colors.mutedText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      CurrencyUtils.formatINR(_evaluatedPaise),
                      style: BudgetFlowTheme.currencyStyle(
                        theme.textTheme.displaySmall?.copyWith(
                          color: accentColor,
                          fontSize: 36,
                        ),
                      ),
                    ),
                    if (_validationError != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _validationError!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            KeypadWidget(
              accentColor: accentColor,
              onKeyPressed: _handleKeyPress,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Category', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final category in _categories)
                  ChoiceChip(
                    avatar: Icon(
                      category.icon,
                      size: 16,
                      color: _selectedCategory == category.label
                          ? accentColor
                          : colors.mutedText,
                    ),
                    label: Text(category.label),
                    selected: _selectedCategory == category.label,
                    selectedColor: containerColor,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category.label),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextInput(
              label: 'Title',
              controller: _titleController,
              hintText: isReceived
                  ? 'e.g., Pocket money from home'
                  : 'e.g., Canteen lunch',
            ),
            const SizedBox(height: AppSpacing.md),
            InkWell(
              borderRadius: AppRadii.input,
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                  suffixIcon: Icon(Icons.chevron_right_rounded),
                ),
                child: Text(
                  dateText,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextInput(
              label: 'Notes (optional)',
              controller: _notesController,
              hintText: 'Add a quick note or receipt detail',
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: isEditing
                    ? 'Update Entry'
                    : (isReceived ? 'Save Received' : 'Save Spent'),
                icon: Icons.check_rounded,
                isBusy: _isSaving,
                onPressed: _handleSave,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeToggle extends StatelessWidget {
  const _TypeToggle({
    required this.selectedType,
    required this.onChanged,
  });

  final TransactionType selectedType;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.budgetColors;
    return SegmentedButton<TransactionType>(
      showSelectedIcon: false,
      segments: const <ButtonSegment<TransactionType>>[
        ButtonSegment<TransactionType>(
          value: TransactionType.spent,
          label: Text('Spent'),
          icon: Icon(Icons.arrow_upward_rounded, size: 18),
        ),
        ButtonSegment<TransactionType>(
          value: TransactionType.received,
          label: Text('Received'),
          icon: Icon(Icons.arrow_downward_rounded, size: 18),
        ),
      ],
      selected: <TransactionType>{selectedType},
      onSelectionChanged: (selection) => onChanged(selection.first),
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return selectedType == TransactionType.received
                ? colors.successContainer
                : colors.dangerContainer;
          }
          return colors.card;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return selectedType == TransactionType.received
                ? colors.success
                : colors.danger;
          }
          return colors.mutedText;
        }),
      ),
    );
  }
}
