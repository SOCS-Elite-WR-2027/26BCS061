import '../models/session_reflection.dart';

/// Plain-English labels for the user's own 1-5 confidence check-ins.
String confidenceRatingLabel(int rating) {
  switch (rating) {
    case 1:
      return '1 - Still finding my words';
    case 2:
      return '2 - A little unsure';
    case 3:
      return '3 - Getting comfortable';
    case 4:
      return '4 - Fairly confident';
    case 5:
      return '5 - Felt ready';
    default:
      return '$rating - Self-rated';
  }
}

/// Summary of a user's own over-time reflections, with no claims about
/// real-world ability or mental health.
class ReflectionProgressSummary {
  const ReflectionProgressSummary({
    required this.reflections,
    required this.ratedReflections,
    required this.averageSelfRating,
    required this.trendLabel,
  });

  /// Chronological (oldest first) list of reflections.
  final List<SessionReflection> reflections;
  final List<SessionReflection> ratedReflections;
  final double? averageSelfRating;
  final String trendLabel;

  static const String disclaimer =
      'These notes and ratings are only your own practice reflections. '
      'They do not measure real-world ability, confidence in every situation, or mental health.';
}

/// Pure-Dart helper for comparing a user's own ratings over time.
abstract final class ReflectionProgressService {
  static ReflectionProgressSummary summarize(
    Iterable<SessionReflection> input,
  ) {
    final chronological = [...input]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final rated = chronological
        .where((entry) => entry.confidenceRating != null)
        .toList();

    final double? average = rated.isEmpty
        ? null
        : rated
                .fold<int>(
                  0,
                  (sum, entry) => sum + (entry.confidenceRating ?? 0),
                ) /
            rated.length;

    String trend;
    if (rated.length < 2) {
      trend = 'Record two or more optional ratings to see your own pattern.';
    } else {
      final first = rated.first.confidenceRating!;
      final last = rated.last.confidenceRating!;
      if (last > first) {
        trend =
            'Your own check-ins moved from $first to $last across ${rated.length} sessions.';
      } else if (last < first) {
        trend =
            'Your own check-ins moved from $first to $last. Practice can feel different from day to day.';
      } else {
        trend =
            'Your own check-ins stayed around $last across ${rated.length} sessions.';
      }
    }

    return ReflectionProgressSummary(
      reflections: List.unmodifiable(chronological),
      ratedReflections: List.unmodifiable(rated),
      averageSelfRating: average,
      trendLabel: trend,
    );
  }
}
