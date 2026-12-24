/// Communication style tag used for gentle, non-judgemental feedback.
enum ResponseStyle {
  respectful,
  hesitant,
  blunt,
}

/// A selectable reply offered at a [DialogueNode].
class ResponseOption {
  const ResponseOption({
    required this.id,
    required this.label,
    required this.style,
    this.nextNodeId,
    this.strengthNote = '',
    this.gentleTip = '',
  });

  final String id;
  final String label;
  final ResponseStyle style;
  final String? nextNodeId;
  final String strengthNote;
  final String gentleTip;
}
