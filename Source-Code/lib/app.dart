import 'package:flutter/material.dart';

import 'models/practice_session.dart';
import 'models/scenario.dart';
import 'models/user_preferences.dart';
import 'screens/conversation_screen.dart';
import 'screens/home_screen.dart';
import 'screens/practice_hub_screen.dart';
import 'screens/settings_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Root widget for BoundaryBuddy with Material 3 light/dark themes
/// and easy navigation between Home, Practice, Progress, and Settings.
class BoundaryBuddyApp extends StatefulWidget {
  const BoundaryBuddyApp({super.key, required this.appState});

  final AppState appState;

  @override
  State<BoundaryBuddyApp> createState() => _BoundaryBuddyAppState();
}

class _BoundaryBuddyAppState extends State<BoundaryBuddyApp> {
  int _selectedIndex = 0;
  ScenarioCategory? _practiceCategory;

  void _openPractice([ScenarioCategory? category]) {
    setState(() {
      _practiceCategory = category;
      _selectedIndex = 1;
    });
  }

  void _onSelectScenario(BuildContext context, Scenario scenario) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConversationScreen(
          scenario: scenario,
          onComplete: (PracticeSession session) {
            setState(() => widget.appState.addSession(session));
          },
        ),
      ),
    );
  }

  void _updatePreferences(UserPreferences next) {
    setState(() => widget.appState.updatePreferences(next));
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onStartPractice: () => _openPractice(),
        onSelectCategory: _openPractice,
        recentSessions: widget.appState.sessions,
        totalCompleted: widget.appState.totalCompleted,
        replayCount: widget.appState.replayCount,
      ),
      PracticeHubScreen(
        initialCategory: _practiceCategory,
        onSelectScenario: (scenario) => _onSelectScenario(context, scenario),
      ),
      const _PlaceholderTab(
        title: 'Progress',
        message: 'Gentle milestones and confidence trends will appear here.',
      ),
      SettingsScreen(
        preferences: widget.appState.preferences,
        onChanged: _updatePreferences,
      ),
    ];

    return MaterialApp(
      title: 'BoundaryBuddy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: widget.appState.preferences.darkMode
          ? ThemeMode.dark
          : ThemeMode.system,
      home: Scaffold(
        body: screens[_selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.forum_outlined),
              selectedIcon: Icon(Icons.forum_rounded),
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
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
