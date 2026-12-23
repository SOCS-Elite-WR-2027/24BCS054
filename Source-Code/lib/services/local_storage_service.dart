import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/care_log_entry.dart';
import '../models/cat_profile.dart';
import '../models/enrichment_idea.dart';

/// Offline-first JSON persistence backed by SharedPreferences.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    final service = LocalStorageService(prefs);
    await service._ensureSchemaVersion();
    return service;
  }

  Future<void> _ensureSchemaVersion() async {
    final stored = _prefs.getInt(AppConstants.schemaVersionKey);
    if (stored != AppConstants.storageSchemaVersion) {
      await _prefs.setInt(
        AppConstants.schemaVersionKey,
        AppConstants.storageSchemaVersion,
      );
    }
  }

  CatProfile loadProfile() {
    final raw = _prefs.getString(AppConstants.profileKey);
    if (raw == null || raw.isEmpty) {
      return CatProfile.initial();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return CatProfile.fromJson(decoded);
      }
    } catch (_) {
      // Fall back to default profile if stored JSON is corrupted.
    }
    return CatProfile.initial();
  }

  Future<void> saveProfile(CatProfile profile) async {
    await _prefs.setString(
      AppConstants.profileKey,
      jsonEncode(profile.toJson()),
    );
  }

  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(AppConstants.themeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(AppConstants.themeModeKey, value);
  }

  List<CareLogEntry> loadLogs() {
    final raw = _prefs.getString(AppConstants.logsKey);
    if (raw == null || raw.isEmpty) {
      return <CareLogEntry>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List<dynamic>) {
        final logs = <CareLogEntry>[];
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            try {
              logs.add(CareLogEntry.fromJson(item));
            } catch (_) {
              // Skip any malformed single row instead of losing valid logs.
            }
          }
        }
        logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        return logs;
      }
    } catch (_) {
      // Fall back to empty list if stored JSON is corrupted.
    }
    return <CareLogEntry>[];
  }

  Future<void> saveLogs(List<CareLogEntry> logs) async {
    final payload = logs.map((entry) => entry.toJson()).toList();
    await _prefs.setString(AppConstants.logsKey, jsonEncode(payload));
  }

  Set<String> loadAcknowledgedAlertIds() {
    final raw = _prefs.getString(AppConstants.alertsAckKey);
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List<dynamic>) {
        return decoded.whereType<String>().toSet();
      }
    } catch (_) {
      // Fall back to empty set if stored JSON is corrupted.
    }
    return <String>{};
  }

  Future<void> saveAcknowledgedAlertIds(Set<String> ids) async {
    await _prefs.setString(
      AppConstants.alertsAckKey,
      jsonEncode(ids.toList()),
    );
  }

  Map<String, EnrichmentIdeaState> loadEnrichmentStates() {
    final raw = _prefs.getString(AppConstants.enrichmentStateKey);
    if (raw == null || raw.isEmpty) return <String, EnrichmentIdeaState>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final result = <String, EnrichmentIdeaState>{};
        decoded.forEach((key, value) {
          if (value is Map<String, dynamic>) {
            result[key] = EnrichmentIdeaState.fromJson(value);
          }
        });
        return result;
      }
    } catch (_) {
      // Fall back to empty state map if stored JSON is corrupted.
    }
    return <String, EnrichmentIdeaState>{};
  }

  Future<void> saveEnrichmentStates(
    Map<String, EnrichmentIdeaState> states,
  ) async {
    final payload = <String, dynamic>{};
    states.forEach((key, value) {
      payload[key] = value.toJson();
    });
    await _prefs.setString(
      AppConstants.enrichmentStateKey,
      jsonEncode(payload),
    );
  }

  String exportSnapshotJson() {
    final payload = <String, dynamic>{
      'schemaVersion': AppConstants.storageSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': loadProfile().toJson(),
      'themeMode': loadThemeMode().name,
      'logs': loadLogs().map((entry) => entry.toJson()).toList(),
      'acknowledgedAlertIds': loadAcknowledgedAlertIds().toList(),
      'enrichmentStates': loadEnrichmentStates().map(
        (key, value) => MapEntry<String, dynamic>(key, value.toJson()),
      ),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<void> clearAll() async {
    await _prefs.remove(AppConstants.profileKey);
    await _prefs.remove(AppConstants.themeModeKey);
    await _prefs.remove(AppConstants.logsKey);
    await _prefs.remove(AppConstants.alertsAckKey);
    await _prefs.remove(AppConstants.enrichmentStateKey);
    await _ensureSchemaVersion();
  }
}
