import 'response_option.dart';

/// A single turn in a branching text conversation.
class DialogueNode {
  const DialogueNode({
    required this.id,
    required this.speaker,
    required this.promptText,
    this.options = const [],
    this.allowFreeText = false,
    this.isEnd = false,
  });

  final String id;
  final String speaker;
  final String promptText;
  final List<ResponseOption> options;
  final bool allowFreeText;
  final bool isEnd;
}
