import 'package:flutter/material.dart';

import '../models/dialogue_message.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';

/// Separate, supportive feedback panel shown alongside the conversation.
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    super.key,
    required this.feedback,
    required this.onDismiss,
  });

  final FeedbackItem feedback;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      container: true,
      liveRegion: true,
      label: 'Coaching feedback. ${feedback.toneSummary}. '
          'What worked well: ${feedback.whatWorked}. '
          'Another way to phrase it: ${feedback.alternativePhrase}.',
      child: Card(
        color: scheme.secondaryContainer.withValues(alpha: 0.65),
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.psychology_alt_outlined,
                    color: scheme.onSecondaryContainer,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      feedback.toneSummary,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onDismiss,
                    tooltip: 'Hide feedback panel',
                    icon: Icon(
                      Icons.close_rounded,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppStrings.feedbackWhatWorked,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSecondaryContainer.withValues(alpha: 0.85),
                ),
              ),
              Text(
                feedback.whatWorked,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppStrings.feedbackNextIdea,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSecondaryContainer.withValues(alpha: 0.85),
                ),
              ),
              Text(
                '"${feedback.alternativePhrase}"',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSecondaryContainer,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
