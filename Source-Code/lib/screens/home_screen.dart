import 'package:flutter/material.dart';

import '../models/dashboard_summary.dart';
import '../models/scenario_category.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/assertive_intro_card.dart';
import '../widgets/category_card.dart';

/// Main Home dashboard for BoundaryBuddy.
///
/// Practice is immediately available offline without signing in.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.summary,
    required this.onStartPractice,
    required this.onSelectCategory,
    required this.onReplaySession,
    this.adaptiveSection,
    this.onOpenPhraseLibrary,
    this.reminderCard,
  });

  final DashboardSummary summary;
  final VoidCallback onStartPractice;
  final ValueChanged<ScenarioCategory> onSelectCategory;
  final ValueChanged<RecentSessionItem> onReplaySession;
  final Widget? adaptiveSection;
  final VoidCallback? onOpenPhraseLibrary;
  final Widget? reminderCard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Header
          Text(
            AppStrings.appName,
            style: theme.textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppStrings.tagline,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Primary CTA — no sign-in required
          Semantics(
            button: true,
            label: 'Start practice now. No account or sign-in required.',
            child: FilledButton.icon(
              onPressed: onStartPractice,
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              label: const Text(AppStrings.startScenario),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.lock_open_outlined,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Private, offline-first practice — no sign-in required.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Assertive communication explainer
          const AssertiveIntroCard(),
          const SizedBox(height: AppSpacing.lg),

          // Optional gentle reminder
          if (reminderCard != null) reminderCard!,

          // Optional pressure-free adaptive suggestions
          if (adaptiveSection != null) adaptiveSection!,

          // Progress card
          Text(
            'Your progress',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          _ProgressCard(summary: summary),
          const SizedBox(height: AppSpacing.lg),

          // Phrase library access
          if (onOpenPhraseLibrary != null) ...[
            OutlinedButton.icon(
              onPressed: onOpenPhraseLibrary,
              icon: const Icon(Icons.bookmark_border_rounded),
              label: const Text('Browse phrase library'),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Scenario categories
          Text(
            'Scenario categories',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final category in ScenarioCategory.values) ...[
            CategoryCard(
              category: category,
              onTap: () => onSelectCategory(category),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.md),

          // Recent sessions
          Text(
            'Recent sessions',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (summary.recentSessions.isEmpty)
            const _EmptySessionsCard()
          else
            for (final session in summary.recentSessions) ...[
              _RecentSessionCard(
                session: session,
                onReplay: () => onReplaySession(session),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.summary});

  final DashboardSummary summary;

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
                Expanded(
                  child: _StatItem(
                    label: 'Sessions completed',
                    value: '${summary.completedSessions}',
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    label: 'Areas explored',
                    value:
                        '${summary.categoriesPractised}/${summary.totalCategories}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              label:
                  '${summary.categoriesPractised} of ${summary.totalCategories} scenario areas explored.',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: summary.categoryProgress,
                  minHeight: 10,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: scheme.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              summary.completedSessions == 0
                  ? 'Whenever you are ready, try one short scenario to begin.'
                  : 'Steady practice builds confidence one conversation at a time.',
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

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _RecentSessionCard extends StatelessWidget {
  const _RecentSessionCard({
    required this.session,
    required this.onReplay,
  });

  final RecentSessionItem session;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.scenarioTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${session.category.title} · ${session.dateLabel}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    session.takeaway,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onReplay,
              child: const Text('Replay'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySessionsCard extends StatelessWidget {
  const _EmptySessionsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              Icons.history_rounded,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Your recent practice sessions will appear here after you finish a scenario.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
