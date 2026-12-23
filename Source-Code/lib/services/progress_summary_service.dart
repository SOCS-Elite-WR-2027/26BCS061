import '../models/practice_record.dart';
import '../models/scenario_category.dart';

/// One calendar week (Monday to Sunday) of participation data.
class WeeklyPracticeSummary {
  const WeeklyPracticeSummary({
    required this.weekStart,
    required this.records,
    required this.daysPractised,
    required this.averageSelfRating,
  });

  final DateTime weekStart;
  final List<PracticeRecord> records;
  final Set<int> daysPractised;
  final double? averageSelfRating;

  int get sessionCount => records.length;
}

/// Count of how often a category was practised.
class SkillPracticeCount {
  const SkillPracticeCount({required this.category, required this.count});

  final ScenarioCategory category;
  final int count;
}

/// Overall locally-stored participation summary.
class PracticeProgressOverview {
  const PracticeProgressOverview({
    required this.records,
    required this.skillCounts,
    required this.totalSessions,
  });

  final List<PracticeRecord> records;
  final List<SkillPracticeCount> skillCounts;
  final int totalSessions;

  static const String disclaimer =
      'This shows your participation and your own optional check-ins. '
      'It does not measure improvement in real-world communication or mental health.';
}

/// Pure-Dart weekly and skill summaries built from local practice records.
abstract final class ProgressSummaryService {
  /// Returns [weeks] weekly summaries ending with the week containing [now].
  static List<WeeklyPracticeSummary> weeklySummaries(
    List<PracticeRecord> records, {
    DateTime? now,
    int weeks = 4,
  }) {
    final reference = now ?? DateTime.now();
    final currentWeekStart = _mondayOf(reference);

    return List.generate(weeks, (index) {
      final start = currentWeekStart.subtract(
        Duration(days: 7 * (weeks - 1 - index)),
      );
      final end = start.add(const Duration(days: 7));
      final weekRecords = records.where((record) {
        return !record.completedAt.isBefore(start) &&
            record.completedAt.isBefore(end);
      }).toList();
      final rated = weekRecords
          .where((record) => record.confidenceRating != null)
          .toList();
      final double? average = rated.isEmpty
          ? null
          : rated.fold<int>(
                  0,
                  (sum, record) => sum + (record.confidenceRating ?? 0),
                ) /
              rated.length;

      return WeeklyPracticeSummary(
        weekStart: start,
        records: weekRecords,
        daysPractised: weekRecords
            .map((record) => record.completedAt.weekday)
            .toSet(),
        averageSelfRating: average,
      );
    });
  }

  static PracticeProgressOverview overview(List<PracticeRecord> records) {
    final counts = <ScenarioCategory, int>{
      for (final category in ScenarioCategory.values) category: 0,
    };
    for (final record in records) {
      counts[record.category] = (counts[record.category] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return PracticeProgressOverview(
      records: List.unmodifiable(records),
      skillCounts: [
        for (final entry in sorted)
          SkillPracticeCount(category: entry.key, count: entry.value),
      ],
      totalSessions: records.length,
    );
  }

  static DateTime _mondayOf(DateTime date) {
    final daysSinceMonday = date.weekday - 1;
    return DateTime(date.year, date.month, date.day - daysSinceMonday);
  }
}
