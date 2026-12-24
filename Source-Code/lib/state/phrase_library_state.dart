import 'package:flutter/foundation.dart';

import '../models/phrase_entry.dart';
import '../models/scenario_category.dart';
import '../services/phrase_library_repository.dart';

/// Manages bundled and personal phrases plus bookmarks in memory.
class PhraseLibraryState extends ChangeNotifier {
  PhraseLibraryState()
      : _entries = List.of(PhraseLibraryRepository.bundled);

  final List<PhraseEntry> _entries;
  int _nextPersonalId = 1;

  List<PhraseEntry> get entries => List.unmodifiable(_entries);

  List<PhraseEntry> filter({
    String query = '',
    ScenarioCategory? category,
    bool bookmarkedOnly = false,
    bool personalOnly = false,
  }) {
    return PhraseLibraryRepository.filter(
      _entries,
      query: query,
      category: category,
      bookmarkedOnly: bookmarkedOnly,
      personalOnly: personalOnly,
    );
  }

  void toggleBookmark(String id) {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index == -1) return;
    _entries[index] = _entries[index].copyWith(
      isBookmarked: !_entries[index].isBookmarked,
    );
    notifyListeners();
  }

  void addPersonalPhrase({
    required String text,
    required ScenarioCategory category,
    String note = '',
  }) {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;
    _entries.insert(
      0,
      PhraseEntry(
        id: 'personal_${_nextPersonalId++}',
        text: cleaned,
        category: category,
        note: note.trim().isEmpty
            ? 'Your own phrase, saved on this device.'
            : note.trim(),
        isPersonal: true,
        isBookmarked: true,
      ),
    );
    notifyListeners();
  }

  void updatePersonalPhrase(
    String id, {
    required String text,
    String note = '',
  }) {
    final index = _entries.indexWhere(
      (entry) => entry.id == id && entry.isPersonal,
    );
    if (index == -1 || text.trim().isEmpty) return;
    _entries[index] = _entries[index].copyWith(
      text: text.trim(),
      note: note.trim(),
    );
    notifyListeners();
  }

  void deletePersonalPhrase(String id) {
    final before = _entries.length;
    _entries.removeWhere(
      (entry) => entry.id == id && entry.isPersonal,
    );
    if (_entries.length < before) notifyListeners();
  }
}
