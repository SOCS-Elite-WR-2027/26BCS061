import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/practice_record.dart';

/// Offline-first local storage for completed practice records.
///
/// Falls back to in-memory caching if platform storage is unavailable so the
/// app never crashes on unsupported environments.
class ProgressStorageService {
  ProgressStorageService({SharedPreferences? prefs}) : _prefs = prefs;

  static const String storageKey = 'boundary_buddy_progress_v1';

  SharedPreferences? _prefs;
  List<PracticeRecord> _cache = [];

  Future<List<PracticeRecord>> load() async {
    final prefs = _prefs ?? await _safeGetInstance();
    _prefs = prefs;
    if (prefs == null) return List.unmodifiable(_cache);

    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      _cache = [];
      return const [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _cache = decoded
          .whereType<Map<String, dynamic>>()
          .map(PracticeRecord.fromJson)
          .whereType<PracticeRecord>()
          .toList();
    } catch (_) {
      _cache = [];
    }
    return List.unmodifiable(_cache);
  }

  Future<void> save(List<PracticeRecord> records) async {
    _cache = List.of(records);
    final prefs = _prefs ?? await _safeGetInstance();
    _prefs = prefs;
    if (prefs == null) return;
    final encoded = jsonEncode(records.map((r) => r.toJson()).toList());
    await prefs.setString(storageKey, encoded);
  }

  Future<SharedPreferences?> _safeGetInstance() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }
}
