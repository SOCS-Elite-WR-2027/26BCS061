import 'package:flutter/material.dart';

import 'models/dashboard_summary.dart';
import 'models/dialogue_message.dart';
import 'models/scenario_category.dart';
import 'screens/conversation_screen.dart';
import 'screens/home_screen.dart';
import 'services/scenario_repository.dart';
import 'state/adaptive_practice_state.dart';
import 'state/navigation_state.dart';
import 'theme/app_strings.dart';
import 'theme/app_theme.dart';
import 'widgets/adaptive_practice_card.dart';
import 'widgets/session_controls_sheet.dart';

/// Root widget for BoundaryBuddy with persistent 4-tab navigation.
class BoundaryBuddyApp extends StatefulWidget {
  const BoundaryBuddyApp({super.key});

  @override
  State<BoundaryBuddyApp> createState() => _BoundaryBuddyAppState();
}

class _BoundaryBuddyAppState extends State<BoundaryBuddyApp> {
  final NavigationState _nav = NavigationState();
  final AdaptivePracticeState _adaptive = AdaptivePracticeState(
    scenarios: ScenarioRepository().getAll(),
  );
  ThemeMode _themeMode = ThemeMode.system;
  bool _spokenPracticeEnabled = false;

  @override
  void dispose() {
    _nav.dispose();
    _adaptive.dispose();
    super.dispose();
  }

  void _startSuggestedScenario(String scenarioId) {
    final scenario = _adaptive.scenarios
        .where((item) => item.id == scenarioId)
        .firstOrNull;
    _nav.startPractice(title: scenario?.title ?? 'Practice session');
  }

  void _chooseNewScenario() {
    final goalCategory = _adaptive.goals
        .map((goal) => goal.category)
        .whereType<ScenarioCategory>()
        .firstOrNull;
    _nav.openCategory(goalCategory ?? ScenarioCategory.sayingNo);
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

  void _openConversationDemo(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ConversationScreen(
          scenarioTitle: 'Saying No — Warm-up',
          partnerName: 'Sam',
          enableSpokenPractice: _spokenPracticeEnabled,
          initialMessages: const [
            DialogueMessage(
              id: 'p1',
              sender: DialogueSender.partner,
              speakerName: 'Sam',
              text:
                  'Hey, could you cover my shift tonight? I know it is last minute.',
            ),
          ],
          choices: const [
            ResponseChoice(
              id: 'c1',
              label: 'I can\'t cover tonight, but I hope you can find someone.',
              toneTag: 'Clear and kind',
              nextPartnerReply: 'Thanks for being honest. I\'ll ask around.',
              feedback: FeedbackItem(
                toneSummary: 'Clear and respectful',
                whatWorked:
                    'You said no directly and kept the message respectful.',
                alternativePhrase:
                    'I\'m not available tonight, so I can\'t cover this shift.',
              ),
            ),
            ResponseChoice(
              id: 'c2',
              label: 'I\'m not available tonight. I can help you look tomorrow.',
              toneTag: 'Boundary + option',
              nextPartnerReply: 'That would help. Thanks for offering what works.',
              feedback: FeedbackItem(
                toneSummary: 'Firm with a small offer',
                whatWorked:
                    'You protected your boundary and offered only what you can do.',
                alternativePhrase:
                    'I can\'t do tonight. If it helps, I can check schedules tomorrow.',
              ),
            ),
          ],
          onPause: () {
            Navigator.of(context).pop();
            _nav.pauseSession();
          },
          onRestart: () {
            Navigator.of(context).pop();
            _nav.restartSession();
            _openConversationDemo(this.context);
          },
          onExit: () {
            Navigator.of(context).pop();
            _nav.exitSession();
          },
        ),
      ),
    );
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
                  adaptiveSection: AdaptivePracticeCard(
                    state: _adaptive,
                    onStartScenario: _startSuggestedScenario,
                    onChooseNewScenario: _chooseNewScenario,
                  ),
                ),
                _PracticeTabView(
                  nav: _nav,
                  spokenPracticeEnabled: _spokenPracticeEnabled,
                  onOpenControls: () => _openSessionControls(context),
                  onOpenDemo: () => _openConversationDemo(context),
                ),
                const _SimplePlaceholderTab(
                  title: 'Progress',
                  icon: Icons.insights_outlined,
                  message:
                      'Your completed sessions, streaks, and replays will appear here.',
                ),
                _SettingsTabView(
                  themeMode: _themeMode,
                  spokenPracticeEnabled: _spokenPracticeEnabled,
                  onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
                  onSpokenPracticeChanged: (value) =>
                      setState(() => _spokenPracticeEnabled = value),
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
    required this.spokenPracticeEnabled,
    required this.onOpenControls,
    required this.onOpenDemo,
  });

  final NavigationState nav;
  final bool spokenPracticeEnabled;
  final VoidCallback onOpenControls;
  final VoidCallback onOpenDemo;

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
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton.icon(
                        onPressed: onOpenDemo,
                        icon: const Icon(Icons.forum_outlined),
                        label: Text(
                          spokenPracticeEnabled
                              ? 'Open conversation demo (spoken practice on)'
                              : 'Open conversation demo',
                        ),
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
                      const SizedBox(height: AppSpacing.sm),
                      TextButton.icon(
                        onPressed: onOpenDemo,
                        icon: const Icon(Icons.forum_outlined),
                        label: const Text('Open conversation demo'),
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
    required this.spokenPracticeEnabled,
    required this.onThemeModeChanged,
    required this.onSpokenPracticeChanged,
  });

  final ThemeMode themeMode;
  final bool spokenPracticeEnabled;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<bool> onSpokenPracticeChanged;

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
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Practice options', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Spoken practice (opt-in)'),
                    subtitle: const Text(
                      'Shows microphone controls and an editable transcript. '
                      'Wording feedback uses transcript text only; no vocal tone or emotion is inferred. '
                      'You can always type instead.',
                    ),
                    value: spokenPracticeEnabled,
                    onChanged: onSpokenPracticeChanged,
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
