import 'package:flutter/material.dart';

import '../services/reflection_progress_service.dart';
import '../state/reflection_state.dart';
import '../theme/app_theme.dart';

/// Shows the user's own confidence check-ins over time plus reflections and
/// takeaways, with an explicit disclaimer about what the ratings are not.
class ReflectionProgressCard extends StatelessWidget {
  const ReflectionProgressCard({super.key, required this.state});

  final ReflectionState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final summary = state.summary;

        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.insights_outlined, color: scheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Your own reflections',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (summary.ratedReflections.isEmpty)
                  Text(
                    'No self-ratings yet. After a session you can optionally rate how confident you feel.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                else ...[
                  Text(
                    summary.trendLabel,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Average of your own check-ins: '
                    '${summary.averageSelfRating!.toStringAsFixed(1)} / 5',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Your ratings over time',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final entry in summary.ratedReflections)
                        Tooltip(
                          message: confidenceRatingLabel(entry.confidenceRating!),
                          child: Chip(
                            label: Text(
                              '${entry.confidenceRating} · ${entry.scenarioId}',
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (summary.reflections.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Recent notes and takeaways',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final entry in summary.reflections.reversed.take(5))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.scenarioId,
                            style: theme.textTheme.titleSmall,
                          ),
                          if (entry.reflectionNote.isNotEmpty)
                            Text(entry.reflectionNote,
                                style: theme.textTheme.bodyMedium),
                          if (entry.takeaway.isNotEmpty)
                            Text(
                              'Takeaway: ${entry.takeaway}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  ReflectionProgressSummary.disclaimer,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
