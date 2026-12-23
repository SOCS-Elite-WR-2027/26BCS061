import 'package:flutter/foundation.dart';

import '../models/practice_record.dart';
import '../models/scenario_category.dart';
import '../services/progress_storage_service.dart';
import '../services/progress_summary_service.dart';

/// Loads and updates locally stored practice participation records.
class ProgressState extends ChangeNotifier {
  ProgressState({ProgressStorageService? storage})
      : _storage = storage ?? ProgressStorageService();

  final ProgressStorageService _storage;
  final List<PracticeRecord> _records = [];
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<PracticeRecord> get records => List.unmodifiable(_records);
  PracticeProgressOverview get overview =>
      ProgressSummaryService.overview(_records);

  List<WeeklyPracticeSummary> weeklySummaries({int weeks = 4}) =>
      ProgressSummaryService.weeklySummaries(_records, weeks: weeks);

  Future<void> initialize() async {
    if (_loaded) return;
    final stored = await _storage.load();
    _records
      ..clear()
      ..addAll(stored);
    _loaded = true;
    notifyListeners();
  }

  Future<void> recordSession({
    required String scenarioId,
    required String scenarioTitle,
    required ScenarioCategory category,
    int? confidenceRating,
    String reflectionNote = '',
    String takeaway = '',
  }) async {
    _records.add(
      PracticeRecord(
        scenarioId: scenarioId,
        scenarioTitle: scenarioTitle,
        category: category,
        completedAt: DateTime.now(),
        confidenceRating: confidenceRating,
        reflectionNote: reflectionNote,
        takeaway: takeaway,
      ),
    );
    await _persist();
  }

  Future<void> setConfidence(String scenarioId, int? rating) async {
    final index = _records.lastIndexWhere((r) => r.scenarioId == scenarioId);
    if (index == -1) return;
    final existing = _records[index];
    _records[index] = PracticeRecord(
      scenarioId: existing.scenarioId,
      scenarioTitle: existing.scenarioTitle,
      category: existing.category,
      completedAt: existing.completedAt,
      confidenceRating: rating,
      reflectionNote: existing.reflectionNote,
      takeaway: existing.takeaway,
    );
    await _persist();
  }

  /// Clears locally stored practice history. This does not affect the rest of
  /// the app and there is no "lost streak" penalty.
  Future<void> resetProgress() async {
    _records.clear();
    await _persist();
  }

  Future<void> _persist() async {
    await _storage.save(_records);
    notifyListeners();
  }
}
