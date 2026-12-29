import 'package:material_ui/material_ui.dart';

import '../models/split_bill.dart';
import '../models/stash_goal.dart';
import '../models/transaction_item.dart';
import '../utils/date_utils.dart';
import '../utils/sample_data.dart';

/// Central offline state controller for BudgetFlow.
class BudgetProvider extends ChangeNotifier {
  BudgetProvider({DateTime? cycleEndDate})
      : _cycleEndDate = cycleEndDate ?? _defaultCycleEnd(DateTime.now());

  final List<TransactionItem> _transactions = <TransactionItem>[];
  final List<StashGoal> _stashes = <StashGoal>[];
  final List<SplitBill> _splits = <SplitBill>[];
  DateTime _cycleEndDate;
  ThemeMode _themeMode = ThemeMode.system;
  TransactionType _pendingEntryType = TransactionType.spent;

  List<TransactionItem> get transactions => List.unmodifiable(_transactions);
  List<StashGoal> get stashes => List.unmodifiable(_stashes);
  List<SplitBill> get splits => List.unmodifiable(_splits);
  DateTime get cycleEndDate => _cycleEndDate;
  ThemeMode get themeMode => _themeMode;
  TransactionType get pendingEntryType => _pendingEntryType;

  /// Liquid cash available (received + withdrawals + settlements - spent - deposits).
  int get totalCashPaise {
    var total = 0;
    for (final tx in _transactions) {
      total += tx.signedAmountPaise;
    }
    return total;
  }

  /// Sum of all `received` entries in integer paise.
  int get totalReceivedPaise {
    var total = 0;
    for (final tx in _transactions) {
      if (tx.type == TransactionType.received) total += tx.amountPaise;
    }
    return total;
  }

  /// Sum of all `spent` entries in integer paise.
  int get totalSpentPaise {
    var total = 0;
    for (final tx in _transactions) {
      if (tx.type == TransactionType.spent) total += tx.amountPaise;
    }
    return total;
  }

  /// Sum of balances currently saved across all stashes.
  int get totalStashedPaise {
    var total = 0;
    for (final stash in _stashes) {
      total += stash.savedPaise;
    }
    return total;
  }

  /// Inclusive calendar days remaining in the active budget cycle (min 1).
  int remainingCycleDays({DateTime? now}) =>
      BudgetDateUtils.remainingDaysInclusive(
        now ?? DateTime.now(),
        _cycleEndDate,
      );

  /// Safe daily spending budget derived from available cash and days left.
  int dailySafeToSpendPaise({DateTime? now}) {
    final available = totalCashPaise > 0 ? totalCashPaise : 0;
    final days = remainingCycleDays(now: now);
    return available ~/ days;
  }

  /// Pre-selects `spent` or `received` before opening the Add Entry tab.
  void setPendingEntryType(TransactionType type) {
    if (_pendingEntryType == type) return;
    _pendingEntryType = type;
    notifyListeners();
  }

  /// Loads optional demo student entries for quick exploration.
  void loadSampleData({DateTime? now}) {
    final ref = now ?? DateTime.now();
    _transactions
      ..clear()
      ..addAll(SampleData.transactions(ref));
    _stashes
      ..clear()
      ..addAll(SampleData.stashes(ref));
    _splits
      ..clear()
      ..addAll(SampleData.splits(ref));
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setCycleEndDate(DateTime date) {
    _cycleEndDate = BudgetDateUtils.startOfDay(date);
    notifyListeners();
  }

  static DateTime _defaultCycleEnd(DateTime now) =>
      BudgetDateUtils.endOfMonth(now);
}
