import 'practice_builder_options.dart';
import 'practice_goal.dart';
import 'scenario.dart';

/// A locally generated, editable practice session built from approved templates.
class PersonalPracticeSession {
  const PersonalPracticeSession({
    required this.id,
    required this.title,
    required this.setting,
    required this.goal,
    required this.difficulty,
    required this.partnerName,
    required this.context,
    required this.learningGoal,
    required this.openingPrompt,
    required this.followUpBeats,
    required this.closingNote,
    this.isEdited = false,
  });

  final String id;
  final String title;
  final PracticeSetting setting;
  final PracticeGoal goal;
  final ScenarioDifficulty difficulty;
  final String partnerName;
  final String context;
  final String learningGoal;
  final String openingPrompt;
  final List<String> followUpBeats;
  final String closingNote;
  final bool isEdited;

  /// Converts the edited session into a [Scenario] for the existing engine.
  Scenario toScenario() => Scenario(
        id: id,
        title: title,
        category: goal.category ?? setting.defaultCategory,
        difficulty: difficulty,
        context: context,
        learningGoal: learningGoal,
        estimatedMinutes: 3 + followUpBeats.length,
        startNodeId: '${id}_start',
      );

  PersonalPracticeSession copyWith({
    String? title,
    String? partnerName,
    String? context,
    String? learningGoal,
    String? openingPrompt,
    List<String>? followUpBeats,
    String? closingNote,
  }) {
    return PersonalPracticeSession(
      id: id,
      title: title ?? this.title,
      setting: setting,
      goal: goal,
      difficulty: difficulty,
      partnerName: partnerName ?? this.partnerName,
      context: context ?? this.context,
      learningGoal: learningGoal ?? this.learningGoal,
      openingPrompt: openingPrompt ?? this.openingPrompt,
      followUpBeats: followUpBeats ?? List.of(this.followUpBeats),
      closingNote: closingNote ?? this.closingNote,
      isEdited: true,
    );
  }
}
