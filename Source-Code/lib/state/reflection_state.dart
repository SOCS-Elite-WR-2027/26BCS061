import 'package:flutter/foundation.dart';

import '../models/session_reflection.dart';
import '../services/reflection_progress_service.dart';

/// Stores private session reflections in memory for this app session.
class ReflectionState extends ChangeNotifier {
  final List<SessionReflection> _reflections = [];

  List<SessionReflection> get reflections => List.unmodifiable(_reflections);

  ReflectionProgressSummary get summary =>
      ReflectionProgressService.summarize(_reflections);

  void addReflection(SessionReflection reflection) {
    if (!reflection.hasAnyContent) return;
    _reflections.add(reflection);
    notifyListeners();
  }

  /// Clears in-memory reflections (used when the user resets local progress).
  void clear() {
    if (_reflections.isEmpty) return;
    _reflections.clear();
    notifyListeners();
  }
}
