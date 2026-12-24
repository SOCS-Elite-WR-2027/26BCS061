import 'package:boundary_buddy/app.dart';
import 'package:boundary_buddy/services/conversation_draft_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('settings can reset progress and delete local data', (tester) async {
    SharedPreferences.setMockInitialValues({
      'boundary_buddy_progress_v1':
          '[{"scenarioId":"s1","scenarioTitle":"Saying no","category":"sayingNo","completedAt":"2026-12-23T10:00:00.000","confidenceRating":4,"reflectionNote":"ok","takeaway":"short"}]',
      'boundary_buddy_settings_v1':
          '{"themeMode":"dark","textScale":1.2,"remindersEnabled":true,"reminderHour":9,"reminderMinute":30,"spokenPracticeEnabled":true}',
      ConversationDraftService.storageKey:
          '{"key":"k","text":"draft","transcript":"hi"}',
    });

    await tester.pumpWidget(const BoundaryBuddyApp());
    await tester.pumpAndSettle();

    // Go to settings tab
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    final settingsScrollable = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Reset progress'),
      300,
      scrollable: settingsScrollable,
    );
    expect(find.text('Reset progress'), findsOneWidget);
    expect(find.text('Delete all local data'), findsOneWidget);

    // Reset progress
    await tester.tap(find.text('Reset progress'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reset progress'));
    await tester.pumpAndSettle();

    expect(find.text('Local progress was cleared. You can start fresh anytime.'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('boundary_buddy_progress_v1'), '[]');
    // settings should remain (reset progress only)
    expect(prefs.getString('boundary_buddy_settings_v1'), isNotNull);

    // Delete all local data
    await tester.scrollUntilVisible(
      find.text('Delete all local data'),
      200,
      scrollable: settingsScrollable,
    );
    await tester.tap(find.text('Delete all local data'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete local data'));
    await tester.pumpAndSettle();

    expect(find.text('Local data was deleted. Settings were reset to defaults.'), findsOneWidget);
    expect(prefs.getString('boundary_buddy_settings_v1'), isNull);
    expect(prefs.getString(ConversationDraftService.storageKey), isNull);
  });
}
