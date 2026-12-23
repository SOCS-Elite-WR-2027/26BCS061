import 'package:flutter/material.dart';

import '../models/scenario.dart';
import '../theme/app_theme.dart';

/// Accessible card presenting a scenario's context, difficulty, and learning goal.
///
/// Users can choose the scenario or skip it without any penalty.
class ScenarioCard extends StatelessWidget {
  const ScenarioCard({
    super.key,
    required this.scenario,
    required this.onChoose,
    required this.onSkip,
  });

  final Scenario scenario;
  final VoidCallback onChoose;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      container: true,
      label: '${scenario.title}. ${scenario.category.title}. '
          'Difficulty: ${scenario.difficulty.label}. '
          'Learning goal: ${scenario.learningGoal}',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category & difficulty chips
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Chip(
                    label: Text(scenario.category.title),
                    backgroundColor: scheme.secondaryContainer,
                    labelStyle: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                  ),
                  Chip(
                    label: Text(scenario.difficulty.label),
                    backgroundColor: scheme.primaryContainer,
                    labelStyle: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                  ),
                  Chip(
                    label: Text('${scenario.estimatedMinutes} min'),
                    backgroundColor: scheme.surfaceContainerHighest,
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              Text(
                scenario.title,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),

              Text(
                scenario.context,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.sm + 4),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Learning goal',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      scenario.learningGoal,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: onChoose,
                      child: const Text('Choose scenario'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  TextButton(
                    onPressed: onSkip,
                    child: Text(
                      'Skip',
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
