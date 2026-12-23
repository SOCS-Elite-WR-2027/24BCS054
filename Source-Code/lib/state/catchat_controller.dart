import 'package:flutter/material.dart';

import '../core/utils/date_utils.dart';
import '../data/enrichment_seed.dart';
import '../data/sample_logs_seed.dart';
import '../models/care_log_entry.dart';
import '../models/cat_profile.dart';
import '../models/enrichment_idea.dart';
import '../models/wellness_alert.dart';
import '../services/anomaly_detector_service.dart';
import '../services/local_storage_service.dart';

/// Root application state for CatChat.
class CatChatController extends ChangeNotifier {
  CatChatController(this._storage)
      : _profile = _storage.loadProfile(),
        _themeMode = _storage.loadThemeMode(),
        _logs = _storage.loadLogs(),
        _acknowledgedAlertIds = _storage.loadAcknowledgedAlertIds(),
        _enrichmentStates = _storage.loadEnrichmentStates();

  final LocalStorageService _storage;

  CatProfile _profile;
  ThemeMode _themeMode;
  List<CareLogEntry> _logs;
  Set<String> _acknowledgedAlertIds;
  Map<String, EnrichmentIdeaState> _enrichmentStates;
  int _selectedTabIndex = 0;

  CatProfile get profile => _profile;
  ThemeMode get themeMode => _themeMode;
  List<CareLogEntry> get logs => List<CareLogEntry>.unmodifiable(_logs);
  int get selectedTabIndex => _selectedTabIndex;

  bool get isOnboardingComplete => _profile.onboardingCompleted;

  String get catDisplayName {
    final trimmed = _profile.name.trim();
    return trimmed.isEmpty ? 'Your Cat' : trimmed;
  }

