/// Who spoke a message in a BoundaryBuddy role-play conversation.
enum DialogueSender {
  partner,
  user,
}

/// A single message rendered in the conversation transcript.
class DialogueMessage {
  const DialogueMessage({
    required this.id,
    required this.sender,
    required this.text,
    this.speakerName,
  });

  final String id;
  final DialogueSender sender;
  final String text;
  final String? speakerName;
}

/// Suggested response option presented to the user.
class ResponseChoice {
  const ResponseChoice({
    required this.id,
    required this.label,
    required this.toneTag,
    required this.feedback,
    this.nextPartnerReply,
  });

  final String id;
  final String label;
  final String toneTag;
  final FeedbackItem feedback;
  final String? nextPartnerReply;
}

/// Non-judgmental coaching feedback shown in the separate feedback panel.
class FeedbackItem {
  const FeedbackItem({
    required this.toneSummary,
    required this.whatWorked,
    required this.alternativePhrase,
  });

  final String toneSummary;
  final String whatWorked;
  final String alternativePhrase;
}
