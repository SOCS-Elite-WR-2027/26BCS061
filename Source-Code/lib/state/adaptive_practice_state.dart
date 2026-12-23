import 'package:flutter/foundation.dart';

import '../models/completed_exercise.dart';
import '../models/practice_goal.dart';
import '../models/scenario.dart';
import '../models/scenario_category.dart';
import '../services/adaptive_practice_service.dart';

/// Holds user-selected goals, completed exercises, and the current hint for
/// pressure-free adaptive practice suggestions.
class AdaptivePracticeState extends ChangeNotifier {
  AdaptivePracticeState({required this.scenarios});

  final List<Scenario> scenarios;
  final Set<PracticeGoal> _goals = {};
  final List<CompletedExercise> _history = [];
  String? _hintScenarioId;
  int _hintStep = 0;
  String? _hintText;

  Set<PracticeGoal> get goals => Set.unmodifiable(_goals);
  List<CompletedExercise> get history => List.unmodifiable(_history);
  String? get hintText => _hintText;

  List<ScenarioRecommendation> recommendations({
    ScenarioCategory? category,
    int limit = 4,
  }) {
    return AdaptivePracticeService.recommend(
      scenarios: scenarios,
      goals: _goals,
      history: _history,
      category: category,
      limit: limit,
    );
  }

  List<CompletedExercise> get difficultExercises =>
      AdaptivePracticeService.difficultExercises(_history);

  void toggleGoal(PracticeGoal goal) {
    if (!_goals.remove(goal)) {
      _goals.add(goal);
    }
    _clearHint();
    notifyListeners();
  }

  /// Records a finished exercise. Repeats of the same scenario update the
  /// existing entry's difficulty flag instead of creating pressure to perform.
  void recordCompletion({
    required String scenarioId,
    required DateTime completedAt,
    bool foundDifficult = false,
    int hintsUsed = 0,
  }) {
    final index = _history.indexWhere((e) => e.scenarioId == scenarioId);
    if (index == -1) {
      _history.add(
        CompletedExercise(
          scenarioId: scenarioId,
          completedAt: completedAt,
          foundDifficult: foundDifficult,
          hintsUsed: hintsUsed,
          repeatCount: 0,
        ),
      );
    } else {
      final existing = _history[index];
      _history[index] = existing.copyWith(
        completedAt: completedAt,
        foundDifficult: foundDifficult || existing.foundDifficult,
        hintsUsed: existing.hintsUsed + hintsUsed,
        repeatCount: existing.repeatCount + 1,
      );
    }
    _clearHint();
    notifyListeners();
  }

  /// Marks whether a completed scenario felt difficult, so it can be offered
  /// again gently without scoring or penalising the user.
  void setDifficult(String scenarioId, {required bool difficult}) {
    final index = _history.indexWhere((e) => e.scenarioId == scenarioId);
    if (index == -1) return;
    _history[index] = _history[index].copyWith(foundDifficult: difficult);
    notifyListeners();
  }

  /// Shows a hint or reveals one slightly more specific step on repeat taps.
  void requestHint(String scenarioId) {
    if (_hintScenarioId != scenarioId) {
      _hintScenarioId = scenarioId;
      _hintStep = 0;
    } else {
      _hintStep += 1;
    }
    _hintText = AdaptivePracticeService.hintFor(
      scenarioId,
      scenarios: scenarios,
      step: _hintStep,
    );
    notifyListeners();
  }

  void clearHint() {
    if (_hintText == null) return;
    _clearHint();
    notifyListeners();
  }

  void _clearHint() {
    _hintScenarioId = null;
    _hintStep = 0;
    _hintText = null;
  }
}
