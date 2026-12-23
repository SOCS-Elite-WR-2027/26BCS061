import 'scenario_category.dart';

/// Difficulty level describing how persistent the role-play partner is.
enum ScenarioDifficulty {
  gentle(label: 'Gentle'),
  moderate(label: 'Moderate'),
  challenging(label: 'Challenging');

  const ScenarioDifficulty({required this.label});

  final String label;
}

/// Pure Dart model describing a single BoundaryBuddy practice scenario.
class Scenario {
  const Scenario({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.context,
    required this.learningGoal,
    required this.estimatedMinutes,
    required this.startNodeId,
  });

  final String id;
  final String title;
  final ScenarioCategory category;
  final ScenarioDifficulty difficulty;
  final String context;
  final String learningGoal;
  final int estimatedMinutes;
  final String startNodeId;
}