  void setSelectedTab(int index) {
    if (index == _selectedTabIndex) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String name,
    required int ageYears,
    required bool isIndoor,
    required int targetPlayMinutesPerDay,
    required int targetMealsPerDay,
    required int targetLitterVisitsPerDay,
    double? weightKg,
  }) async {
    _profile = _profile.copyWith(
      name: name.trim(),
      ageYears: ageYears,
      weightKg: weightKg,
      clearWeight: weightKg == null,
      isIndoor: isIndoor,
      targetPlayMinutesPerDay: targetPlayMinutesPerDay,
      targetMealsPerDay: targetMealsPerDay,
      targetLitterVisitsPerDay: targetLitterVisitsPerDay,
      onboardingCompleted: true,
    );
    _selectedTabIndex = 0;
    await _storage.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> updateProfile(CatProfile updated) async {
    _profile = updated;
    await _storage.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    await _storage.saveThemeMode(mode);
    notifyListeners();
  }

  Future<void> resetOnboarding() async {
    _profile = _profile.copyWith(onboardingCompleted: false);
    _selectedTabIndex = 0;
    await _storage.saveProfile(_profile);
    notifyListeners();
  }

  // --- Daily tracker helpers ---

  List<CareLogEntry> logsForDay(DateTime day, {CareLogType? type}) {
    return _logs.where((entry) {
      final matchesDay = AppDateUtils.isSameDay(entry.timestamp, day);
      final matchesType = type == null || entry.type == type;
      return matchesDay && matchesType;
    }).toList();
  }

  int playMinutesForDay(DateTime day) {
    return logsForDay(day, type: CareLogType.play).fold<int>(
      0,
      (sum, entry) => sum + (entry.durationMinutes ?? 0),
    );
  }

  int mealsCountForDay(DateTime day) =>
      logsForDay(day, type: CareLogType.feeding).length;

  int litterVisitsForDay(DateTime day) =>
      logsForDay(day, type: CareLogType.litter).length;

  int get todayPlayMinutes => playMinutesForDay(DateTime.now());
  int get todayMealsCount => mealsCountForDay(DateTime.now());
  int get todayLitterVisitsCount => litterVisitsForDay(DateTime.now());

  List<int> dailyTotalsForLastDays(
    CareLogType type, {
    int days = 7,
    DateTime? endDate,
  }) {
    final dayList = AppDateUtils.lastNDays(days, endDate: endDate);
    return dayList.map((day) {
      return switch (type) {
        CareLogType.play => playMinutesForDay(day),
        CareLogType.feeding => mealsCountForDay(day),
        CareLogType.litter => litterVisitsForDay(day),
      };
    }).toList();
  }

  Future<void> addLog(CareLogEntry entry) async {
    _logs = <CareLogEntry>[entry, ..._logs]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _storage.saveLogs(_logs);
    notifyListeners();
  }

  Future<void> updateLog(CareLogEntry updated) async {
    _logs = _logs
        .map((entry) => entry.id == updated.id ? updated : entry)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _storage.saveLogs(_logs);
    notifyListeners();
  }

  Future<CareLogEntry?> deleteLog(String id) async {
    final index = _logs.indexWhere((entry) => entry.id == id);
    if (index == -1) return null;
    final removed = _logs[index];
    _logs = <CareLogEntry>[
      ..._logs.sublist(0, index),
      ..._logs.sublist(index + 1),
    ];
    await _storage.saveLogs(_logs);
    notifyListeners();
    return removed;
  }

  Future<void> restoreLog(CareLogEntry entry) async {
    if (_logs.any((item) => item.id == entry.id)) return;
    await addLog(entry);
  }

  // --- Wellness alerts ---

  List<WellnessAlert> get activeAlerts => AnomalyDetectorService.analyze(
        logs: _logs,
        profile: _profile,
        acknowledgedIds: _acknowledgedAlertIds,
      );

  List<WellnessAlert> get unacknowledgedActionableAlerts => activeAlerts
      .where((alert) => alert.isActionable && !alert.acknowledged)
      .toList();

  int get actionableAlertCount => unacknowledgedActionableAlerts.length;

  WellnessAlert? get topActionableAlert {
    final list = unacknowledgedActionableAlerts;
    return list.isEmpty ? null : list.first;
  }

  Future<void> toggleAlertAcknowledged(String alertId) async {
    final next = <String>{..._acknowledgedAlertIds};
    if (next.contains(alertId)) {
      next.remove(alertId);
    } else {
      next.add(alertId);
    }
    _acknowledgedAlertIds = next;
    await _storage.saveAcknowledgedAlertIds(_acknowledgedAlertIds);
    notifyListeners();
  }

  // --- DIY enrichment tracking ---

  EnrichmentIdeaState enrichmentStateFor(String ideaId) =>
      _enrichmentStates[ideaId] ?? const EnrichmentIdeaState();

  bool isIdeaFavorite(String ideaId) => enrichmentStateFor(ideaId).isFavorite;

  int ideaTimesCompleted(String ideaId) =>
      enrichmentStateFor(ideaId).timesCompleted;

  int get favoriteIdeaCount =>
      _enrichmentStates.values.where((state) => state.isFavorite).length;

  int get totalEnrichmentCompleted => _enrichmentStates.values
      .fold<int>(0, (sum, state) => sum + state.timesCompleted);

  EnrichmentIdea get featuredEnrichmentIdea {
    return enrichmentSeed.firstWhere(
      (idea) => ideaTimesCompleted(idea.id) == 0,
      orElse: () => enrichmentSeed.first,
    );
  }

  Future<void> toggleIdeaFavorite(String ideaId) async {
    final current = enrichmentStateFor(ideaId);
    _enrichmentStates = <String, EnrichmentIdeaState>{
      ..._enrichmentStates,
      ideaId: current.copyWith(isFavorite: !current.isFavorite),
    };
    await _storage.saveEnrichmentStates(_enrichmentStates);
    notifyListeners();
  }

  Future<void> markIdeaTried(String ideaId) async {
    final current = enrichmentStateFor(ideaId);
    _enrichmentStates = <String, EnrichmentIdeaState>{
      ..._enrichmentStates,
      ideaId: current.copyWith(timesCompleted: current.timesCompleted + 1),
    };
    await _storage.saveEnrichmentStates(_enrichmentStates);
    notifyListeners();
  }

  // --- Local data management ---

  Future<void> loadSampleData({DateTime? now}) async {
    _logs = buildSampleLogs(now: now);
    _acknowledgedAlertIds = <String>{};
    await _storage.saveLogs(_logs);
    await _storage.saveAcknowledgedAlertIds(_acknowledgedAlertIds);
    notifyListeners();
  }

  Future<void> clearAllLogs() async {
    _logs = <CareLogEntry>[];
    _acknowledgedAlertIds = <String>{};
    await _storage.saveLogs(_logs);
    await _storage.saveAcknowledgedAlertIds(_acknowledgedAlertIds);
    notifyListeners();
  }

  Future<void> resetAllData() async {
    await _storage.clearAll();
    _profile = CatProfile.initial();
    _themeMode = ThemeMode.system;
    _logs = <CareLogEntry>[];
    _acknowledgedAlertIds = <String>{};
    _enrichmentStates = <String, EnrichmentIdeaState>{};
    _selectedTabIndex = 0;
    notifyListeners();
  }

  String exportDataJson() => _storage.exportSnapshotJson();
}
