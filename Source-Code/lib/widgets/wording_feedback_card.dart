import 'package:flutter/material.dart';

import '../services/tone_wording_evaluator.dart';
import '../theme/app_theme.dart';

/// Displays cautious, observable wording feedback with Disagree and Skip options.
class WordingFeedbackCard extends StatelessWidget {
  const WordingFeedbackCard({
    super.key,
    required this.feedback,
    required this.onDisagree,
    required this.onSkip,
  });

  final ToneWordingFeedback feedback;
  final VoidCallback onDisagree;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      container: true,
      label: 'Wording feedback. Based on observable text features only.',
      child: Card(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    feedback.isUncertain
                        ? Icons.help_outline_rounded
                        : Icons.text_fields_rounded,
                    color: scheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      feedback.isUncertain
                          ? 'Uncertain wording note'
                          : 'Observable wording notes',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              if (feedback.uncertaintyNote != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  feedback.uncertaintyNote!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              for (final feature in feedback.observableFeatures)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• $feature',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              if (feedback.suggestions.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Optional alternatives',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final suggestion in feedback.suggestions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '"${suggestion.phrase}"',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        Text(
                          suggestion.reason,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: onDisagree,
                    child: const Text('Disagree'),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  TextButton(
                    onPressed: onSkip,
                    child: Text(
                      'Skip feedback',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
