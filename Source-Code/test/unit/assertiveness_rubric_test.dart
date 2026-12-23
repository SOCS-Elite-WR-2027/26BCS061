import 'package:boundary_buddy/services/assertiveness_rubric.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AssertivenessRubric', () {
    test('recognises concise & direct boundary without penalizing no apology', () {
      final result = AssertivenessRubric.evaluate("I can't take this on tonight.");
      expect(result.styleRecognised, 'Concise & direct');
      final boundary = result.criteria.firstWhere((c) => c.name == 'Direct boundary');
      final respectful = result.criteria.firstWhere((c) => c.name == 'Respectful language');
      expect(boundary.label, 'Clear');
      expect(respectful.label, 'Respectful');
      expect(result.summaryNote.toLowerCase(), contains('no apology'));
    });

    test('recognises warm & direct when boundary and warmth are present', () {
      final result = AssertivenessRubric.evaluate(
        "Thanks for asking, but I can't help tonight. I hope it goes well.",
      );
      expect(result.styleRecognised, 'Warm & direct');
      final escalation = result.criteria.firstWhere((c) => c.name == 'Unnecessary escalation');
      expect(escalation.label, 'None');
    });

    test('recognises clear help-seeking request', () {
      final result = AssertivenessRubric.evaluate(
        'Could you please help clarify the priority so I can plan?',
      );
      expect(result.styleRecognised, 'Clear help-seeking');
      final request = result.criteria.firstWhere((c) => c.name == 'Clear request');
      expect(request.label, 'Present');
    });

    test('flags unnecessary escalation but stays non-judgmental', () {
      final result = AssertivenessRubric.evaluate(
        'Stop asking. This is ridiculous and you always do this.',
      );
      expect(result.styleRecognised, 'Firm under pressure');
      final respectful = result.criteria.firstWhere((c) => c.name == 'Respectful language');
      final escalation = result.criteria.firstWhere((c) => c.name == 'Unnecessary escalation');
      expect(respectful.label, 'Could soften');
      expect(escalation.label, 'Noticeable');
      expect(result.suggestedAlternative, isNotEmpty);
    });

    test('handles open/exploratory response', () {
      final result = AssertivenessRubric.evaluate('Hmm, maybe.');
      expect(result.styleRecognised, 'Open / exploratory');
      final boundary = result.criteria.firstWhere((c) => c.name == 'Direct boundary');
      expect(boundary.label, 'Open-ended');
    });
  });
}
