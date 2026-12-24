import 'package:boundary_buddy/models/dialogue_message.dart';
import 'package:boundary_buddy/screens/conversation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildApp({
    bool spoken = false,
    VoidCallback? onPause,
    VoidCallback? onRestart,
    VoidCallback? onExit,
  }) {
    return MaterialApp(
      home: ConversationScreen(
        scenarioTitle: 'Test scenario',
        partnerName: 'Sam',
        enableSpokenPractice: spoken,
        initialMessages: const [
          DialogueMessage(
            id: 'p1',
            sender: DialogueSender.partner,
            speakerName: 'Sam',
            text: 'Can you cover my shift tonight?',
          ),
        ],
        choices: const [
          ResponseChoice(
            id: 'c1',
            label: "I can't cover tonight, but I hope you can find someone.",
            toneTag: 'Clear and kind',
            nextPartnerReply: 'Thanks for being honest.',
            feedback: FeedbackItem(
              toneSummary: 'Clear and respectful',
              whatWorked: 'You said no directly.',
              alternativePhrase: "I'm not available tonight.",
            ),
          ),
        ],
        onPause: onPause ?? () {},
        onRestart: onRestart ?? () {},
        onExit: onExit ?? () {},
      ),
    );
  }

  testWidgets('shows messages, custom reply and feedback; pause dialog', (tester) async {
    var paused = false;
    var restarted = false;
    var exited = false;

    await tester.pumpWidget(buildApp(
      onPause: () => paused = true,
      onRestart: () => restarted = true,
      onExit: () => exited = true,
    ));

    expect(find.text('Can you cover my shift tonight?'), findsOneWidget);
    expect(find.text("I can't cover tonight, but I hope you can find someone."), findsOneWidget);

    // send custom reply
    await tester.enterText(find.byType(TextField), "I can't do it tonight, sorry to hear that.");
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pumpAndSettle();

    expect(find.text("I can't do it tonight, sorry to hear that."), findsOneWidget);
    // feedback shown
    expect(find.text('What worked well'), findsOneWidget);
    expect(find.textContaining('said no clearly'), findsWidgets);

    // pause -> shows controls
    await tester.tap(find.byTooltip('Pause, restart, or exit conversation'));
    await tester.pumpAndSettle();
    expect(find.text('Session options'), findsOneWidget);

    await tester.tap(find.text('Pause and save place'));
    await tester.pumpAndSettle();
    expect(paused, isTrue);
    expect(restarted, isFalse);
    expect(exited, isFalse);
  });

  testWidgets('choice selection adds reply and feedback; restart/exit actions', (tester) async {
    var restarted = 0;
    var exited = 0;

    await tester.pumpWidget(buildApp(
      onRestart: () => restarted++,
      onExit: () => exited++,
    ));

    await tester.tap(find.text("I can't cover tonight, but I hope you can find someone."));
    await tester.pumpAndSettle();

    expect(find.text('Thanks for being honest.'), findsOneWidget);
    expect(find.text('Clear and respectful'), findsWidgets);

    // restart
    await tester.tap(find.byTooltip('Pause, restart, or exit conversation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart conversation'));
    await tester.pumpAndSettle();
    expect(restarted, 1);

    // exit
    await tester.tap(find.byTooltip('Pause, restart, or exit conversation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exit to Home'));
    await tester.pumpAndSettle();
    expect(exited, 1);
  });

  testWidgets('empty reply shows gentle notice and does not add message', (tester) async {
    await tester.pumpWidget(buildApp());

    await tester.tap(find.byTooltip('Send reply'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Reply is empty'), findsOneWidget);
    // only initial partner message present
    expect(find.text('You'), findsNothing);
  });
}
