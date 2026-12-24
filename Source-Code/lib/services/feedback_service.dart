import '../models/feedback_report.dart';
import '../models/practice_session.dart';
import '../models/response_option.dart';
import '../models/scenario.dart';

/// Generates clear, respectful wording feedback completely offline.
/// Accepts different communication styles, including short refusals without apologies.
/// Never guesses a user's feelings or personality.
class FeedbackService {
  const FeedbackService();

  FeedbackReport buildReport({
    required Scenario scenario,
    required List<SessionStep> steps,
  }) {
    if (steps.isEmpty) {
      return FeedbackReport(
        headline: 'Ready whenever you are',
        strengthSummary: 'You opened the scenario and looked through it.',
        gentleSuggestion: 'Pick any reply or write your own to see wording feedback.',
        whySuggestion: 'Wording feedback is based only on the text you enter.',
        samplePhrasing: scenario.samplePhrasing,
        encouragement: 'Take your time — there is no penalty for pausing or skipping.',
        isUncertain: true,
      );
    }

    final latest = steps.last;
    final text = latest.userText.trim().toLowerCase();

    // Accept short, clear refusals without requiring apologies.
    if (text == 'no.' || text == 'no' || text == 'no thanks' || text == 'i can’t' || text == "i can't") {
      return FeedbackReport(
        headline: 'Short and clear refusal',
        strengthSummary: 'Your reply is understandable and direct. No apology is needed.',
        gentleSuggestion: 'Only add extra detail if you want to share it.',
        whySuggestion: 'Short refusals are a valid boundary style in everyday life.',
        samplePhrasing: scenario.samplePhrasing,
        encouragement: 'You can keep this phrasing or try another style.',
        isUnderstandable: true,
        isDirect: true,
        isRespectful: true,
        maySoundHarsh: false,
      );
    }

    if (latest.style == ResponseStyle.blunt) {
      return FeedbackReport(
        headline: 'Direct wording',
        strengthSummary: 'Your boundary is understandable and unambiguous.',
        gentleSuggestion: 'If you want a softer tone, adding one brief neutral phrase can help.',
        whySuggestion: 'Some people read very brief commands as abrupt, though directness is valid under pressure.',
        samplePhrasing: scenario.samplePhrasing,
        encouragement: 'Feel free to disagree with this tip if the direct style fits your situation.',
        isUnderstandable: true,
        isDirect: true,
        isRespectful: true,
        maySoundHarsh: true,
      );
    }

    if (latest.style == ResponseStyle.hesitant) {
      return FeedbackReport(
        headline: 'Polite wording — could be clearer',
        strengthSummary: 'Your reply reads as polite and considerate.',
        gentleSuggestion: 'Try removing words like “maybe” if your goal is a firm limit.',
        whySuggestion: 'Uncertain wording can sometimes invite follow-up pressure.',
        samplePhrasing: scenario.samplePhrasing,
        encouragement: 'Confidence grows with replay — try again whenever you like.',
        isUnderstandable: true,
        isDirect: false,
        isRespectful: true,
        maySoundHarsh: false,
        isUncertain: true,
      );
    }

    return FeedbackReport(
      headline: 'Clear, direct, and respectful',
      strengthSummary: 'Your wording states your point clearly while keeping a calm tone.',
      gentleSuggestion: 'If someone pushes back, repeating this same boundary briefly works well.',
      whySuggestion: 'Consistent, neutral wording avoids unnecessary debate.',
      samplePhrasing: scenario.samplePhrasing,
      encouragement: 'Nice work practising this in a low-pressure space.',
      isUnderstandable: true,
      isDirect: true,
      isRespectful: true,
      maySoundHarsh: false,
    );
  }
}
