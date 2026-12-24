import 'package:boundary_buddy/models/scenario.dart';
import 'package:boundary_buddy/screens/scenario_catalogue_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('scenario selection triggers callback', (tester) async {
    Scenario? chosen;

    await tester.pumpWidget(
      MaterialApp(
        home: ScenarioCatalogueScreen(
          onChooseScenario: (scenario) => chosen = scenario,
        ),
      ),
    );

    expect(find.text('Scenario catalogue'), findsOneWidget);
    expect(find.text('Declining a last-minute extra shift'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Choose scenario').first);
    await tester.pump();

    expect(chosen, isNotNull);
    expect(chosen!.title, 'Declining a last-minute extra shift');
  });

  testWidgets('search filters scenarios and skip/undo works', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ScenarioCatalogueScreen(
          onChooseScenario: (_) {},
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'deadline');
    await tester.pumpAndSettle();

    expect(find.text('Asking for a deadline extension'), findsOneWidget);
    expect(find.text('Declining a last-minute extra shift'), findsNothing);

    // clear search
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Declining a last-minute extra shift'), findsOneWidget);

    // skip first scenario
    await tester.tap(find.widgetWithText(TextButton, 'Skip').first);
    await tester.pumpAndSettle(); // show snackbar
    expect(find.textContaining('Skipped for now'), findsOneWidget);
    expect(find.textContaining('no penalty'), findsWidgets);

    // undo
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Declining a last-minute extra shift'), findsOneWidget);
  });
}
