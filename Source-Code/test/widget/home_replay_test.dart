import 'package:boundary_buddy/models/dashboard_summary.dart';
import 'package:boundary_buddy/models/scenario_category.dart';
import 'package:boundary_buddy/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('recent session replay triggers callback', (tester) async {
    RecentSessionItem? replayed;
    final summary = DashboardSummary(
      completedSessions: 1,
      categoriesPractised: 1,
      totalCategories: 3,
      recentSessions: const [
        RecentSessionItem(
          id: 's1',
          scenarioTitle: 'Declining a last-minute extra shift',
          category: ScenarioCategory.sayingNo,
          dateLabel: '23/12',
          takeaway: 'Short and clear worked.',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeScreen(
            summary: summary,
            onStartPractice: () {},
            onSelectCategory: (_) {},
            onReplaySession: (item) => replayed = item,
          ),
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Declining a last-minute extra shift'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Declining a last-minute extra shift'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Replay'));
    await tester.pump();

    expect(replayed, isNotNull);
    expect(replayed!.id, 's1');
  });
}
