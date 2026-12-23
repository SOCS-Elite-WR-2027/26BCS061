import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Clear, calm privacy and support information.
class PrivacySupportCard extends StatelessWidget {
  const PrivacySupportCard({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.privacy_tip_outlined, color: scheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Privacy and support',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Educational support, not therapy',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'BoundaryBuddy is a practice and learning tool. It does not provide therapy, diagnosis, medical advice, or emergency support.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'If you feel unsafe',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'If a situation feels threatening or unsafe, it is okay to leave, stop the conversation, or get help. Consider reaching out to someone you trust or local support services. You do not have to keep practising confrontation.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (!compact) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Your privacy',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Reflections and practice records are kept privately on this device. Speech transcripts are only used to help you edit/send a reply and are not saved as a separate recording. '
                'There is no background recording. You can delete saved data anytime in Settings.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
