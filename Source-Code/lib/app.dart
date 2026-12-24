import 'package:flutter/material.dart';

import 'models/dashboard_summary.dart';
import 'models/dialogue_message.dart';
import 'models/personal_practice_session.dart';
import 'models/scenario_category.dart';
import 'screens/conversation_screen.dart';
import 'screens/home_screen.dart';
import 'screens/phrase_library_screen.dart';
import 'screens/practice_builder_screen.dart';
import 'services/scenario_repository.dart';
import 'state/adaptive_practice_state.dart';
import 'state/navigation_state.dart';
import 'state/practice_builder_state.dart';
import 'state/phrase_library_state.dart';
import 'state/progress_state.dart';
import 'state/reflection_state.dart';
import 'state/settings_state.dart';
import 'services/conversation_draft_service.dart';
import 'theme/app_strings.dart';
import 'theme/app_theme.dart';
import 'widgets/adaptive_practice_card.dart';
import 'widgets/privacy_support_card.dart';
import 'widgets/reflection_progress_card.dart';
import 'widgets/session_controls_sheet.dart';
import 'widgets/session_reflection_sheet.dart';
import 'widgets/skills_summary_card.dart';
import 'widgets/weekly_practice_card.dart';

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
  final ReflectionState _reflections = ReflectionState();
  final PhraseLibraryState _phrases = PhraseLibraryState();
  final ProgressState _progress = ProgressState();
  final PracticeBuilderState _builder = PracticeBuilderState();
  final SettingsState _settings = SettingsState();

  @override
  void initState() {
    super.initState();
    _progress.initialize();
    _settings.initialize();
  }

  @override
  void dispose() {
    _nav.dispose();
    _adaptive.dispose();
    _reflections.dispose();
    _phrases.dispose();
    _progress.dispose();
    _builder.dispose();
    _settings.dispose();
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

  DashboardSummary _homeSummary() {
    final records = _progress.records;
    final recent = [...records]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return DashboardSummary(
      completedSessions: records.length,
      categoriesPractised: records.map((r) => r.category).toSet().length,
      totalCategories: ScenarioCategory.values.length,
      recentSessions: [
        for (final record in recent.take(3))
          RecentSessionItem(
            id: record.scenarioId,
            scenarioTitle: record.scenarioTitle,
            category: record.category,
            dateLabel:
                '${record.completedAt.day}/${record.completedAt.month}',
            takeaway: record.takeaway.isEmpty
                ? 'Completed practice session.'
                : record.takeaway,
          ),
      ],
    );
  }

  Future<void> _openReflectionSheet(String scenarioTitle) async {
    final reflection = await showSessionReflectionSheet(
      context,
      scenarioTitle: scenarioTitle,
    );
    if (!mounted || reflection == null) return;
    _reflections.addReflection(reflection);
    final matched = _adaptive.scenarios
        .where((item) => item.title == scenarioTitle)
        .firstOrNull;
    _progress.recordSession(
      scenarioId: matched?.id ?? scenarioTitle,
      scenarioTitle: matched?.title ?? scenarioTitle,
      category: matched?.category ?? ScenarioCategory.sayingNo,
      confidenceRating: reflection.confidenceRating,
      reflectionNote: reflection.reflectionNote,
      takeaway: reflection.takeaway,
    );
  }

  Future<void> _endSessionWithReflection() async {
    final title = _nav.activeScenarioTitle;
    if (title == null) return;
    await _openReflectionSheet(title);
    if (!mounted) return;
    _nav.exitSession();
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

  void _openPracticeBuilder(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => PracticeBuilderScreen(
          state: _builder,
          onStartSession: (session) {
            Navigator.of(routeContext).pop();
            _startPersonalSession(session);
          },
        ),
      ),
    );
  }

  void _startPersonalSession(PersonalPracticeSession session) {
    _nav.startPractice(title: session.title);
    final partner = session.partnerName.trim().isEmpty
        ? session.setting.defaultPartnerName
        : session.partnerName.trim();
    final followUp =
        session.followUpBeats.isEmpty ? null : session.followUpBeats.first.trim();

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ConversationScreen(
          scenarioTitle: session.title,
          partnerName: partner,
          enableSpokenPractice: _settings.spokenPracticeEnabled,
          initialMessages: [
            DialogueMessage(
              id: 'p1',
              sender: DialogueSender.partner,
              speakerName: partner,
              text: session.openingPrompt,
            ),
          ],
          choices: [
            ResponseChoice(
              id: 'pb_clear',
              label: 'I hear you. I am going to stick with what works for me.',
              toneTag: 'Clear and calm',
              nextPartnerReply: followUp?.isEmpty == true ? null : followUp,
              feedback: const FeedbackItem(
                toneSummary: 'Clear and respectful',
                whatWorked:
                    'You named your limit calmly without over-explaining.',
                alternativePhrase:
                    'I understand this matters to you, and my answer is still no.',
              ),
            ),
            ResponseChoice(
              id: 'pb_help',
              label: 'Could we look at another option that fits both of us?',
              toneTag: 'Open and practical',
              nextPartnerReply: followUp?.isEmpty == true ? null : followUp,
              feedback: const FeedbackItem(
                toneSummary: 'Collaborative and grounded',
                whatWorked:
                    'You invited a workable plan while staying respectful.',
                alternativePhrase:
                    'I cannot do this as asked. Could we find a different way?',
              ),
            ),
          ],
          onPause: () {
            Navigator.of(routeContext).pop();
            _nav.pauseSession();
          },
          onRestart: () {
            Navigator.of(routeContext).pop();
            _nav.restartSession();
            _startPersonalSession(session);
          },
          onExit: () {
            Navigator.of(routeContext).pop();
            _openReflectionSheet(session.title);
            _nav.exitSession();
          },
        ),
      ),
    );
  }

  void _openConversationDemo(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ConversationScreen(
          scenarioTitle: 'Saying No - Warm-up',
          partnerName: 'Sam',
          enableSpokenPractice: _settings.spokenPracticeEnabled,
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
            _openReflectionSheet('Saying No - Warm-up');
            _nav.exitSession();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        return MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _settings.themeMode,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(_settings.textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: ListenableBuilder(
            listenable: _nav,
            builder: (context, _) {
              return Scaffold(
                body: IndexedStack(
                  index: _nav.currentTab.index,
                  children: [
                    ListenableBuilder(
                      listenable: _progress,
                      builder: (context, _) => HomeScreen(
                        summary: _homeSummary(),
                        onStartPractice: () => _nav.startPractice(),
                        onSelectCategory: _nav.openCategory,
                        onReplaySession: (session) =>
                            _nav.startPractice(title: session.scenarioTitle),
                        adaptiveSection: AdaptivePracticeCard(
                          state: _adaptive,
                          onStartScenario: _startSuggestedScenario,
                          onChooseNewScenario: _chooseNewScenario,
                        ),
                        onOpenPhraseLibrary: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (routeContext) =>
                                PhraseLibraryScreen(state: _phrases),
                          ),
                        ),
                        reminderCard: _GentleReminderCard(
                          settings: _settings,
                          onOpenSettings: () => _nav.selectTab(AppTab.settings),
                        ),
                      ),
                    ),
                    _PracticeTabView(
                      nav: _nav,
                      spokenPracticeEnabled: _settings.spokenPracticeEnabled,
                      onOpenControls: () => _openSessionControls(context),
                      onOpenDemo: () => _openConversationDemo(context),
                      onOpenBuilder: () => _openPracticeBuilder(context),
                      onEndAndReflect: _endSessionWithReflection,
                    ),
                    _ProgressTabView(
                      reflections: _reflections,
                      progress: _progress,
                    ),
                    _SettingsTabView(
                      settings: _settings,
                      progress: _progress,
                      reflections: _reflections,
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
      },
    );
  }
}

class _PracticeTabView extends StatelessWidget {
  const _PracticeTabView({
    required this.nav,
    required this.spokenPracticeEnabled,
    required this.onOpenControls,
    required this.onOpenDemo,
    required this.onOpenBuilder,
    required this.onEndAndReflect,
  });

  final NavigationState nav;
  final bool spokenPracticeEnabled;
  final VoidCallback onOpenControls;
  final VoidCallback onOpenDemo;
  final VoidCallback onOpenBuilder;
  final VoidCallback onEndAndReflect;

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
                        onPressed: onOpenBuilder,
                        icon: const Icon(Icons.tune_rounded),
                        label: const Text('Build a personal practice'),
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
                        onPressed: onOpenBuilder,
                        icon: const Icon(Icons.tune_rounded),
                        label: const Text('Build a personal practice'),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextButton.icon(
                        onPressed: onEndAndReflect,
                        icon: const Icon(Icons.edit_note_rounded),
                        label: const Text('End session and reflect'),
                      ),
                      const SizedBox(height: AppSpacing.xs),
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

class _ProgressTabView extends StatelessWidget {
  const _ProgressTabView({
    required this.reflections,
    required this.progress,
  });

  final ReflectionState reflections;
  final ProgressState progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListenableBuilder(
        listenable: progress,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text('Progress', style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.md),
            WeeklyPracticeCard(weeklySummaries: progress.weeklySummaries()),
            SkillsSummaryCard(overview: progress.overview),
            ReflectionProgressCard(state: reflections),
          ],
        ),
      ),
    );
  }
}

