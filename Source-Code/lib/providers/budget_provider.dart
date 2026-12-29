import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/smart_alert.dart';
import '../models/split_bill.dart';
import '../models/stash_goal.dart';
import '../models/transaction_item.dart';
import '../services/storage_service.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';
import '../utils/sample_data.dart';

/// Central offline state controller for BudgetFlow using [ChangeNotifier]
/// and [StorageService] (`shared_preferences`).
class BudgetProvider extends ChangeNotifier {
  BudgetProvider({
    StorageService? storageService,
    DateTime? cycleEndDate,
  })  : _storage = storageService ?? StorageService(),
        _hasCustomCycleEnd = cycleEndDate != null,
        _cycleEndDate = cycleEndDate ?? _defaultCycleEnd(DateTime.now());

  final StorageService _storage;
  final List<TransactionItem> _transactions = <TransactionItem>[];
  final List<StashGoal> _stashes = <StashGoal>[];
  final List<SplitBill> _splits = <SplitBill>[];
  final Set<String> _dismissedAlertIds = <String>{};

  DateTime _cycleEndDate;
  bool _hasCustomCycleEnd;
  DateTime _lastObservedDay = BudgetDateUtils.startOfDay(DateTime.now());
  ThemeMode _themeMode = ThemeMode.system;
  int _lowBalanceThresholdPaise = 50000; // ₹500
  bool _alertsEnabled = true;
  TransactionType _pendingEntryType = TransactionType.spent;

  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _storageError;
  Future<void> _writeQueue = Future<void>.value();

  List<TransactionItem> get transactions => List.unmodifiable(_transactions);
  List<StashGoal> get stashes => List.unmodifiable(_stashes);
  List<SplitBill> get splits => List.unmodifiable(_splits);
  Set<String> get dismissedAlertIds => Set.unmodifiable(_dismissedAlertIds);

  DateTime get cycleEndDate => _cycleEndDate;
  ThemeMode get themeMode => _themeMode;
  int get lowBalanceThresholdPaise => _lowBalanceThresholdPaise;
  bool get alertsEnabled => _alertsEnabled;
  TransactionType get pendingEntryType => _pendingEntryType;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get storageError => _storageError;

  /// Loads persisted transactions, stashes, splits, alerts, and settings.
  Future<void> loadFromStorage() async {
    if (_isLoading) return;
    _isLoading = true;
    _storageError = null;
    notifyListeners();

    final snapshot = await _storage.loadAll();
    _transactions
      ..clear()
      ..addAll(snapshot.transactions);
    _stashes
      ..clear()
      ..addAll(snapshot.stashes);
    _splits
      ..clear()
      ..addAll(snapshot.splits);
    _dismissedAlertIds
      ..clear()
      ..addAll(snapshot.dismissedAlertIds);

    _themeMode = snapshot.settings.themeMode;
    _hasCustomCycleEnd = snapshot.settings.cycleEndDate != null;
    _cycleEndDate =
        snapshot.settings.cycleEndDate ?? _defaultCycleEnd(DateTime.now());
    _lastObservedDay = BudgetDateUtils.startOfDay(DateTime.now());
    _lowBalanceThresholdPaise = snapshot.settings.lowBalanceThresholdPaise;
    _alertsEnabled = snapshot.settings.alertsEnabled;

    if (snapshot.hadReadError) {
      _storageError =
          'Some saved data could not be read and was safely backed up.';
    }

    _isLoading = false;
    _hasLoaded = true;
    notifyListeners();
  }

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

  /// Total unsettled paise that friends owe the user across split bills.
  int get owedToMePaise {
    var total = 0;
    for (final bill in _splits) {
      if (!bill.paidByMe || bill.settled) continue;
      for (final p in bill.participants) {
        if (!p.isPayer && !p.isSettled) total += p.sharePaise;
      }
    }
    return total;
  }

