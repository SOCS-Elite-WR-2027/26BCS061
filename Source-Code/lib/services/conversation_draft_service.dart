import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Minimal local draft for an in-progress conversation so interrupted sessions
/// can be recovered. Stores only the current draft (not a history).
class ConversationDraftService {
  ConversationDraftService({SharedPreferences? prefs}) : _prefs = prefs;

  static const String storageKey = 'boundary_buddy_conversation_draft_v1';
  SharedPreferences? _prefs;

  Future<Map<String, dynamic>?> load() async {
    final prefs = _prefs ?? await _safe();
    _prefs = prefs;
    if (prefs == null) return null;
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      await prefs.remove(storageKey);
    }
    return null;
  }

  Future<void> save(Map<String, dynamic> draft) async {
    final prefs = _prefs ?? await _safe();
    _prefs = prefs;
    if (prefs == null) return;
    await prefs.setString(storageKey, jsonEncode(draft));
  }

  Future<void> clear() async {
    final prefs = _prefs ?? await _safe();
    _prefs = prefs;
    if (prefs == null) return;
    await prefs.remove(storageKey);
  }

  Future<SharedPreferences?> _safe() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }
}