class _GentleReminderCard extends StatelessWidget {
  const _GentleReminderCard({
    required this.settings,
    required this.onOpenSettings,
  });

  final SettingsState settings;
  final VoidCallback onOpenSettings;

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final suffix = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $suffix';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = settings.remindersEnabled;
    final time = _formatTime(settings.reminderTime);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              color: scheme.primary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    enabled ? 'Gentle reminder on' : 'Gentle practice reminders',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    enabled
                        ? 'A friendly nudge around $time, only if you want it. No streaks, no pressure.'
                        : 'If it helps, you can set an optional reminder. No streaks or guilt.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onOpenSettings,
              child: Text(enabled ? 'Change' : 'Set up'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTabView extends StatelessWidget {
  const _SettingsTabView({
    required this.settings,
    required this.progress,
    required this.reflections,
  });

  final SettingsState settings;
  final ProgressState progress;
  final ReflectionState reflections;

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final suffix = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $suffix';
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: settings.reminderTime,
      helpText: 'Choose a gentle reminder time',
    );
    if (picked != null) {
      await settings.setReminderTime(picked);
    }
  }

  Future<void> _confirmResetProgress(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset local progress?'),
        content: const Text(
          'This clears saved practice records and confidence check-ins on this device. '
          'You can always start again when you feel ready. There is no penalty or lost streak.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset progress'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await progress.resetProgress();
      reflections.clear();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Local progress was cleared. You can start fresh anytime.'),
            ),
          );
      }
    }
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete all local data?'),
        content: const Text(
          'This removes saved preferences, reminders, and practice history from this device. '
          'Nothing is stored in the cloud. You can use the app again right away.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete local data'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await progress.resetProgress();
      reflections.clear();
      await settings.resetToDefaults();
      await ConversationDraftService().clear();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Local data was deleted. Settings were reset to defaults.'),
            ),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => ListView(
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
                      selected: {settings.themeMode},
                      onSelectionChanged: (selection) =>
                          settings.setThemeMode(selection.first),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Text size', style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Make text easier to read. This applies across the app.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Slider(
                      value: settings.textScale,
                      min: 0.9,
                      max: 1.4,
                      divisions: 5,
                      label: '${(settings.textScale * 100).round()}%',
                      onChanged: (value) => settings.setTextScale(value),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Smaller', style: theme.textTheme.bodySmall),
                        Text('${(settings.textScale * 100).round()}%',
                            style: theme.textTheme.labelMedium),
                        Text('Larger', style: theme.textTheme.bodySmall),
                      ],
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
                      value: settings.spokenPracticeEnabled,
                      onChanged: settings.setSpokenPracticeEnabled,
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
                    Text('Gentle reminders', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Optional, kind nudges to practise when it suits you. '
                      'No streaks, no missed-day penalties, and no guilt.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Enable reminders'),
                      subtitle: Text(
                        settings.remindersEnabled
                            ? 'Reminder time: ${_formatTime(settings.reminderTime)} (local)'
                            : 'Reminders are off.',
                      ),
                      value: settings.remindersEnabled,
                      onChanged: settings.setRemindersEnabled,
                    ),
                    if (settings.remindersEnabled)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () => _pickReminderTime(context),
                          icon: const Icon(Icons.schedule_rounded),
                          label: Text('Change time (${_formatTime(settings.reminderTime)})'),
                        ),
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
                    Text('Your data', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Your practice data stays on this device. Transcripts are not saved as recordings and there is no background recording. '
                      'You can delete data anytime with no penalty.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: () => _confirmResetProgress(context),
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: const Text('Reset progress'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton.icon(
                      onPressed: () => _confirmDeleteAll(context),
                      icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
                      label: Text('Delete all local data', style: TextStyle(color: scheme.error)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const PrivacySupportCard(),
          ],
        ),
      ),
    );
  }
}
