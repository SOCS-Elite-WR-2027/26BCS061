/// Supportive, non-judgemental feedback produced after a practice session.
class FeedbackReport {
  const FeedbackReport({
    required this.headline,
    required this.strengthSummary,
    required this.gentleSuggestion,
    required this.samplePhrasing,
    required this.encouragement,
  });

  final String headline;
  final String strengthSummary;
  final String gentleSuggestion;
  final String samplePhrasing;
  final String encouragement;
}
