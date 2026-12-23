import 'package:flutter/material.dart';

import '../models/dialogue_message.dart';
import '../theme/app_theme.dart';

/// Readable, accessible chat bubble for virtual partner or user messages.
class DialogueBubble extends StatelessWidget {
  const DialogueBubble({
    super.key,
    required this.message,
  });

  final DialogueMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isUser = message.sender == DialogueSender.user;
    final speaker = message.speakerName ?? (isUser ? 'You' : 'Partner');

    final bubbleColor =
        isUser ? scheme.primaryContainer : scheme.surfaceContainerHighest;
    final textColor =
        isUser ? scheme.onPrimaryContainer : scheme.onSurface;

    return Semantics(
      container: true,
      label: '$speaker says: ${message.text}',
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 4,
            ),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isUser ? 18 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 18),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  speaker,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: textColor.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message.text,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
