import '../models/dialogue_message.dart';

/// Result of analysing a user-typed reply with transparent keyword rules.
class FreeTextAnalysis {
  const FreeTextAnalysis({
    required this.detectedStyle,
    required this.matchedRules,
    required this.isAmbiguous,
    required this.feedback,
  });

  final String detectedStyle;
  final List<String> matchedRules;
  final bool isAmbiguous;
  final FeedbackItem feedback;
}

/// Transparent, offline keyword-and-pattern helper for free-text replies.
///
/// Intentionally honest about its limits: when a reply is ambiguous or does
/// not match known patterns, it says so plainly instead of pretending to
/// understand every meaning.
abstract final class FreeTextAnalyzer {
  static final RegExp _clearNoPattern = RegExp(
    r"\b(cannot|can't|cant|won't|wont|not able|unable to|no thanks|say no|stick with no|pass tonight|not available)\b",
    caseSensitive: false,
  );
  static final RegExp _overApologyPattern = RegExp(
    r'\b(so sorry|really sorry|sorry|apologise|apologize|feel bad|my fault)\b',
    caseSensitive: false,
  );
  static final RegExp _helpRequestPattern = RegExp(
    r'\b(help|support|clarify|extension|extra time|extra days|stuck|confused|priority|priorities)\b',
    caseSensitive: false,
  );
  static final RegExp _aggressivePattern = RegExp(
    r'\b(stop asking|leave me alone|shut up|back off|not my problem|whatever|annoying|ridiculous)\b',
    caseSensitive: false,
  );
  static final RegExp _alternativePattern = RegExp(
    r'\b(instead|tomorrow|next week|later|swap|check in|another time|friday)\b',
    caseSensitive: false,
  );

  static FreeTextAnalysis analyze(String input) {
    final trimmed = input.trim();
    final matched = <String>[];

    if (trimmed.isEmpty) {
      return const FreeTextAnalysis(
        detectedStyle: 'Empty reply',
        matchedRules: [],
        isAmbiguous: true,
        feedback: FeedbackItem(
          toneSummary: 'Nothing entered yet',
          whatWorked: 'Take your time — you can type a short line or pick a suggested choice.',
          alternativePhrase: 'I am not able to take this on right now, thanks for asking.',
        ),
      );
    }

    final hasClearNo = _clearNoPattern.hasMatch(trimmed);
    final hasApology = _overApologyPattern.hasMatch(trimmed);
    final hasHelp = _helpRequestPattern.hasMatch(trimmed);
    final hasAggressive = _aggressivePattern.hasMatch(trimmed);
    final hasAlternative = _alternativePattern.hasMatch(trimmed);

    if (hasClearNo) matched.add('Clear refusal phrase');
    if (hasApology) matched.add('Apology phrasing');
    if (hasHelp) matched.add('Help or clarification phrase');
    if (hasAggressive) matched.add('Sharp / frustrated wording');
    if (hasAlternative) matched.add('Alternative time or option');

    if (hasAggressive) {
      return FreeTextAnalysis(
        detectedStyle: 'Firm, slightly sharp',
        matchedRules: matched,
        isAmbiguous: false,
        feedback: const FeedbackItem(
          toneSummary: 'Strong boundary — consider softening the tone',
          whatWorked: 'Your limit comes through clearly and shows you feel pushed.',
          alternativePhrase:
              'I am sticking with no on this. Let us talk about another option tomorrow.',
        ),
      );
    }

    if (hasClearNo && hasAlternative) {
      return FreeTextAnalysis(
        detectedStyle: 'Clear boundary + alternative',
        matchedRules: matched,
        isAmbiguous: false,
        feedback: const FeedbackItem(
          toneSummary: 'Balanced and respectful boundary',
          whatWorked:
              'You stated your limit clearly and offered an alternative that works for you.',
          alternativePhrase:
              'I cannot do this today, though I can check back in tomorrow morning.',
        ),
      );
    }

    if (hasClearNo && hasApology) {
      return FreeTextAnalysis(
        detectedStyle: 'Kind refusal with apology',
        matchedRules: matched,
        isAmbiguous: false,
        feedback: const FeedbackItem(
          toneSummary: 'Polite boundary — try less apologising',
          whatWorked: 'You still said no clearly while caring about their feelings.',
          alternativePhrase:
              'Thanks for understanding — I am not available for this tonight.',
        ),
      );
    }

    if (hasClearNo) {
      return FreeTextAnalysis(
        detectedStyle: 'Clear boundary',
        matchedRules: matched,
        isAmbiguous: false,
        feedback: const FeedbackItem(
          toneSummary: 'Direct and clear',
          whatWorked: 'You kept your answer simple and easy to understand.',
          alternativePhrase:
              'I appreciate you checking with me, and I am going to pass this time.',
        ),
      );
    }

    if (hasHelp) {
      return FreeTextAnalysis(
        detectedStyle: 'Help-seeking',
        matchedRules: matched,
        isAmbiguous: false,
        feedback: const FeedbackItem(
          toneSummary: 'Clear request for support',
          whatWorked: 'Naming what you need early helps the other person respond practically.',
          alternativePhrase:
              'I am stuck on this part — could we spend five minutes clarifying what to focus on?',
        ),
      );
    }

    // Honest fallback for ambiguous or unrecognized phrasing.
    return FreeTextAnalysis(
      detectedStyle: 'Unclear / ambiguous',
      matchedRules: matched,
      isAmbiguous: true,
      feedback: const FeedbackItem(
        toneSummary: 'I could not read the exact tone here',
        whatWorked:
            'Because this app uses simple offline keyword rules (not AI), it cannot judge every phrasing. Try using a clearer "I cannot..." or "Could you help me..." line if you want a targeted tip.',
        alternativePhrase:
            'I understand this is important, and I am not able to take it on right now.',
      ),
    );
  }
}
