import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/split_bill.dart';
import '../models/stash_goal.dart';
import '../models/transaction_item.dart';
import '../utils/date_utils.dart';

/// Persisted BudgetFlow preferences snapshot.
class BudgetSettings {
  const BudgetSettings({
    this.themeMode = ThemeMode.system,
    this.cycleEndDate,
    this.lowBalanceThresholdPaise = 50000, // ₹500
    this.alertsEnabled = true,
  });

  final ThemeMode themeMode;
  final DateTime? cycleEndDate;
  final int lowBalanceThresholdPaise;
  final bool alertsEnabled;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'themeMode': themeMode.name,
        'cycleEndDate': cycleEndDate?.toIso8601String(),
        'lowBalanceThresholdPaise': lowBalanceThresholdPaise,
        'alertsEnabled': alertsEnabled,
      };

  factory BudgetSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String? ?? ThemeMode.system.name;
    final parsedMode = ThemeMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => ThemeMode.system,
    );
    final rawDate = json['cycleEndDate'] as String?;
    final parsedDate = rawDate != null ? DateTime.tryParse(rawDate) : null;
    final threshold = (json['lowBalanceThresholdPaise'] as num?)?.round();

    return BudgetSettings(
      themeMode: parsedMode,
      cycleEndDate:
          parsedDate != null ? BudgetDateUtils.startOfDay(parsedDate) : null,
      lowBalanceThresholdPaise:
          threshold != null && threshold >= 0 ? threshold : 50000,
      alertsEnabled: json['alertsEnabled'] as bool? ?? true,
    );
  }
}

/// Complete offline snapshot loaded from [SharedPreferences].
class StoredBudgetSnapshot {
  const StoredBudgetSnapshot({
    this.transactions = const <TransactionItem>[],
    this.stashes = const <StashGoal>[],
    this.splits = const <SplitBill>[],
    this.dismissedAlertIds = const <String>{},
    this.settings = const BudgetSettings(),
    this.hadReadError = false,
  });

  final List<TransactionItem> transactions;
  final List<StashGoal> stashes;
  final List<SplitBill> splits;
  final Set<String> dismissedAlertIds;
  final BudgetSettings settings;
  final bool hadReadError;
}

/// Offline-first JSON repository backed by [SharedPreferences].
///
/// Keys are versioned (`bf_v1_*`). Corrupt payloads are backed up locally and
/// skipped safely without wiping healthy keys.
class StorageService {
  StorageService({this._prefs});

  static const String transactionsKey = 'bf_v1_transactions';
  static const String stashesKey = 'bf_v1_stashes';
  static const String splitsKey = 'bf_v1_splits';
  static const String dismissedAlertsKey = 'bf_v1_dismissed_alerts';
  static const String settingsKey = 'bf_v1_settings';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// Loads all persisted BudgetFlow collections and settings safely.
  Future<StoredBudgetSnapshot> loadAll() async {
    var hadError = false;
    try {
      final prefs = await _getPrefs();

      final txResult = _decodeList(
        prefs,
        transactionsKey,
        TransactionItem.fromJson,
      );
      final stashResult = _decodeList(
        prefs,
        stashesKey,
        StashGoal.fromJson,
      );
      final splitResult = _decodeList(
        prefs,
        splitsKey,
        SplitBill.fromJson,
      );

      hadError =
          txResult.hadError || stashResult.hadError || splitResult.hadError;

      final dismissed = (prefs.getStringList(dismissedAlertsKey) ?? const [])
          .toSet();

      var settings = const BudgetSettings();
      final rawSettings = prefs.getString(settingsKey);
      if (rawSettings != null && rawSettings.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(rawSettings);
          if (decoded is Map<String, dynamic>) {
            settings = BudgetSettings.fromJson(decoded);
          }
        } catch (error) {
          hadError = true;
          debugPrint('[BudgetFlow][Storage] Corrupt settings JSON: $error');
          await prefs.setString('${settingsKey}_corrupt_backup', rawSettings);
        }
      }

      return StoredBudgetSnapshot(
        transactions: txResult.items,
        stashes: stashResult.items,
        splits: splitResult.items,
        dismissedAlertIds: dismissed,
        settings: settings,
        hadReadError: hadError,
      );
    } catch (error) {
      debugPrint('[BudgetFlow][Storage] Failed to load snapshot: $error');
      return const StoredBudgetSnapshot(hadReadError: true);
    }
  }

  Future<bool> saveTransactions(List<TransactionItem> items) =>
      _writeJsonList(transactionsKey, items.map((e) => e.toJson()).toList());

  Future<bool> saveStashes(List<StashGoal> items) =>
      _writeJsonList(stashesKey, items.map((e) => e.toJson()).toList());

  Future<bool> saveSplits(List<SplitBill> items) =>
      _writeJsonList(splitsKey, items.map((e) => e.toJson()).toList());

  Future<bool> saveDismissedAlerts(Set<String> ids) async {
    try {
      final prefs = await _getPrefs();
      return await prefs.setStringList(dismissedAlertsKey, ids.toList());
    } catch (error) {
      debugPrint('[BudgetFlow][Storage] Failed saving alerts: $error');
      return false;
    }
  }

  Future<bool> saveSettings(BudgetSettings settings) async {
    try {
      final prefs = await _getPrefs();
      return await prefs.setString(settingsKey, jsonEncode(settings.toJson()));
    } catch (error) {
      debugPrint('[BudgetFlow][Storage] Failed saving settings: $error');
      return false;
    }
  }

  Future<bool> clearAll() async {
    try {
      final prefs = await _getPrefs();
      await prefs.remove(transactionsKey);
      await prefs.remove(stashesKey);
      await prefs.remove(splitsKey);
      await prefs.remove(dismissedAlertsKey);
      await prefs.remove(settingsKey);
      return true;
    } catch (error) {
      debugPrint('[BudgetFlow][Storage] Failed clearing storage: $error');
      return false;
    }
  }

  Future<bool> _writeJsonList(
    String key,
    List<Map<String, dynamic>> payload,
  ) async {
    try {
      final prefs = await _getPrefs();
      return await prefs.setString(key, jsonEncode(payload));
    } catch (error) {
      debugPrint('[BudgetFlow][Storage] Failed writing $key: $error');
      return false;
    }
  }

  _DecodeListResult<T> _decodeList<T>(
    SharedPreferences prefs,
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = prefs.getString(key);
    if (raw == null || raw.trim().isEmpty) {
      return _DecodeListResult<T>(items: <T>[]);
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        debugPrint('[BudgetFlow][Storage] Expected list for $key');
        return _DecodeListResult<T>(items: <T>[], hadError: true);
      }
      final items = <T>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          items.add(fromJson(entry));
        }
      }
      return _DecodeListResult<T>(items: items);
    } catch (error) {
      debugPrint('[BudgetFlow][Storage] Corrupt JSON in $key: $error');
      prefs.setString('${key}_corrupt_backup', raw);
      return _DecodeListResult<T>(items: <T>[], hadError: true);
    }
  }
}

class _DecodeListResult<T> {
  const _DecodeListResult({
    required this.items,
    this.hadError = false,
  });

  final List<T> items;
  final bool hadError;
}
