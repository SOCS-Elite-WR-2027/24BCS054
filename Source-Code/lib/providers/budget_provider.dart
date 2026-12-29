import 'package:material_ui/material_ui.dart';

import '../models/split_bill.dart';
import '../models/stash_goal.dart';
import '../models/transaction_item.dart';
import '../utils/date_utils.dart';
import '../utils/sample_data.dart';

/// Central offline state controller for BudgetFlow using [ChangeNotifier].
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

  /// Liquid cash available (`received + withdrawals + settlements - spent - deposits`).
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

  /// Sum of `spent` entries dated today (local calendar day) in paise.
  int spentTodayPaise({DateTime? now}) {
    final ref = now ?? DateTime.now();
    var total = 0;
    for (final tx in _transactions) {
      if (tx.type == TransactionType.spent &&
          BudgetDateUtils.isToday(tx.date, reference: ref)) {
        total += tx.amountPaise;
      }
    }
    return total;
  }

  /// Convenience rupee view of [totalCashPaise].
  double get totalCash => totalCashPaise / 100.0;

  /// Convenience rupee view of [totalReceivedPaise].
  double get totalReceived => totalReceivedPaise / 100.0;

  /// Convenience rupee view of [totalSpentPaise].
  double get totalSpent => totalSpentPaise / 100.0;

  /// Convenience rupee view of [dailySafeToSpendPaise].
  double get safeToSpend => dailySafeToSpendPaise() / 100.0;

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

  /// Remaining safe amount for today after subtracting [spentTodayPaise].
  int remainingTodaySafePaise({DateTime? now}) {
    final ref = now ?? DateTime.now();
    final safeStartOfDay = dailySafeToSpendPaise(now: ref);
    return safeStartOfDay - spentTodayPaise(now: ref);
  }

  /// Adds a validated [TransactionItem]. Returns `false` if invalid or duplicate.
  bool addTransaction(TransactionItem item) {
    if (item.amountPaise <= 0 || item.category.trim().isEmpty) return false;
    if (_transactions.any((t) => t.id == item.id)) return false;
    _transactions.insert(0, item);
    notifyListeners();
    return true;
  }

  /// Replaces an existing transaction with matching `id`.
  bool updateTransaction(TransactionItem updated) {
    if (updated.amountPaise <= 0 || updated.category.trim().isEmpty) {
      return false;
    }
    final index = _transactions.indexWhere((t) => t.id == updated.id);
    if (index == -1) return false;
    _transactions[index] = updated;
    notifyListeners();
    return true;
  }

  /// Removes a transaction by [id] and returns it (for Undo support).
  TransactionItem? deleteTransaction(String id) {
    final index = _transactions.indexWhere((t) => t.id == id);
    if (index == -1) return null;
    final removed = _transactions.removeAt(index);
    notifyListeners();
    return removed;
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
