/// Record of one finished role-play exercise, used only to offer gentle,
/// pressure-free adaptive suggestions.
class CompletedExercise {
  const CompletedExercise({
    required this.scenarioId,
    required this.completedAt,
    this.foundDifficult = false,
    this.hintsUsed = 0,
    this.repeatCount = 0,
  });

  final String scenarioId;
  final DateTime completedAt;
  final bool foundDifficult;
  final int hintsUsed;
  final int repeatCount;

  CompletedExercise copyWith({
    bool? foundDifficult,
    int? hintsUsed,
    int? repeatCount,
    DateTime? completedAt,
  }) {
    return CompletedExercise(
      scenarioId: scenarioId,
      completedAt: completedAt ?? this.completedAt,
      foundDifficult: foundDifficult ?? this.foundDifficult,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      repeatCount: repeatCount ?? this.repeatCount,
    );
  }
}
