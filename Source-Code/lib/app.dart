import 'package:flutter/material.dart';

import 'models/scenario.dart';
import 'screens/home_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Root widget for BoundaryBuddy with Material 3 light/dark themes
/// and bottom navigation (no sign-in required).
class BoundaryBuddyApp extends StatefulWidget {
  const BoundaryBuddyApp({super.key, required this.appState});

  final AppState appState;

  @override
  State<BoundaryBuddyApp> createState() => _BoundaryBuddyAppState();
}

class _BoundaryBuddyAppState extends State<BoundaryBuddyApp> {
  int _selectedIndex = 0;

  void _openPractice([ScenarioCategory? category]) {
    setState(() => _selectedIndex = 1);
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
      const _PlaceholderTab(
        title: 'Practice',
        message: 'Scenario selection and branching conversations come next.',
      ),
      const _PlaceholderTab(
        title: 'Journal',
        message: 'Your saved sessions and personal scripts will appear here.',
      ),
      const _PlaceholderTab(
        title: 'Progress',
        message: 'Gentle milestones and confidence trends will appear here.',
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
              icon: Icon(Icons.book_outlined),
              selectedIcon: Icon(Icons.book_rounded),
              label: 'Journal',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'Progress',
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
