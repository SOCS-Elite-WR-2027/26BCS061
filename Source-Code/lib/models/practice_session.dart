import 'response_option.dart';
import 'scenario.dart';

/// Records a single user step inside a branching conversation.
class SessionStep {
  const SessionStep({
    required this.nodeId,
    required this.userText,
    required this.style,
    this.optionId,
  });

  final String nodeId;
  final String userText;
  final ResponseStyle style;
  final String? optionId;

  Map<String, dynamic> toJson() => {
        'nodeId': nodeId,
        'userText': userText,
        'style': style.name,
        'optionId': optionId,
      };

  factory SessionStep.fromJson(Map<String, dynamic> json) => SessionStep(
        nodeId: json['nodeId'] as String,
        userText: json['userText'] as String,
        style: ResponseStyle.values.byName(json['style'] as String),
        optionId: json['optionId'] as String?,
      );
}

/// Persisted record of one completed (or replayed) practice attempt.
class PracticeSession {
  const PracticeSession({
    required this.id,
    required this.scenarioId,
    required this.category,
    required this.steps,
    required this.confidenceRating,
    required this.completedAt,
    this.isReplay = false,
  });

  final String id;
  final String scenarioId;
  final ScenarioCategory category;
  final List<SessionStep> steps;
  final int confidenceRating;
  final DateTime completedAt;
  final bool isReplay;

  Map<String, dynamic> toJson() => {
        'id': id,
        'scenarioId': scenarioId,
        'category': category.name,
        'steps': steps.map((s) => s.toJson()).toList(),
        'confidenceRating': confidenceRating,
        'completedAt': completedAt.toIso8601String(),
        'isReplay': isReplay,
      };

  factory PracticeSession.fromJson(Map<String, dynamic> json) =>
      PracticeSession(
        id: json['id'] as String,
        scenarioId: json['scenarioId'] as String,
        category: ScenarioCategory.values.byName(json['category'] as String),
        steps: (json['steps'] as List<dynamic>)
            .map((e) => SessionStep.fromJson(e as Map<String, dynamic>))
            .toList(),
        confidenceRating: json['confidenceRating'] as int,
        completedAt: DateTime.parse(json['completedAt'] as String),
        isReplay: (json['isReplay'] as bool?) ?? false,
      );
}
