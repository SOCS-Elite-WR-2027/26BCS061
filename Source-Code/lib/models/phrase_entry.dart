import 'scenario_category.dart';

/// A short, reusable phrase for practising respectful boundaries.
class PhraseEntry {
  const PhraseEntry({
    required this.id,
    required this.text,
    required this.category,
    required this.note,
    this.isPersonal = false,
    this.isBookmarked = false,
  });

  final String id;
  final String text;
  final ScenarioCategory category;
  final String note;
  final bool isPersonal;
  final bool isBookmarked;

  PhraseEntry copyWith({
    String? text,
    ScenarioCategory? category,
    String? note,
    bool? isBookmarked,
  }) {
    return PhraseEntry(
      id: id,
      text: text ?? this.text,
      category: category ?? this.category,
      note: note ?? this.note,
      isPersonal: isPersonal,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
