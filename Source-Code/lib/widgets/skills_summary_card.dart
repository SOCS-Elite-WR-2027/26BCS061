import 'package:flutter/material.dart';

import '../services/progress_summary_service.dart';
import '../theme/app_theme.dart';

/// Shows which skill categories were practised most often, with a clear
/// participation-vs-improvement distinction.
class SkillsSummaryCard extends StatelessWidget {
  const SkillsSummaryCard({super.key, required this.overview});

  final PracticeProgressOverview overview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxCount = overview.skillCounts.isEmpty
        ? 0
        : overview.skillCounts.first.count;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.psychology_alt_outlined, color: scheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Commonly practised skills',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (overview.totalSessions == 0)
              Text(
                'Your practised categories will appear here after you complete a scenario.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              for (final skill in overview.skillCounts) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          skill.category.title,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        '${skill.count}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: maxCount == 0 ? 0 : skill.count / maxCount,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Frequent practice means you are showing up, not that real-world communication is measured or proven.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
