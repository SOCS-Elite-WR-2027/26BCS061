import 'scenario_category.dart';

/// Lightweight record of a recently completed role-play session.
class RecentSessionItem {
  const RecentSessionItem({
    required this.id,
    required this.scenarioTitle,
    required this.category,
    required this.dateLabel,
    required this.takeaway,
  });

  final String id;
  final String scenarioTitle;
  final ScenarioCategory category;
  final String dateLabel;
  final String takeaway;
}

/// Summary data displayed on the Home dashboard.
class DashboardSummary {
  const DashboardSummary({
    required this.completedSessions,
    required this.categoriesPractised,
    required this.totalCategories,
    required this.recentSessions,
  });

  final int completedSessions;
  final int categoriesPractised;
  final int totalCategories;
  final List<RecentSessionItem> recentSessions;

  double get categoryProgress =>
      totalCategories == 0 ? 0 : categoriesPractised / totalCategories;

  static const DashboardSummary empty = DashboardSummary(
    completedSessions: 0,
    categoriesPractised: 0,
    totalCategories: 3,
    recentSessions: [],
  );
}
