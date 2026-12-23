import 'package:flutter/foundation.dart';

import '../models/personal_practice_session.dart';
import '../models/practice_builder_options.dart';
import '../models/practice_goal.dart';
import '../models/scenario.dart';
import '../services/personal_practice_template_service.dart';

/// Holds the user's builder choices and the generated editable preview.
class PracticeBuilderState extends ChangeNotifier {
  PracticeSetting _setting = PracticeSetting.workplace;
  PracticeGoal _goal = PracticeGoal.sayNoClearly;
  ScenarioDifficulty _difficulty = ScenarioDifficulty.gentle;
  String _partnerName = '';
  PersonalPracticeSession? _preview;

  PracticeSetting get setting => _setting;
  PracticeGoal get goal => _goal;
  ScenarioDifficulty get difficulty => _difficulty;
  String get partnerName => _partnerName;
  PersonalPracticeSession? get preview => _preview;

  void setSetting(PracticeSetting value) {
    _setting = value;
    _preview = null;
    notifyListeners();
  }

  void setGoal(PracticeGoal value) {
    _goal = value;
    _preview = null;
    notifyListeners();
  }

  void setDifficulty(ScenarioDifficulty value) {
    _difficulty = value;
    _preview = null;
    notifyListeners();
  }

  void setPartnerName(String value) {
    _partnerName = value;
    _preview = null;
    notifyListeners();
  }

  void generate() {
    _preview = PersonalPracticeTemplateService.generate(
      setting: _setting,
      goal: _goal,
      difficulty: _difficulty,
      partnerName: _partnerName.trim().isEmpty ? null : _partnerName,
    );
    notifyListeners();
  }

  void updatePreview(PersonalPracticeSession updated) {
    _preview = updated;
    notifyListeners();
  }
}
