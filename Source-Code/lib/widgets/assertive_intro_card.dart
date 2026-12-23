import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Brief, supportive explanation of what assertive communication means.
class AssertiveIntroCard extends StatelessWidget {
  const AssertiveIntroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      container: true,
      label: 'What is assertive communication?',
      child: Card(
        color: scheme.primaryContainer.withValues(alpha: 0.55),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    color: scheme.onPrimaryContainer,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'What is assertive communication?',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Being assertive means stating your needs, limits, and feelings '
                'clearly and respectfully — without shrinking back or getting aggressive. '
                'You can practise here at your own pace, with no sign-in needed.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
