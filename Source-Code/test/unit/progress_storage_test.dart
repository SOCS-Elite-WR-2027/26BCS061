import 'package:boundary_buddy/models/practice_record.dart';
import 'package:boundary_buddy/models/scenario_category.dart';
import 'package:boundary_buddy/services/progress_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ProgressStorageService / PracticeRecord', () {
    test('saves and loads records (round trip)', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = ProgressStorageService(prefs: prefs);

      final records = [
        PracticeRecord(
          scenarioId: 's1',
          scenarioTitle: 'Saying no',
          category: ScenarioCategory.sayingNo,
          completedAt: DateTime.parse('2026-12-23T10:00:00.000'),
          confidenceRating: 4,
          reflectionNote: 'felt ok',
          takeaway: 'keep it short',
        ),
      ];

      await service.save(records);
      final loaded = await service.load();

      expect(loaded, hasLength(1));
      expect(loaded.first.scenarioId, 's1');
      expect(loaded.first.category, ScenarioCategory.sayingNo);
      expect(loaded.first.confidenceRating, 4);
      expect(loaded.first.takeaway, 'keep it short');
    });

    test('loads empty when no stored data', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = ProgressStorageService(prefs: prefs);

      final loaded = await service.load();
      expect(loaded, isEmpty);
    });

    test('tolerates malformed stored data', () async {
      SharedPreferences.setMockInitialValues({
        ProgressStorageService.storageKey: 'not-json',
      });
      final prefs = await SharedPreferences.getInstance();
      final service = ProgressStorageService(prefs: prefs);

      final loaded = await service.load();
      expect(loaded, isEmpty);
    });

    test('PracticeRecord.fromJson rejects invalid/missing data', () {
      expect(PracticeRecord.fromJson({'scenarioId': 'x'}), isNull);
      expect(
        PracticeRecord.fromJson({
          'scenarioId': 's1',
          'scenarioTitle': 'T',
          'category': 'notARealCategory',
          'completedAt': '2026-12-23T10:00:00.000',
        }),
        isNull,
      );
      expect(
        PracticeRecord.fromJson({
          'scenarioId': 's1',
          'scenarioTitle': 'T',
          'category': ScenarioCategory.sayingNo.name,
          'completedAt': 'not-a-date',
        }),
        isNull,
      );
    });

    test('PracticeRecord clamps/ignores out-of-range confidence rating', () {
      final record = PracticeRecord.fromJson({
        'scenarioId': 's1',
        'scenarioTitle': 'T',
        'category': ScenarioCategory.sayingNo.name,
        'completedAt': '2026-12-23T10:00:00.000',
        'confidenceRating': 9,
      });
      expect(record, isNotNull);
      expect(record!.confidenceRating, isNull);
    });
  });
}
