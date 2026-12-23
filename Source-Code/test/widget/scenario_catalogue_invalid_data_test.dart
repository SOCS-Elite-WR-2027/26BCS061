import 'package:boundary_buddy/models/scenario.dart';
import 'package:boundary_buddy/models/scenario_category.dart';
import 'package:boundary_buddy/screens/scenario_catalogue_screen.dart';
import 'package:boundary_buddy/services/scenario_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepo extends ScenarioRepository {
  const _FakeRepo();

  @override
  List<Scenario> getAll() => const [
        Scenario(
          id: 'ok',
          title: 'Valid scenario',
          category: ScenarioCategory.sayingNo,
          difficulty: ScenarioDifficulty.gentle,
          context: 'ctx',
          learningGoal: 'goal',
          estimatedMinutes: 3,
          startNodeId: 'start',
        ),
        Scenario(
          id: '',
          title: 'Broken scenario',
          category: ScenarioCategory.sayingNo,
          difficulty: ScenarioDifficulty.gentle,
          context: 'ctx',
          learningGoal: 'goal',
          estimatedMinutes: 3,
          startNodeId: 'start',
        ),
      ];

  @override
  int get invalidScenarioCount => 1;

  @override
  List<Scenario> filter({String query = '', ScenarioCategory? category, Set<String> skippedIds = const {}}) {
    return getAll().where((s) => s.id.isNotEmpty && !skippedIds.contains(s.id)).toList();
  }
}

void main() {
  testWidgets('invalid scenario data is skipped with a calm notice', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: ScenarioCatalogueScreen(onChooseScenario: _noop, repository: _FakeRepo()),
    ));

    expect(find.text('Valid scenario'), findsOneWidget);
    expect(find.text('Broken scenario'), findsNothing);
    expect(find.textContaining('Some unavailable scenario data was skipped'), findsOneWidget);
  });
}

void _noop(Scenario _) {}
