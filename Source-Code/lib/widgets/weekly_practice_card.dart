import 'package:flutter/material.dart';

import '../services/progress_summary_service.dart';
import '../theme/app_theme.dart';

/// Shows weekly participation summaries and a 7-day dot strip for the
/// current week, clearly labelled as participation only.
class WeeklyPracticeCard extends StatelessWidget {
  const WeeklyPracticeCard({super.key, required this.weeklySummaries});

  final List<WeeklyPracticeSummary> weeklySummaries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = weeklySummaries.isEmpty ? null : weeklySummaries.last;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, color: scheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Weekly practice',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (current == null || current.sessionCount == 0)
              Text(
                'No sessions this week yet. Practise whenever you feel ready.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else ...[
              Text(
                '${current.sessionCount} session${current.sessionCount == 1 ? '' : 's'} '
                'across ${current.daysPractised.length} day${current.daysPractised.length == 1 ? '' : 's'} this week.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                current.averageSelfRating == null
                    ? 'No self-ratings this week (they are always optional).'
                    : 'Average of your own check-ins: '
                        '${current.averageSelfRating!.toStringAsFixed(1)} / 5',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  for (var weekday = 1; weekday <= 7; weekday++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Semantics(
                          label:
                              'Day $weekday: ${current.daysPractised.contains(weekday) ? 'practised' : 'no session'}',
                          child: Container(
                            height: 10,
                            decoration: BoxDecoration(
                              color: current.daysPractised.contains(weekday)
                                  ? scheme.primary
                                  : scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            if (weeklySummaries.length > 1) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                'Recent weeks',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              for (final week in weeklySummaries.reversed)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Week of ${week.weekStart.day}/${week.weekStart.month}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      Text(
                        '${week.sessionCount} session${week.sessionCount == 1 ? '' : 's'}',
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
              PracticeProgressOverview.disclaimer,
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
