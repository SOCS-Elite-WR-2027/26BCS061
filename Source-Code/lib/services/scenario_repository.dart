import '../models/scenario.dart';
import '../models/scenario_category.dart';

/// Offline bundled repository of BoundaryBuddy practice scenarios.
class ScenarioRepository {
  const ScenarioRepository();

  static const List<Scenario> _scenarios = [
    // Saying No
    Scenario(
      id: 'no_extra_shift',
      title: 'Declining a last-minute extra shift',
      category: ScenarioCategory.sayingNo,
      difficulty: ScenarioDifficulty.gentle,
      context:
          'A teammate messages you on your day off asking if you can cover their shift tonight.',
      learningGoal: 'Say no clearly and kindly without inventing an excuse.',
      estimatedMinutes: 3,
      startNodeId: 'shift_start',
    ),
    Scenario(
      id: 'no_group_work',
      title: 'Saying no to taking over a group task',
      category: ScenarioCategory.sayingNo,
      difficulty: ScenarioDifficulty.moderate,
      context:
          'A classmate asks you to finish their slides the night before the presentation.',
      learningGoal: 'Keep responsibility balanced while staying respectful.',
      estimatedMinutes: 4,
      startNodeId: 'group_start',
    ),
    Scenario(
      id: 'no_weekend_plans',
      title: 'Turning down weekend plans when tired',
      category: ScenarioCategory.sayingNo,
      difficulty: ScenarioDifficulty.gentle,
      context:
          'A friend invites you to a busy gathering after a draining week.',
      learningGoal: 'Protect your rest time without apologising repeatedly.',
      estimatedMinutes: 3,
      startNodeId: 'weekend_start',
    ),

    // Asking for Help
    Scenario(
      id: 'help_deadline',
      title: 'Asking for a deadline extension',
      category: ScenarioCategory.askingForHelp,
      difficulty: ScenarioDifficulty.gentle,
      context:
          'You have fallen behind on a project and need two extra days to do it well.',
      learningGoal: 'Ask early, state what you need, and offer a clear plan.',
      estimatedMinutes: 3,
      startNodeId: 'deadline_start',
    ),
    Scenario(
      id: 'help_clarify',
      title: 'Asking a manager to clarify priorities',
      category: ScenarioCategory.askingForHelp,
      difficulty: ScenarioDifficulty.moderate,
      context:
          'You have three urgent tasks and cannot finish all of them today.',
      learningGoal: 'Request support in prioritising without sounding overwhelmed.',
      estimatedMinutes: 4,
      startNodeId: 'priority_start',
    ),
    Scenario(
      id: 'help_friend',
      title: 'Asking a friend for emotional support',
      category: ScenarioCategory.askingForHelp,
      difficulty: ScenarioDifficulty.gentle,
      context:
          'You have had a rough day and want someone to listen rather than fix it.',
      learningGoal: 'Name the kind of support that would help most right now.',
      estimatedMinutes: 3,
      startNodeId: 'friend_start',
    ),

    // Handling Pushy People
    Scenario(
      id: 'pressure_guilt',
      title: 'Responding to guilt-tripping after saying no',
      category: ScenarioCategory.handlingPushyPeople,
      difficulty: ScenarioDifficulty.challenging,
      context:
          'You already said no to lending money, and the person says a real friend would help.',
      learningGoal: 'Repeat your boundary calmly without getting pulled into an argument.',
      estimatedMinutes: 5,
      startNodeId: 'guilt_start',
    ),
    Scenario(
      id: 'pressure_repeat',
      title: 'Holding firm when asked a second time',
      category: ScenarioCategory.handlingPushyPeople,
      difficulty: ScenarioDifficulty.moderate,
      context:
          'A colleague pushes again after you declined to stay late for a non-urgent task.',
      learningGoal: 'Use the calm broken-record technique to stay consistent.',
      estimatedMinutes: 4,
      startNodeId: 'repeat_start',
    ),
    Scenario(
      id: 'pressure_interrupt',
      title: 'Handling someone who talks over you',
      category: ScenarioCategory.handlingPushyPeople,
      difficulty: ScenarioDifficulty.challenging,
      context:
          'During a discussion, someone interrupts every time you try to share your point.',
      learningGoal: 'Reclaim the floor politely and finish your thought.',
      estimatedMinutes: 4,
      startNodeId: 'interrupt_start',
    ),
  ];

  static final List<Scenario> _validScenarios =
      List.unmodifiable(_scenarios.where(_isValid));

  /// Number of bundled scenarios skipped due to invalid data.
  int get invalidScenarioCount => _scenarios.length - _validScenarios.length;

  List<Scenario> getAll() => _validScenarios;

  List<Scenario> filter({
    String query = '',
    ScenarioCategory? category,
    Set<String> skippedIds = const {},
  }) {
    final normalized = query.trim().toLowerCase();
    return _validScenarios.where((scenario) {
      if (skippedIds.contains(scenario.id)) return false;
      if (category != null && scenario.category != category) return false;
      if (normalized.isEmpty) return true;
      return scenario.title.toLowerCase().contains(normalized) ||
          scenario.context.toLowerCase().contains(normalized) ||
          scenario.learningGoal.toLowerCase().contains(normalized) ||
          scenario.category.title.toLowerCase().contains(normalized);
    }).toList();
  }

  /// Defensive validation so invalid/broken bundled data is skipped safely.
  static bool _isValid(Scenario scenario) {
    return scenario.id.trim().isNotEmpty &&
        scenario.title.trim().isNotEmpty &&
        scenario.context.trim().isNotEmpty &&
        scenario.learningGoal.trim().isNotEmpty &&
        scenario.startNodeId.trim().isNotEmpty &&
        scenario.estimatedMinutes > 0;
  }
}
