import '../models/practice_session.dart';
import '../models/user_preferences.dart';

/// Placeholder state container for BoundaryBuddy.
/// Will extend Flutter's `ChangeNotifier` once the Flutter SDK is initialised.
class AppState {
  AppState({
    List<PracticeSession>? sessions,
    UserPreferences? preferences,
  })  : _sessions = sessions ?? [],
        _preferences = preferences ?? const UserPreferences();

  final List<PracticeSession> _sessions;
  UserPreferences _preferences;

  List<PracticeSession> get sessions => List.unmodifiable(_sessions);
  UserPreferences get preferences => _preferences;

  void addSession(PracticeSession session) {
    _sessions.insert(0, session);
  }

  void updatePreferences(UserPreferences next) {
    _preferences = next;
  }

  int get totalCompleted => _sessions.length;
  int get replayCount => _sessions.where((s) => s.isReplay).length;
}