  /// Total unsettled paise the user owes others across split bills.
  int get iOwePaise {
    var total = 0;
    for (final bill in _splits) {
      if (bill.paidByMe || bill.settled) continue;
      for (final p in bill.participants) {
        if (!p.isPayer && !p.isSettled && p.name.toLowerCase() == 'you') {
          total += p.sharePaise;
        }
      }
    }
    return total;
  }

  /// Count of split bills with at least one unsettled non-payer share.
  int get pendingSplitCount =>
      _splits.where((b) => !b.isFullySettled).length;

  /// Count of fully settled split bills.
  int get settledSplitCount =>
      _splits.where((b) => b.isFullySettled).length;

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
    return dailySafeToSpendPaise(now: ref) - spentTodayPaise(now: ref);
  }

  /// Adds a validated [TransactionItem] and persists locally.
  bool addTransaction(TransactionItem item) {
    if (item.amountPaise <= 0 || item.category.trim().isEmpty) return false;
    if (_transactions.any((t) => t.id == item.id)) return false;
    _transactions.insert(0, item);
    notifyListeners();
    unawaited(_persistTransactions());
    return true;
  }

  /// Replaces an existing transaction with matching `id` and persists locally.
  bool updateTransaction(TransactionItem updated) {
    if (updated.amountPaise <= 0 || updated.category.trim().isEmpty) {
      return false;
    }
    final index = _transactions.indexWhere((t) => t.id == updated.id);
    if (index == -1) return false;
    _transactions[index] = updated;
    notifyListeners();
    unawaited(_persistTransactions());
    return true;
  }

  /// Removes a transaction by [id], persists locally, and returns it for Undo.
  TransactionItem? deleteTransaction(String id) {
    final index = _transactions.indexWhere((t) => t.id == id);
    if (index == -1) return null;
    final removed = _transactions.removeAt(index);
    notifyListeners();
    unawaited(_persistTransactions());
    return removed;
  }

  /// Adds or replaces a [StashGoal] and persists locally.
  void saveStash(StashGoal stash) {
    final index = _stashes.indexWhere((s) => s.id == stash.id);
    if (index == -1) {
      _stashes.add(stash);
    } else {
      _stashes[index] = stash;
    }
    notifyListeners();
    unawaited(_persistStashes());
  }

  /// Deletes a stash by [id] and persists locally.
  void deleteStash(String id) {
    _stashes.removeWhere((s) => s.id == id);
    notifyListeners();
    unawaited(_persistStashes());
  }

  /// Deposits (`deltaPaise > 0`) or withdraws (`deltaPaise < 0`) from a stash
  /// and persists locally. Returns `false` if invalid or exceeds saved balance.
  bool adjustStashBalance(String id, int deltaPaise) {
    if (deltaPaise == 0) return false;
    final index = _stashes.indexWhere((s) => s.id == id);
    if (index == -1) return false;
    final current = _stashes[index];
    final nextSaved = current.savedPaise + deltaPaise;
    if (nextSaved < 0) return false;
    _stashes[index] = current.copyWith(
      savedPaise: nextSaved,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    unawaited(_persistStashes());
    return true;
  }

  /// Adds or replaces a [SplitBill] and persists locally.
  void saveSplitBill(SplitBill bill) {
    final index = _splits.indexWhere((b) => b.id == bill.id);
    if (index == -1) {
      _splits.insert(0, bill);
    } else {
      _splits[index] = bill;
    }
    notifyListeners();
    unawaited(_persistSplits());
  }

  /// Deletes a split bill by [id] and persists locally.
  void deleteSplitBill(String id) {
    _splits.removeWhere((b) => b.id == id);
    notifyListeners();
    unawaited(_persistSplits());
  }

  /// Toggles an entire split bill between settled and pending and persists.
  void toggleSplitBillSettled(String billId) {
    final index = _splits.indexWhere((b) => b.id == billId);
    if (index == -1) return;
    final bill = _splits[index];
    final markSettled = !bill.isFullySettled;
    final now = DateTime.now();

    final updatedParticipants = bill.participants.map((p) {
      if (p.isPayer) return p;
      return p.copyWith(
        isSettled: markSettled,
        settledAt: markSettled ? now : null,
        clearSettledAt: !markSettled,
      );
    }).toList();

    _splits[index] = bill.copyWith(
      participants: updatedParticipants,
      settled: markSettled,
    );
    notifyListeners();
    unawaited(_persistSplits());
  }

  /// Toggles one non-payer participant's IOU settlement state and persists.
  void toggleParticipantSettled(String billId, String participantId) {
    final index = _splits.indexWhere((b) => b.id == billId);
    if (index == -1) return;
    final bill = _splits[index];
    final now = DateTime.now();

    final updatedParticipants = bill.participants.map((p) {
      if (p.id != participantId || p.isPayer) return p;
      final nextSettled = !p.isSettled;
      return p.copyWith(
        isSettled: nextSettled,
        settledAt: nextSettled ? now : null,
        clearSettledAt: !nextSettled,
      );
    }).toList();

    final allDone = updatedParticipants.every((p) => p.isPayer || p.isSettled);
    _splits[index] = bill.copyWith(
      participants: updatedParticipants,
      settled: allDone,
    );
    notifyListeners();
    unawaited(_persistSplits());
  }

  /// Marks an alert ID dismissed and persists locally.
  void dismissAlert(String alertId) {
    if (_dismissedAlertIds.add(alertId)) {
      notifyListeners();
      unawaited(_storage.saveDismissedAlerts(_dismissedAlertIds));
    }
  }

  /// Marks multiple alerts dismissed / read in one persisted write.
  void dismissAlerts(Iterable<String> alertIds) {
    var changed = false;
    for (final id in alertIds) {
      if (_dismissedAlertIds.add(id)) changed = true;
    }
    if (changed) {
      notifyListeners();
      unawaited(_storage.saveDismissedAlerts(_dismissedAlertIds));
    }
  }

  /// Restores a previously dismissed alert.
  void restoreAlert(String alertId) {
    if (_dismissedAlertIds.remove(alertId)) {
      notifyListeners();
      unawaited(_storage.saveDismissedAlerts(_dismissedAlertIds));
    }
  }

  /// Restores all dismissed alerts so they show as unread again.
  void restoreAllAlerts() {
    if (_dismissedAlertIds.isEmpty) return;
    _dismissedAlertIds.clear();
    notifyListeners();
    unawaited(_storage.saveDismissedAlerts(_dismissedAlertIds));
  }

  /// Generates rule-based offline smart alerts from current budget state.
  List<SmartAlert> generateSmartAlerts({DateTime? now}) {
    if (!_alertsEnabled) return const <SmartAlert>[];
    final ref = now ?? DateTime.now();
    final alerts = <SmartAlert>[];

    void addAlert({
      required String id,
      required SmartAlertKind kind,
      required SmartAlertSeverity severity,
      required String title,
      required String message,
      String? route,
      String? actionLabel,
    }) {
      alerts.add(
        SmartAlert(
          id: id,
          kind: kind,
          severity: severity,
          title: title,
          message: message,
          isDismissed: _dismissedAlertIds.contains(id),
          route: route,
          actionLabel: actionLabel,
        ),
      );
    }

    // 1. Low Daily Safe-to-Spend & Low Cash alerts
    final safePaise = dailySafeToSpendPaise(now: ref);
    final daysLeft = remainingCycleDays(now: ref);
    if (_transactions.isNotEmpty) {
      if (totalCashPaise <= 0) {
        addAlert(
          id: 'low_cash_empty',
          kind: SmartAlertKind.lowCash,
          severity: SmartAlertSeverity.critical,
          title: 'Cash balance depleted',
          message:
              'Total Cash Available is ${CurrencyUtils.formatINR(totalCashPaise)}. Record pocket money or dip into a stash.',
        );
      } else {
        if (totalCashPaise < _lowBalanceThresholdPaise) {
          addAlert(
            id: 'low_cash_threshold',
            kind: SmartAlertKind.lowCash,
            severity: SmartAlertSeverity.warning,
            title: 'Low cash buffer',
            message:
                'Only ${CurrencyUtils.formatINR(totalCashPaise)} left — below your ${CurrencyUtils.formatINR(_lowBalanceThresholdPaise)} alert threshold.',
          );
        }
        if (safePaise < 15000) {
          addAlert(
            id: 'low_daily_safe_$daysLeft',
            kind: SmartAlertKind.lowDailySafe,
            severity: safePaise < 7500
                ? SmartAlertSeverity.critical
                : SmartAlertSeverity.warning,
            title: 'Low Daily Safe-to-Spend',
            message:
                'Down to ${CurrencyUtils.formatINR(safePaise)}/day for the next $daysLeft ${daysLeft == 1 ? 'day' : 'days'}. Stick to essentials.',
          );
        }
      }
    }

    // 2. High Spending Category alert
    if (totalSpentPaise > 0) {
      final byCategory = <String, int>{};
      for (final tx in _transactions) {
        if (tx.type == TransactionType.spent) {
          byCategory[tx.category] =
              (byCategory[tx.category] ?? 0) + tx.amountPaise;
        }
      }
      if (byCategory.isNotEmpty) {
        final topEntry = byCategory.entries.reduce(
          (a, b) => a.value >= b.value ? a : b,
        );
        final share = topEntry.value / totalSpentPaise;
        final percent = (share * 100).round();
        if (share >= 0.4 && topEntry.value >= 20000) {
          addAlert(
            id: 'high_category_${topEntry.key.toLowerCase()}',
            kind: SmartAlertKind.highCategory,
            severity: SmartAlertSeverity.warning,
            title: 'High spending in ${topEntry.key}',
            message:
                '${topEntry.key} accounts for $percent% of your spending (${CurrencyUtils.formatINR(topEntry.value)} of ${CurrencyUtils.formatINR(totalSpentPaise)}).',
          );
        }
      }
    }

    // 3. Pending IOU reminders
    if (owedToMePaise > 0) {
      addAlert(
        id: 'iou_owed_to_me_$owedToMePaise',
        kind: SmartAlertKind.pendingIou,
        severity: SmartAlertSeverity.info,
        title: 'Friends owe you money',
        message:
            '${CurrencyUtils.formatINR(owedToMePaise)} is still unsettled across your split bills. Follow up when convenient.',
        route: '/split-bill',
        actionLabel: 'View Splits',
      );
    }
    if (iOwePaise > 0) {
      addAlert(
        id: 'iou_i_owe_$iOwePaise',
        kind: SmartAlertKind.pendingIou,
        severity: SmartAlertSeverity.warning,
        title: 'Pending IOU to settle',
        message:
            'You owe ${CurrencyUtils.formatINR(iOwePaise)} on shared bills. Settle up to keep balances accurate.',
        route: '/split-bill',
        actionLabel: 'Settle Up',
      );
    }

    // 4. Stash Milestone celebrations
    for (final stash in _stashes) {
      if (stash.isCompleted) {
        addAlert(
          id: 'stash_done_${stash.id}',
          kind: SmartAlertKind.stashMilestone,
          severity: SmartAlertSeverity.success,
          title: '${stash.emoji} ${stash.name} reached!',
          message:
              'Awesome job! You hit your ${CurrencyUtils.formatINR(stash.targetPaise)} savings target.',
        );
      } else if (stash.progress >= 0.5) {
        final percent = (stash.progress * 100).round();
        addAlert(
          id: 'stash_half_${stash.id}',
          kind: SmartAlertKind.stashMilestone,
          severity: SmartAlertSeverity.success,
          title: '${stash.emoji} ${stash.name} is $percent% funded',
          message:
              'Over halfway there — only ${CurrencyUtils.formatINR(stash.remainingPaise)} left to hit ${CurrencyUtils.formatINR(stash.targetPaise)}.',
        );
      }
    }

    return alerts;
  }

  /// Count of currently unread (non-dismissed) smart alerts.
  int get activeAlertCount =>
      generateSmartAlerts().where((a) => !a.isDismissed).length;

  /// Pre-selects `spent` or `received` before opening the Add Entry tab.
  void setPendingEntryType(TransactionType type) {
    if (_pendingEntryType == type) return;
    _pendingEntryType = type;
    notifyListeners();
  }

  /// Loads optional demo student entries and persists them locally.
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
    unawaited(_persistAllCollections());
  }

  /// Clears all persisted data for a clean reset.
  Future<void> clearAllData() async {
    _transactions.clear();
    _stashes.clear();
    _splits.clear();
    _dismissedAlertIds.clear();
    _storageError = null;
    _cycleEndDate = _defaultCycleEnd(DateTime.now());
    notifyListeners();
    final ok = await _storage.clearAll();
    if (!ok) {
      _storageError = 'Could not clear local storage.';
      notifyListeners();
    }
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    unawaited(_persistSettings());
  }

  /// Recomputes date-dependent state when the local calendar day rolls over
  /// (e.g., midnight while open or app resumed the next morning).
  void refreshForCalendarDay({DateTime? now}) {
    final today = BudgetDateUtils.startOfDay(now ?? DateTime.now());
    if (today == _lastObservedDay) return;
    _lastObservedDay = today;
    if (!_hasCustomCycleEnd && _cycleEndDate.isBefore(today)) {
      _cycleEndDate = _defaultCycleEnd(today);
    }
    notifyListeners();
  }

  void setCycleEndDate(DateTime date) {
    _hasCustomCycleEnd = true;
    _cycleEndDate = BudgetDateUtils.startOfDay(date);
    notifyListeners();
    unawaited(_persistSettings());
  }

  void setLowBalanceThresholdPaise(int thresholdPaise) {
    if (thresholdPaise < 0) return;
    _lowBalanceThresholdPaise = thresholdPaise;
    notifyListeners();
    unawaited(_persistSettings());
  }

  void setAlertsEnabled(bool enabled) {
    if (_alertsEnabled == enabled) return;
    _alertsEnabled = enabled;
    notifyListeners();
    unawaited(_persistSettings());
  }

  void clearStorageError() {
    if (_storageError == null) return;
    _storageError = null;
    notifyListeners();
  }

  BudgetSettings get _currentSettings => BudgetSettings(
        themeMode: _themeMode,
        cycleEndDate: _cycleEndDate,
        lowBalanceThresholdPaise: _lowBalanceThresholdPaise,
        alertsEnabled: _alertsEnabled,
      );

  Future<void> _enqueueWrite(Future<bool> Function() action, String label) {
    _writeQueue = _writeQueue.catchError((_) {}).then((_) async {
      final ok = await action();
      _recordWriteOutcome(ok, label);
    });
    return _writeQueue;
  }

  Future<void> _persistTransactions() {
    final snapshot = List<TransactionItem>.of(_transactions);
    return _enqueueWrite(
      () => _storage.saveTransactions(snapshot),
      'transactions',
    );
  }

  Future<void> _persistStashes() {
    final snapshot = List<StashGoal>.of(_stashes);
    return _enqueueWrite(
      () => _storage.saveStashes(snapshot),
      'savings stashes',
    );
  }

  Future<void> _persistSplits() {
    final snapshot = List<SplitBill>.of(_splits);
    return _enqueueWrite(
      () => _storage.saveSplits(snapshot),
      'split bills',
    );
  }

  Future<void> _persistSettings() {
    final snapshot = _currentSettings;
    return _enqueueWrite(
      () => _storage.saveSettings(snapshot),
      'settings',
    );
  }

  Future<void> _persistAllCollections() async {
    await _persistTransactions();
    await _persistStashes();
    await _persistSplits();
    await _persistSettings();
  }

  void _recordWriteOutcome(bool ok, String label) {
    if (!ok) {
      _storageError = 'Could not save $label locally.';
      notifyListeners();
    } else if (_storageError != null) {
      _storageError = null;
      notifyListeners();
    }
  }

  static DateTime _defaultCycleEnd(DateTime now) =>
      BudgetDateUtils.endOfMonth(now);
}
