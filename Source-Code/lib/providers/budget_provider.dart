import 'package:material_ui/material_ui.dart';

import '../models/split_bill.dart';
import '../models/stash_goal.dart';
import '../models/transaction_item.dart';
import '../utils/date_utils.dart';

/// Central offline state controller skeleton for BudgetFlow.
class BudgetProvider extends ChangeNotifier {
  BudgetProvider({DateTime? cycleEndDate})
      : _cycleEndDate = cycleEndDate ?? _defaultCycleEnd(DateTime.now());

  final List<TransactionItem> _transactions = <TransactionItem>[];
  final List<StashGoal> _stashes = <StashGoal>[];
  final List<SplitBill> _splits = <SplitBill>[];
  DateTime _cycleEndDate;
  ThemeMode _themeMode = ThemeMode.system;

  List<TransactionItem> get transactions => List.unmodifiable(_transactions);
  List<StashGoal> get stashes => List.unmodifiable(_stashes);
  List<SplitBill> get splits => List.unmodifiable(_splits);
  DateTime get cycleEndDate => _cycleEndDate;
  ThemeMode get themeMode => _themeMode;

  int get totalCashPaise {
    var total = 0;
    for (final tx in _transactions) {
      switch (tx.type) {
        case TransactionType.received:
        case TransactionType.stashWithdraw:
        case TransactionType.iouSettlement:
          total += tx.amountPaise;
        case TransactionType.spent:
        case TransactionType.stashDeposit:
          total -= tx.amountPaise;
      }
    }
    return total;
  }

  int dailySafeToSpendPaise({DateTime? now}) {
    final available = totalCashPaise > 0 ? totalCashPaise : 0;
    final days = BudgetDateUtils.remainingDaysInclusive(
      now ?? DateTime.now(),
      _cycleEndDate,
    );
    return available ~/ days;
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setCycleEndDate(DateTime date) {
    _cycleEndDate = BudgetDateUtils.startOfLocalDay(date);
    notifyListeners();
  }

  static DateTime _defaultCycleEnd(DateTime now) =>
      DateTime(now.year, now.month + 1, 0);
}
