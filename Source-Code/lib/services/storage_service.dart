import '../models/practice_session.dart';
import '../models/user_preferences.dart';

/// Abstract local storage interface (backed by `shared_preferences` in Flutter).
/// BSD-3-Clause licensed, fully offline, zero paid APIs or cloud accounts.
abstract class StorageService {
  Future<List<PracticeSession>> loadSessions();
  Future<void> saveSessions(List<PracticeSession> sessions);
  Future<UserPreferences> loadPreferences();
  Future<void> savePreferences(UserPreferences preferences);
  Future<void> clearAll();
}
