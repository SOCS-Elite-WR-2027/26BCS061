import 'package:flutter/material.dart';

import '../models/scenario.dart';

/// Scenario card displaying description, difficulty, learning goal,
/// and Choose / Skip actions with no penalties.
class ScenarioTile extends StatelessWidget {
  const ScenarioTile({
    super.key,
    required this.scenario,
    required this.onChoose,
    required this.onSkip,
  });

  final Scenario scenario;
  final VoidCallback onChoose;
  final VoidCallback onSkip;

  String get _difficultyLabel {
    switch (scenario.difficulty) {
      case ScenarioDifficulty.easy:
        return 'Easy';
      case ScenarioDifficulty.medium:
        return 'Medium';
      case ScenarioDifficulty.stretch:
        return 'Stretch';
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    scenario.title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Chip(
                  label: Text(_difficultyLabel),
                  visualDensity: VisualDensity.compact,
                  side: BorderSide.none,
                  backgroundColor: scheme.secondaryContainer,
                  labelStyle: textTheme.labelSmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              scenario.summary,
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.flag_outlined, size: 16, color: scheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Goal: ${scenario.learningGoal}',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  onPressed: onSkip,
                  child: const Text('Skip'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: onChoose,
                  child: const Text('Practise'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
