import '../models/practice_session.dart';
import '../models/scenario.dart';

/// Suggests easier or harder scenarios based on completed exercises.
/// Never pressures the user — recommendations are always optional.
class PracticeRecommender {
  const PracticeRecommender();

  ScenarioDifficulty suggestedDifficulty({
    required ScenarioCategory category,
    required List<PracticeSession> sessions,
  }) {
    final completedInCategory =
        sessions.where((s) => s.category == category).toList();
    if (completedInCategory.isEmpty) {
      return ScenarioDifficulty.easy;
    }
    final avgConfidence = completedInCategory
            .map((s) => s.confidenceRating)
            .reduce((a, b) => a + b) /
        completedInCategory.length;
    if (avgConfidence >= 4.0 && completedInCategory.length >= 2) {
      return ScenarioDifficulty.stretch;
    }
    return ScenarioDifficulty.medium;
  }
}
