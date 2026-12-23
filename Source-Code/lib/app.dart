import 'package:flutter/material.dart';

import 'models/dashboard_summary.dart';
import 'screens/home_screen.dart';
import 'state/navigation_state.dart';
import 'theme/app_strings.dart';
import 'theme/app_theme.dart';
import 'widgets/session_controls_sheet.dart';

/// Root widget for BoundaryBuddy with persistent 4-tab navigation.
class BoundaryBuddyApp extends StatefulWidget {
  const BoundaryBuddyApp({super.key});

  @override
  State<BoundaryBuddyApp> createState() => _BoundaryBuddyAppState();
}

class _BoundaryBuddyAppState extends State<BoundaryBuddyApp> {
  final NavigationState _nav = NavigationState();
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void dispose() {
    _nav.dispose();
    super.dispose();
  }

  Future<void> _openSessionControls(BuildContext context) async {
    final title = _nav.activeScenarioTitle;
    if (title == null) return;

    final action = await showSessionControlsSheet(
      context,
      scenarioTitle: title,
    );

    if (!mounted || action == null) return;
    switch (action) {
      case SessionAction.pause:
        _nav.pauseSession();
      case SessionAction.restart:
        _nav.restartSession();
      case SessionAction.exit:
        _nav.exitSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: ListenableBuilder(
        listenable: _nav,
        builder: (context, _) {
          return Scaffold(
            body: IndexedStack(
              index: _nav.currentTab.index,
              children: [
                HomeScreen(
                  summary: DashboardSummary.empty,
                  onStartPractice: () => _nav.startPractice(),
                  onSelectCategory: _nav.openCategory,
                  onReplaySession: (session) =>
                      _nav.startPractice(title: session.scenarioTitle),
                ),
                _PracticeTabView(
                  nav: _nav,
                  onOpenControls: () => _openSessionControls(context),
                ),
                const _SimplePlaceholderTab(
                  title: 'Progress',
                  icon: Icons.insights_outlined,
                  message:
                      'Your completed sessions, streaks, and replays will appear here.',
                ),
                _SettingsTabView(
                  themeMode: _themeMode,
                  onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
                ),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _nav.currentTab.index,
              onDestinationSelected: (index) =>
                  _nav.selectTab(AppTab.values[index]),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline_rounded),
                  selectedIcon: Icon(Icons.chat_bubble_rounded),
                  label: 'Practice',
                ),
                NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights_rounded),
                  label: 'Progress',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: 'Settings',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PracticeTabView extends StatelessWidget {
  const _PracticeTabView({
    required this.nav,
    required this.onOpenControls,
  });

  final NavigationState nav;
  final VoidCallback onOpenControls;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Practice',
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                if (nav.hasUnfinishedSession)
                  TextButton.icon(
                    onPressed: onOpenControls,
                    icon: const Icon(Icons.more_horiz_rounded),
                    label: const Text('Options'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (!nav.hasUnfinishedSession)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ready to practise?',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Start a short, supportive conversation anytime. You can pause, restart, or exit whenever you need.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton.icon(
                        onPressed: () => nav.startPractice(),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start practice'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nav.isSessionPaused
                            ? 'Paused session'
                            : 'Active session',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        nav.activeScenarioTitle!,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Step ${nav.sessionStep + 1} saved on this device.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (nav.isSessionPaused)
                        FilledButton.icon(
                          onPressed: nav.resumeSession,
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Resume conversation'),
                        )
                      else
                        FilledButton.icon(
                          onPressed: nav.advanceStep,
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Next prompt'),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          OutlinedButton.icon(
                            onPressed: nav.pauseSession,
                            icon: const Icon(Icons.pause_circle_outline_rounded),
                            label: const Text('Pause'),
                          ),
                          OutlinedButton.icon(
                            onPressed: nav.restartSession,
                            icon: const Icon(Icons.replay_rounded),
                            label: const Text('Restart'),
                          ),
                          TextButton.icon(
                            onPressed: nav.exitSession,
                            icon: const Icon(Icons.exit_to_app_rounded),
                            label: const Text('Exit'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SimplePlaceholderTab extends StatelessWidget {
  const _SimplePlaceholderTab({
    required this.title,
    required this.icon,
    required this.message,
  });

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Icon(icon, color: scheme.primary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTabView extends StatelessWidget {
  const _SettingsTabView({
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Settings', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Appearance', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (selection) =>
                        onThemeModeChanged(selection.first),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
