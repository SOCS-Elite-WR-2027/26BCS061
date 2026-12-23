/// Optional, private reflection recorded by the user after a practice session.
///
/// The self-rating is a personal check-in, not a score of ability or health.
class SessionReflection {
  const SessionReflection({
    required this.scenarioId,
    required this.createdAt,
    this.confidenceRating,
    this.reflectionNote = '',
    this.takeaway = '',
  }) : assert(
          confidenceRating == null ||
              (confidenceRating >= 1 && confidenceRating <= 5),
          'confidenceRating must be between 1 and 5 when provided.',
        );

  /// Scenario or session title this reflection belongs to.
  final String scenarioId;
  final DateTime createdAt;

  /// Optional 1-5 self-rating chosen by the user; null means skipped.
  final int? confidenceRating;
  final String reflectionNote;
  final String takeaway;

  bool get hasAnyContent =>
      confidenceRating != null ||
      reflectionNote.trim().isNotEmpty ||
      takeaway.trim().isNotEmpty;
}
