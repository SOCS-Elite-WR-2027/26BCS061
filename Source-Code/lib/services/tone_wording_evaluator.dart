/// Observable alternative wording with a plain-English reason.
class WordingSuggestion {
  const WordingSuggestion({
    required this.phrase,
    required this.reason,
  });

  final String phrase;
  final String reason;
}

/// Cautious wording evaluation based strictly on observable text features.
///
/// Never infers emotions, intent, or personality traits.
class ToneWordingFeedback {
  const ToneWordingFeedback({
    required this.observableFeatures,
    required this.isUncertain,
    required this.uncertaintyNote,
    required this.suggestions,
  });

  final List<String> observableFeatures;
  final bool isUncertain;
  final String? uncertaintyNote;
  final List<WordingSuggestion> suggestions;
}

/// Evaluates written replies using observable text features only.
abstract final class ToneWordingEvaluator {
  static final RegExp _allCapsWord = RegExp(r'\b[A-Z]{3,}\b');
  static final RegExp _exclamation = RegExp(r'!');
  static final RegExp _qualifier = RegExp(
    r'\b(maybe|probably|sort of|kind of|i guess|just)\b',
    caseSensitive: false,
  );
  static final RegExp _directNo = RegExp(
    r"\b(no|cannot|can't|won't|not able|not available)\b",
    caseSensitive: false,
  );
  static final RegExp _repeatedApology = RegExp(
    r'\b(sorry|apologise|apologize)\b',
    caseSensitive: false,
  );

  static ToneWordingFeedback evaluate(String input) {
    final text = input.trim();
    final features = <String>[];
    final suggestions = <WordingSuggestion>[];

    if (text.isEmpty) {
      return const ToneWordingFeedback(
        observableFeatures: ['No written text provided yet'],
        isUncertain: true,
        uncertaintyNote:
            'Nothing to review yet. You can skip this feedback anytime.',
        suggestions: [],
      );
    }

    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    features.add('Length: ${words.length} word${words.length == 1 ? '' : 's'}');

    if (_directNo.hasMatch(text)) {
      features.add('Contains a direct refusal word (e.g., "no", "cannot")');
    }

    if (_qualifier.hasMatch(text)) {
      features.add('Contains softening qualifier wording (e.g., "maybe", "just")');
      suggestions.add(
        const WordingSuggestion(
          phrase: 'I cannot take this on tonight.',
          reason:
              'Optional: removing qualifiers can make a limit harder to misread.',
        ),
      );
    }

    final apologyCount = _repeatedApology.allMatches(text).length;
    if (apologyCount >= 2) {
      features.add('Uses apology wording $apologyCount times');
      suggestions.add(
        const WordingSuggestion(
          phrase: 'Thanks for understanding — I am not available tonight.',
          reason:
              'Optional: one brief acknowledgment keeps the message clear without extra apologising.',
        ),
      );
    }

    if (_allCapsWord.hasMatch(text)) {
      features.add('Contains uppercase word(s)');
      suggestions.add(
        const WordingSuggestion(
          phrase: 'I am sticking with no on this.',
          reason:
              'Optional: sentence case is often read as calmer in written messages.',
        ),
      );
    }

    if (_exclamation.allMatches(text).length >= 2) {
      features.add('Uses multiple exclamation marks');
    }

    // Be explicit about uncertainty whenever few observable signals exist.
    final isUncertain = suggestions.isEmpty;
    final uncertaintyNote = isUncertain
        ? 'Uncertain: written words alone do not show your voice, context, or relationship. '
            'Feel free to disagree with or skip this note.'
        : 'Automated check based on wording patterns only — it cannot infer your feelings or personality.';

    return ToneWordingFeedback(
      observableFeatures: features,
      isUncertain: isUncertain,
      uncertaintyNote: uncertaintyNote,
      suggestions: suggestions,
    );
  }
}
