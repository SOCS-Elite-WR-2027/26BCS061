import '../models/completed_exercise.dart';
import '../models/practice_goal.dart';
import '../models/scenario.dart';
import '../models/scenario_category.dart';

/// How a suggested scenario relates to the user's recent practice.
enum DifficultyAdjustment {
  repeat('Repeat'),
  easier('Easier'),
  same('Similar'),
  harder('A little harder');

  const DifficultyAdjustment(this.label);

  final String label;
}

/// One pressure-free scenario suggestion with a plain-English reason.
class ScenarioRecommendation {
  const ScenarioRecommendation({
    required this.scenario,
    required this.adjustment,
    required this.reason,
  });

  final Scenario scenario;
  final DifficultyAdjustment adjustment;
  final String reason;
}

/// Pure-Dart adaptive practice logic.
///
/// Uses user-selected goals and completed exercises to offer easier, similar,
/// harder, or repeat suggestions. Never scores the user or blocks any scenario.
abstract final class AdaptivePracticeService {
  /// Returns ordered suggestions: a repeat of a difficult conversation first
  /// (when applicable), then a goal-matched next step, plus easier and harder
  /// alternatives so the user always stays in control.
  static List<ScenarioRecommendation> recommend({
    required List<Scenario> scenarios,
    Set<PracticeGoal> goals = const {},
    List<CompletedExercise> history = const [],
    ScenarioCategory? category,
    int limit = 4,
  }) {
    if (scenarios.isEmpty) return const [];

    final targetCategories = <ScenarioCategory>{
      if (category != null) category,
      for (final goal in goals)
        if (goal.category != null) goal.category!,
    };

    final pool = scenarios.where((scenario) {
      if (targetCategories.isEmpty) return true;
      return targetCategories.contains(scenario.category);
    }).toList();
    if (pool.isEmpty) pool.addAll(scenarios);

    final byId = {for (final s in scenarios) s.id: s};
    final sortedHistory = [...history]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    final recommendations = <ScenarioRecommendation>[];
    final usedIds = <String>{};

    void add(Scenario scenario, DifficultyAdjustment adjustment, String reason) {
      if (usedIds.contains(scenario.id) || recommendations.length >= limit) {
        return;
      }
      usedIds.add(scenario.id);
      recommendations.add(
        ScenarioRecommendation(
          scenario: scenario,
          adjustment: adjustment,
          reason: reason,
        ),
      );
    }

    // 1. Prefer repeating a conversation the user marked difficult.
    for (final entry in sortedHistory) {
      if (!entry.foundDifficult) continue;
      final scenario = byId[entry.scenarioId];
      if (scenario == null) continue;
      add(
        scenario,
        DifficultyAdjustment.repeat,
        'You can repeat this one at your own pace, or pick something else.',
      );
      break;
    }

    // 2. Suggest a next step based on the most recent completed exercise.
    final latest = sortedHistory.isEmpty ? null : sortedHistory.first;
    final latestScenario =
        latest == null ? null : byId[latest.scenarioId];
    final difficultyOrder = [
      ScenarioDifficulty.gentle,
      ScenarioDifficulty.moderate,
      ScenarioDifficulty.challenging,
    ];

    if (latestScenario == null) {
      for (final scenario in pool) {
        if (scenario.difficulty == ScenarioDifficulty.gentle) {
          add(
            scenario,
            DifficultyAdjustment.easier,
            'A gentle place to start. No pressure to be perfect.',
          );
          break;
        }
      }
    } else {
      final currentIndex =
          difficultyOrder.indexOf(latestScenario.difficulty);
      final nextDifficulty = currentIndex < difficultyOrder.length - 1
          ? difficultyOrder[currentIndex + 1]
          : ScenarioDifficulty.challenging;

      final harder = pool.where(
        (s) => s.difficulty == nextDifficulty,
      );
      if (harder.isNotEmpty) {
        add(
          harder.first,
          DifficultyAdjustment.harder,
          'A little more challenge when you feel ready, based on what you finished.',
        );
      }
      final similar = pool.where(
        (s) => s.difficulty == latestScenario.difficulty,
      );
      if (similar.isNotEmpty) {
        add(
          similar.first,
          DifficultyAdjustment.same,
          'Similar to your last conversation, with a fresh situation.',
        );
      }
    }

    // 3. Always include an easier option and other goal-matched scenarios.
    for (final level in difficultyOrder) {
      for (final scenario in pool) {
        if (scenario.difficulty == level) {
          add(
            scenario,
            level == ScenarioDifficulty.gentle
                ? DifficultyAdjustment.easier
                : DifficultyAdjustment.same,
            'Another option you can choose any time.',
          );
        }
      }
    }

    // 4. Top up from the full catalogue if needed.
    for (final scenario in scenarios) {
      add(
        scenario,
        DifficultyAdjustment.same,
        'A different situation if you would like a change.',
      );
    }

    return recommendations;
  }

  /// Returns exercises the user marked as difficult, most recent first.
  static List<CompletedExercise> difficultExercises(
    List<CompletedExercise> history,
  ) {
    final difficult = history.where((e) => e.foundDifficult).toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return difficult;
  }

  /// Returns a gentle, observable hint for a scenario.
  ///
  /// Calling with a higher [step] reveals a slightly more specific hint,
  /// without judging the user or giving a single "correct" answer.
  static String hintFor(
    String scenarioId, {
    required List<Scenario> scenarios,
    int step = 0,
  }) {
    final scenario = scenarios.where((s) => s.id == scenarioId).firstOrNull;
    final goal = scenario?.learningGoal ??
        'Choose words that feel calm, clear, and respectful.';

    const generalHints = [
      'Try a short sentence that names what you can or cannot do.',
      'You do not need to over-explain or apologise more than once.',
      'It is fine to repeat your limit calmly instead of debating.',
    ];

    if (step <= 0) return 'Focus: $goal';
    return '${generalHints[(step - 1) % generalHints.length]} Focus: $goal';
  }
}
