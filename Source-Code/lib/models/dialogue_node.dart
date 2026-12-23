import 'dialogue_message.dart';

/// A single node in a branching BoundaryBuddy dialogue script.
class DialogueNode {
  const DialogueNode({
    required this.id,
    required this.speakerName,
    required this.prompt,
    this.options = const [],
    this.isTerminal = false,
    this.closingNote,
  });

  final String id;
  final String speakerName;
  final String prompt;
  final List<DialogueOption> options;
  final bool isTerminal;
  final String? closingNote;
}

/// A selectable response linking one dialogue node to the next.
class DialogueOption {
  const DialogueOption({
    required this.id,
    required this.label,
    required this.toneTag,
    required this.nextNodeId,
    required this.feedback,
  });

  final String id;
  final String label;
  final String toneTag;
  final String nextNodeId;
  final FeedbackItem feedback;
}
