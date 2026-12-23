import 'package:flutter/material.dart';

import '../models/cat_profile.dart';
import '../services/local_storage_service.dart';

/// Root application state for CatChat (Milestone 1).
class CatChatController extends ChangeNotifier {
  CatChatController(this._storage)
      : _profile = _storage.loadProfile(),
        _themeMode = _storage.loadThemeMode();

  final LocalStorageService _storage;

  CatProfile _profile;
  ThemeMode _themeMode;
  int _selectedTabIndex = 0;

  CatProfile get profile => _profile;
  ThemeMode get themeMode => _themeMode;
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
}
