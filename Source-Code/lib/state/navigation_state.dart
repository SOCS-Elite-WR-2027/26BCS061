import 'package:flutter/foundation.dart';

import '../models/scenario_category.dart';

/// Top-level tabs in BoundaryBuddy's bottom navigation bar.
enum AppTab {
  home(label: 'Home'),
  practice(label: 'Practice'),
  progress(label: 'Progress'),
  settings(label: 'Settings');

  const AppTab({required this.label});

  final String label;
}

/// Manages tab navigation and preserves unfinished practice sessions
/// when the user switches between tabs or pauses a conversation.
class NavigationState extends ChangeNotifier {
  AppTab _currentTab = AppTab.home;
  ScenarioCategory? _selectedCategory;
  String? _activeScenarioTitle;
  bool _isSessionPaused = false;
  int _sessionStep = 0;

  AppTab get currentTab => _currentTab;
  ScenarioCategory? get selectedCategory => _selectedCategory;
  String? get activeScenarioTitle => _activeScenarioTitle;
  bool get isSessionPaused => _isSessionPaused;
  int get sessionStep => _sessionStep;

  bool get hasUnfinishedSession => _activeScenarioTitle != null;

  void selectTab(AppTab tab) {
    if (_currentTab == tab) return;
    // Automatically pause (preserve) an active session when leaving Practice.
    if (_currentTab == AppTab.practice && hasUnfinishedSession) {
      _isSessionPaused = true;
    }
    _currentTab = tab;
    notifyListeners();
  }

  void openCategory(ScenarioCategory category) {
    _selectedCategory = category;
    _activeScenarioTitle ??= '${category.title} — Warm-up';
    _isSessionPaused = false;
    _currentTab = AppTab.practice;
    notifyListeners();
  }

  void startPractice({String title = 'Saying No — Warm-up'}) {
    _activeScenarioTitle = title;
    _isSessionPaused = false;
    _currentTab = AppTab.practice;
    notifyListeners();
  }

  void advanceStep() {
    _sessionStep += 1;
    notifyListeners();
  }

  void pauseSession() {
    if (!hasUnfinishedSession) return;
    _isSessionPaused = true;
    notifyListeners();
  }

  void resumeSession() {
    if (!hasUnfinishedSession) return;
    _isSessionPaused = false;
    _currentTab = AppTab.practice;
    notifyListeners();
  }

  void restartSession() {
    if (!hasUnfinishedSession) return;
    _sessionStep = 0;
    _isSessionPaused = false;
    _currentTab = AppTab.practice;
    notifyListeners();
  }

  void exitSession() {
    _activeScenarioTitle = null;
    _selectedCategory = null;
    _isSessionPaused = false;
    _sessionStep = 0;
    _currentTab = AppTab.home;
    notifyListeners();
  }
}
