import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

/// Offline-first local storage for user preferences.
class SettingsStorageService {
  SettingsStorageService({SharedPreferences? prefs}) : _prefs = prefs;

  static const String storageKey = 'boundary_buddy_settings_v1';

  SharedPreferences? _prefs;
  AppSettings _cache = AppSettings.defaults;

  Future<AppSettings> load() async {
    final prefs = _prefs ?? await _safeGetInstance();
    _prefs = prefs;
    if (prefs == null) return _cache;

    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return _cache;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _cache = AppSettings.fromJson(decoded);
    } catch (_) {
      _cache = AppSettings.defaults;
    }
    return _cache;
  }

  Future<void> save(AppSettings settings) async {
    _cache = settings;
    final prefs = _prefs ?? await _safeGetInstance();
    _prefs = prefs;
    if (prefs == null) return;
    await prefs.setString(storageKey, jsonEncode(settings.toJson()));
  }

  Future<void> clear() async {
    _cache = AppSettings.defaults;
    final prefs = _prefs ?? await _safeGetInstance();
    _prefs = prefs;
    if (prefs == null) return;
    await prefs.remove(storageKey);
  }

  Future<SharedPreferences?> _safeGetInstance() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }
}
