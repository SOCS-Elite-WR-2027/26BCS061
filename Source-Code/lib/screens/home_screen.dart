import 'package:flutter/material.dart';

import '../models/practice_session.dart';
import '../models/scenario.dart';
import '../widgets/category_card.dart';

/// Home screen: no sign-in required, calm welcome, Start Practice CTA,
/// scenario categories, recent sessions, progress summary, and a brief
/// explanation of assertive communication.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onStartPractice,
    required this.onSelectCategory,
    required this.recentSessions,
    required this.totalCompleted,
    required this.replayCount,
  });

  final VoidCallback onStartPractice;
  final void Function(ScenarioCategory category) onSelectCategory;
  final List<PracticeSession> recentSessions;
  final int totalCompleted;
  final int replayCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BoundaryBuddy'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Welcome & Start Practice card
          Card(
            color: scheme.primaryContainer.withOpacity(0.55),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A calm space to practise boundaries',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try real-life situations at your own pace. No account or sign-in needed.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onStartPractice,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start Practice'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // What is assertive communication?
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline_rounded, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What is assertive communication?',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Being assertive means expressing your needs clearly and '
                          'respectfully—without ignoring your own limits or being '
                          'unkind to others.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Scenario Categories
          Text(
            'Scenario categories',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          CategoryCard(
            category: ScenarioCategory.sayingNo,
            description: 'Decline requests warmly and clearly.',
            icon: Icons.front_hand_outlined,
            onTap: () => onSelectCategory(ScenarioCategory.sayingNo),
          ),
          const SizedBox(height: 10),
          CategoryCard(
            category: ScenarioCategory.askingForHelp,
            description: 'Speak up when you need support.',
            icon: Icons.volunteer_activism_outlined,
            onTap: () => onSelectCategory(ScenarioCategory.askingForHelp),
          ),
          const SizedBox(height: 10),
          CategoryCard(
            category: ScenarioCategory.respondingToPressure,
            description: 'Stay steady when pushed to say yes.',
            icon: Icons.shield_outlined,
            onTap: () =>
                onSelectCategory(ScenarioCategory.respondingToPressure),
          ),
          const SizedBox(height: 24),

          // Progress Snapshot
          Text(
            'Your progress',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Sessions completed',
                  value: '$totalCompleted',
                  icon: Icons.check_circle_outline_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Replays tried',
                  value: '$replayCount',
                  icon: Icons.replay_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Sessions
          Text(
            'Recent sessions',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          if (recentSessions.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No practice sessions yet. Tap Start Practice whenever you feel ready.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...recentSessions.take(3).map(
                  (session) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: scheme.primary,
                        ),
                        title: Text(session.category.label),
                        subtitle: Text(
                          'Confidence self-check: ${session.confidenceRating}/5'
                          '${session.isReplay ? ' · Replay' : ''}',
                        ),
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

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
            Icon(icon, color: scheme.primary, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
