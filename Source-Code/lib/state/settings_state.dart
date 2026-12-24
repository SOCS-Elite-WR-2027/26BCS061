import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../services/settings_storage_service.dart';

/// Manages user preferences (text size, theme, speech mode, reminders).
class SettingsState extends ChangeNotifier {
  SettingsState({SettingsStorageService? storage})
      : _storage = storage ?? SettingsStorageService();

  final SettingsStorageService _storage;
  AppSettings _settings = AppSettings.defaults;
  bool _loaded = false;

  AppSettings get settings => _settings;
  bool get loaded => _loaded;
  double get textScale => _settings.textScale;
  bool get remindersEnabled => _settings.remindersEnabled;
  bool get spokenPracticeEnabled => _settings.spokenPracticeEnabled;
  TimeOfDay get reminderTime =>
      TimeOfDay(hour: _settings.reminderHour, minute: _settings.reminderMinute);

  ThemeMode get themeMode {
    switch (_settings.themeModeName) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> initialize() async {
    if (_loaded) return;
    _settings = await _storage.load();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final name = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      _ => 'system',
    };
    await _update(_settings.copyWith(themeModeName: name));
  }

  Future<void> setTextScale(double value) async {
    await _update(_settings.copyWith(textScale: value.clamp(0.9, 1.4)));
  }

  Future<void> setSpokenPracticeEnabled(bool value) async {
    await _update(_settings.copyWith(spokenPracticeEnabled: value));
  }

  Future<void> setRemindersEnabled(bool value) async {
    await _update(_settings.copyWith(remindersEnabled: value));
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    await _update(_settings.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    ));
  }

  Future<void> resetToDefaults() async {
    _settings = AppSettings.defaults;
    await _storage.clear();
    notifyListeners();
  }

  Future<void> _update(AppSettings next) async {
    _settings = next;
    await _storage.save(_settings);
    notifyListeners();
  }
}
