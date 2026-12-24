/// Supportive, non-judgemental wording feedback produced offline.
/// Never guesses a user's feelings or personality.
class FeedbackReport {
  const FeedbackReport({
    required this.headline,
    required this.strengthSummary,
    required this.gentleSuggestion,
    required this.samplePhrasing,
    required this.encouragement,
    this.isUnderstandable = true,
    this.isDirect = true,
    this.isRespectful = true,
    this.maySoundHarsh = false,
    this.isUncertain = false,
    this.whySuggestion = '',
  });

  final String headline;
  final String strengthSummary;
  final String gentleSuggestion;
  final String samplePhrasing;
  final String encouragement;
  final bool isUnderstandable;
  final bool isDirect;
  final bool isRespectful;
  final bool maySoundHarsh;
  final bool isUncertain;
  final String whySuggestion;
}
