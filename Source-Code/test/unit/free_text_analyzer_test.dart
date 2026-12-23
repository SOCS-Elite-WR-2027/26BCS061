import 'package:boundary_buddy/services/free_text_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FreeTextAnalyzer', () {
    test('returns friendly empty-reply result', () {
      final result = FreeTextAnalyzer.analyze('   ');
      expect(result.isAmbiguous, isTrue);
      expect(result.detectedStyle, 'Empty reply');
    });

    test('detects clear boundary', () {
      final result = FreeTextAnalyzer.analyze("I can't do that tonight.");
      expect(result.isAmbiguous, isFalse);
      expect(result.detectedStyle, 'Clear boundary');
      expect(result.matchedRules, contains('Clear refusal phrase'));
    });

    test('falls back honestly for unknown text', () {
      final result = FreeTextAnalyzer.analyze('hmm maybe purple elephant');
      expect(result.isAmbiguous, isTrue);
      expect(result.detectedStyle, 'Unclear / ambiguous');
      expect(result.feedback.toneSummary, contains('could not read'));
    });
  });
}
