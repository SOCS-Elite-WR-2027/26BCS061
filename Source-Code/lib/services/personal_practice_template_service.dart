import '../models/personal_practice_session.dart';
import '../models/practice_builder_options.dart';
import '../models/practice_goal.dart';
import '../models/scenario.dart';

/// Approved, offline-only templates for generating personal practice sessions.
///
/// No paid APIs, no cloud calls, and fictional partner names by default.
abstract final class PersonalPracticeTemplateService {
  static const Map<PracticeGoal, String> _goalRequests = {
    PracticeGoal.buildConfidence:
        'Practise one short, clear sentence and pause before answering.',
    PracticeGoal.sayNoClearly:
        'Say no directly, kindly, and without inventing an excuse.',
    PracticeGoal.askForHelp:
        'Name what you need and make one specific, realistic request.',
    PracticeGoal.stayCalmUnderPressure:
        'Repeat your boundary calmly without getting pulled into a debate.',
  };

  static const Map<ScenarioDifficulty, List<String>> _pressureBeats = {
    ScenarioDifficulty.gentle: [
      'Thanks for telling me. Is there another option that might work for both of us?',
    ],
    ScenarioDifficulty.moderate: [
      'I hear you, but could you reconsider just this once? It would really help me.',
      'I understand it is not ideal. What if we tried a smaller version instead?',
    ],
    ScenarioDifficulty.challenging: [
      'I hear you, but could you reconsider just this once? It would really help me.',
      'It would mean a lot if you did this for me. Everyone else is chipping in.',
      'I guess I will have to find another way, then.',
    ],
  };

  static const Map<ScenarioDifficulty, String> _openingStyles = {
    ScenarioDifficulty.gentle: 'Could I ask you for a small favour?',
    ScenarioDifficulty.moderate: 'I was hoping you could help me out with something.',
    ScenarioDifficulty.challenging:
        'I really need you to say yes to this. Can we sort it out right now?',
  };

  static const Map<PracticeSetting, String> _settingContexts = {
    PracticeSetting.workplace:
        'In a workplace conversation about time, tasks, or shift coverage.',
    PracticeSetting.classroom:
        'In a classroom conversation about coursework, deadlines, or group work.',
    PracticeSetting.friendship:
        'In a friendly conversation about plans, favours, or personal time.',
    PracticeSetting.family:
        'In a family conversation about help, commitments, or personal space.',
    PracticeSetting.community:
        'In a community group conversation about volunteering or shared tasks.',
  };

  /// Generates a previewable, editable session from local templates.
  static PersonalPracticeSession generate({
    required PracticeSetting setting,
    required PracticeGoal goal,
    required ScenarioDifficulty difficulty,
    String? partnerName,
  }) {
    final name = (partnerName == null || partnerName.trim().isEmpty)
        ? setting.defaultPartnerName
        : partnerName.trim();
    final goalName = goal.label.toLowerCase();
    final id = 'personal_${setting.id}_${goal.id}_${difficulty.name}';

    return PersonalPracticeSession(
      id: id,
      title: '${setting.label}: ${goal.label} (${difficulty.label})',
      setting: setting,
      goal: goal,
      difficulty: difficulty,
      partnerName: name,
      context: '${_settingContexts[setting]} Your focus is $goalName.',
      learningGoal: _goalRequests[goal] ??
          'Practise a calm, respectful response at your own pace.',
      openingPrompt: '$name: ${_openingStyles[difficulty]}',
      followUpBeats: List.of(_pressureBeats[difficulty] ?? const []),
      closingNote:
          'You chose words that match your own goal. Notice what felt comfortable, and repeat or change anything you like.',
    );
  }
}
