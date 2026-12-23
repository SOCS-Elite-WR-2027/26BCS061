import 'scenario_category.dart';

/// User-selected goals that guide adaptive practice suggestions.
///
/// Goals are gentle preferences, never requirements or scores.
enum PracticeGoal {
  buildConfidence(
    id: 'build_confidence',
    label: 'Build confidence',
    description: 'Start with short, gentle conversations at your own pace.',
    category: null,
  ),
  sayNoClearly(
    id: 'say_no_clearly',
    label: 'Say no clearly',
    description: 'Practise polite, direct refusals without over-explaining.',
    category: ScenarioCategory.sayingNo,
  ),
  askForHelp(
    id: 'ask_for_help',
    label: 'Ask for help',
    description: 'Practise naming what you need and requesting support early.',
    category: ScenarioCategory.askingForHelp,
  ),
  stayCalmUnderPressure(
    id: 'stay_calm_under_pressure',
    label: 'Stay calm under pressure',
    description: 'Practise repeating your boundary when someone keeps pushing.',
    category: ScenarioCategory.handlingPushyPeople,
  );

  const PracticeGoal({
    required this.id,
    required this.label,
    required this.description,
    required this.category,
  });

  final String id;
  final String label;
  final String description;
  final ScenarioCategory? category;
}
