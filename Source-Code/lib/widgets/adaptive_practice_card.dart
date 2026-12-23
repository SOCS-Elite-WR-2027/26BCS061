import 'package:flutter/material.dart';

import '../models/practice_goal.dart';
import '../services/adaptive_practice_service.dart';
import '../state/adaptive_practice_state.dart';
import '../theme/app_theme.dart';

/// Presents goal-based, pressure-free suggestions with hints, repeat options,
/// and an easy way to choose a different scenario.
class AdaptivePracticeCard extends StatelessWidget {
  const AdaptivePracticeCard({
    super.key,
    required this.state,
    required this.onStartScenario,
    required this.onChooseNewScenario,
  });

  final AdaptivePracticeState state;
  final ValueChanged<String> onStartScenario;
  final VoidCallback onChooseNewScenario;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final suggestions = state.recommendations();
        final top = suggestions.isEmpty ? null : suggestions.first;
        final difficult = state.difficultExercises;

        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.lg),
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.tune_rounded, color: scheme.primary, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Adaptive practice',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Pick any goal that feels useful. Suggestions are gentle ideas, never rules — you can repeat, get a hint, or choose something else anytime.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final goal in PracticeGoal.values)
                      FilterChip(
                        label: Text(goal.label),
                        tooltip: goal.description,
                        selected: state.goals.contains(goal),
                        onSelected: (_) => state.toggleGoal(goal),
                      ),
                  ],
                ),
                if (top != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    container: true,
                    label:
                        'Suggested scenario: ${top.scenario.title}. ${top.adjustment.label}. ${top.reason}',
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: scheme.outline.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            top.adjustment.label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            top.scenario.title,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            top.reason,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              FilledButton.icon(
                                onPressed: () =>
                                    onStartScenario(top.scenario.id),
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Practise this'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    state.requestHint(top.scenario.id),
                                icon: const Icon(Icons.lightbulb_outline_rounded),
                                label: const Text('Request a hint'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (state.hintText != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A gentle hint',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            state.hintText!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: state.clearHint,
                              child: Text(
                                'Hide hint',
                                style: TextStyle(
                                  color: scheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (suggestions.length > 1) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Other paces',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final item in suggestions.skip(1))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${item.adjustment.label}: ${item.scenario.title}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      subtitle: Text(
                        item.reason,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => onStartScenario(item.scenario.id),
                    ),
                ],
                if (difficult.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Conversations you can repeat',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final entry in difficult)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.replay_rounded,
                        color: scheme.primary,
                      ),
                      title: Text(
                        state.scenarios
                                .where((s) => s.id == entry.scenarioId)
                                .firstOrNull
                                ?.title ??
                            entry.scenarioId,
                        style: theme.textTheme.bodyMedium,
                      ),
                      subtitle: const Text('Repeat only if it feels helpful.'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => onStartScenario(entry.scenarioId),
                    ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onChooseNewScenario,
                    icon: const Icon(Icons.explore_outlined),
                    label: const Text('Choose a new scenario'),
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
