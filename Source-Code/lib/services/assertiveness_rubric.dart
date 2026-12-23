/// A single explainable dimension evaluated by [AssertivenessRubric].
class RubricCriterion {
  const RubricCriterion({
    required this.name,
    required this.label,
    required this.explanation,
  });

  final String name;
  final String label;
  final String explanation;
}

/// Complete, non-judgmental rubric evaluation of a practice response.
class RubricEvaluation {
  const RubricEvaluation({
    required this.styleRecognised,
    required this.criteria,
    required this.summaryNote,
    required this.suggestedAlternative,
  });

  final String styleRecognised;
  final List<RubricCriterion> criteria;
  final String summaryNote;
  final String suggestedAlternative;
}

/// Explainable, offline rubric for assertive communication.
///
/// Design rules:
/// - Evaluates clear requests, direct boundaries, respectful language, and
///   unnecessary escalation.
/// - Recognises multiple valid communication styles (concise, warm, collaborative).
/// - Never penalises a concise refusal or the absence of apologies.
abstract final class AssertivenessRubric {
  static final RegExp _boundaryPattern = RegExp(
    r"\b(no|cannot|can't|cant|won't|wont|not able|unable|not available|pass|stick with no)\b",
    caseSensitive: false,
  );
  static final RegExp _requestPattern = RegExp(
    r'\b(could|would|please|help|clarify|extension|extra time|support|focus)\b',
    caseSensitive: false,
  );
  static final RegExp _escalationPattern = RegExp(
    r'\b(stop asking|leave me alone|shut up|back off|ridiculous|annoying|always|never)\b',
    caseSensitive: false,
  );
  static final RegExp _warmthPattern = RegExp(
    r'\b(thanks|thank you|appreciate|understand|hear you|hope|fair)\b',
    caseSensitive: false,
  );

  static RubricEvaluation evaluate(String response) {
    final text = response.trim();
    final hasBoundary = _boundaryPattern.hasMatch(text);
    final hasRequest = _requestPattern.hasMatch(text);
    final hasEscalation = _escalationPattern.hasMatch(text);
    final hasWarmth = _warmthPattern.hasMatch(text);

    final criteria = <RubricCriterion>[
      RubricCriterion(
        name: 'Clear request',
        label: hasRequest ? 'Present' : 'Optional',
        explanation: hasRequest
            ? 'You named what you need or invited a clear next step.'
            : 'Not every reply needs a request — a simple boundary is complete on its own.',
      ),
      RubricCriterion(
        name: 'Direct boundary',
        label: hasBoundary ? 'Clear' : 'Open-ended',
        explanation: hasBoundary
            ? 'Your limit is easy to hear. Concise refusals without apologies are valid and respected.'
            : 'If you meant to say no, stating it plainly can help avoid repeat questions.',
      ),
      RubricCriterion(
        name: 'Respectful language',
        label: hasEscalation ? 'Could soften' : 'Respectful',
        explanation: hasEscalation
            ? 'Strong wording showed frustration — keeping it brief and steady can protect both you and the tone.'
            : 'Your wording stays respectful without needing extra apologies or excuses.',
      ),
      RubricCriterion(
        name: 'Unnecessary escalation',
        label: hasEscalation ? 'Noticeable' : 'None',
        explanation: hasEscalation
            ? 'Phrases that blame or shut down can raise tension; repeating your boundary calmly works well.'
            : 'You kept the conversation steady and avoided pulling it into an argument.',
      ),
    ];

    final String styleRecognised;
    final String summaryNote;
    final String suggestedAlternative;

    if (hasEscalation) {
      styleRecognised = 'Firm under pressure';
      summaryNote =
          'Your limit is unmistakable. A calmer phrasing can keep your boundary just as strong with less friction.';
      suggestedAlternative =
          'I am going to stick with no on this. Let us revisit other options tomorrow.';
    } else if (hasBoundary && hasWarmth) {
      styleRecognised = 'Warm & direct';
      summaryNote =
          'You balanced respect for the other person with a clear limit for yourself.';
      suggestedAlternative =
          'I appreciate you checking, and I am not able to take this on tonight.';
    } else if (hasBoundary) {
      styleRecognised = 'Concise & direct';
      summaryNote =
          'A short, clear refusal is a strong and valid style — no apology required.';
      suggestedAlternative = 'I cannot take this on tonight, thanks.';
    } else if (hasRequest) {
      styleRecognised = 'Clear help-seeking';
      summaryNote =
          'You asked directly for support or clarity, which makes it easier for others to help.';
      suggestedAlternative =
          'Could we take five minutes to clarify the priority so I can plan well?';
    } else {
      styleRecognised = 'Open / exploratory';
      summaryNote =
          'There is no single right way to respond. Try adding one clear need or limit if you want a firmer phrasing.';
      suggestedAlternative =
          'I hear what you are asking, and I need to say no for today.';
    }

    return RubricEvaluation(
      styleRecognised: styleRecognised,
      criteria: criteria,
      summaryNote: summaryNote,
      suggestedAlternative: suggestedAlternative,
    );
  }
}
