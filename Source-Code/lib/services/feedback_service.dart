import '../models/feedback_report.dart';
import '../models/practice_session.dart';
import '../models/response_option.dart';
import '../models/scenario.dart';

/// Generates supportive, non-judgemental feedback completely offline.
class FeedbackService {
  const FeedbackService();

  FeedbackReport buildReport({
    required Scenario scenario,
    required List<SessionStep> steps,
  }) {
    final respectfulCount =
        steps.where((s) => s.style == ResponseStyle.respectful).length;
    final hesitantCount =
        steps.where((s) => s.style == ResponseStyle.hesitant).length;

    if (steps.isEmpty) {
      return FeedbackReport(
        headline: 'Ready whenever you are',
        strengthSummary: 'You explored the scenario and took time to read it.',
        gentleSuggestion: 'Try picking one reply to see how the conversation flows.',
        samplePhrasing: scenario.samplePhrasing,
        encouragement: 'Every small practice step builds confidence.',
      );
    }

    if (respectfulCount >= hesitantCount) {
      return FeedbackReport(
        headline: 'Clear and respectful boundary',
        strengthSummary:
            'You kept your tone calm and stated your needs clearly.',
        gentleSuggestion:
            'If you get pushback, repeating your boundary briefly helps it stick.',
        samplePhrasing: scenario.samplePhrasing,
        encouragement: 'Nice work practising this in a safe space.',
      );
    }

    return FeedbackReport(
      headline: 'A thoughtful first try',
      strengthSummary:
          'You considered the other person’s feelings while thinking through your reply.',
      gentleSuggestion:
          'Try trimming extra apologies so your boundary sounds even clearer.',
      samplePhrasing: scenario.samplePhrasing,
      encouragement: 'Confidence grows with replay — feel free to try again.',
    );
  }
}
