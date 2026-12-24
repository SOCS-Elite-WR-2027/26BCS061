/// Categories of boundary-setting practice offered by BoundaryBuddy.
enum ScenarioCategory {
  sayingNo,
  askingForHelp,
  respondingToPressure,
}

extension ScenarioCategoryLabel on ScenarioCategory {
  String get label {
    switch (this) {
      case ScenarioCategory.sayingNo:
        return 'Saying No';
      case ScenarioCategory.askingForHelp:
        return 'Asking for Help';
      case ScenarioCategory.respondingToPressure:
        return 'Responding to Pressure';
    }
  }
}

/// Relative comfort/difficulty level for a scenario.
enum ScenarioDifficulty {
  easy,
  medium,
  stretch,
}

/// Represents a single practiseable boundary scenario.
class Scenario {
  const Scenario({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.summary,
    required this.learningGoal,
    required this.startNodeId,
    required this.samplePhrasing,
  });

  final String id;
  final String title;
  final ScenarioCategory category;
  final ScenarioDifficulty difficulty;
  final String summary;
  final String learningGoal;
  final String startNodeId;
  final String samplePhrasing;
}
