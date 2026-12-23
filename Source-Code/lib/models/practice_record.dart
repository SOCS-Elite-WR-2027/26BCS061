import 'scenario_category.dart';

/// One locally stored completed practice session.
///
/// Confidence ratings are the user's own optional check-ins, not a measured
/// score of real-world communication skill.
class PracticeRecord {
  const PracticeRecord({
    required this.scenarioId,
    required this.scenarioTitle,
    required this.category,
    required this.completedAt,
    this.confidenceRating,
    this.reflectionNote = '',
    this.takeaway = '',
  });

  final String scenarioId;
  final String scenarioTitle;
  final ScenarioCategory category;
  final DateTime completedAt;
  final int? confidenceRating;
  final String reflectionNote;
  final String takeaway;

  Map<String, dynamic> toJson() => {
        'scenarioId': scenarioId,
        'scenarioTitle': scenarioTitle,
        'category': category.name,
        'completedAt': completedAt.toIso8601String(),
        'confidenceRating': confidenceRating,
        'reflectionNote': reflectionNote,
        'takeaway': takeaway,
      };

  static PracticeRecord? fromJson(Map<String, dynamic> json) {
    final scenarioId = json['scenarioId'] as String?;
    final scenarioTitle = json['scenarioTitle'] as String?;
    final categoryName = json['category'] as String?;
    final completedAtRaw = json['completedAt'] as String?;
    if (scenarioId == null ||
        scenarioTitle == null ||
        categoryName == null ||
        completedAtRaw == null) {
      return null;
    }
    final category = ScenarioCategory.values
        .where((item) => item.name == categoryName)
        .firstOrNull;
    final completedAt = DateTime.tryParse(completedAtRaw);
    if (category == null || completedAt == null) return null;

    final rating = json['confidenceRating'] as int?;
    return PracticeRecord(
      scenarioId: scenarioId,
      scenarioTitle: scenarioTitle,
      category: category,
      completedAt: completedAt,
      confidenceRating: rating != null && rating >= 1 && rating <= 5
          ? rating
          : null,
      reflectionNote: json['reflectionNote'] as String? ?? '',
      takeaway: json['takeaway'] as String? ?? '',
    );
  }
}
