import '../models/phrase_entry.dart';
import '../models/scenario_category.dart';

/// Bundled, offline example phrases covering boundary statements, help
/// requests, and calm responses to repeated pressure.
abstract final class PhraseLibraryRepository {
  static const List<PhraseEntry> bundled = [
    // Saying no / boundary statements
    PhraseEntry(
      id: 'bn_1',
      text: 'I am not available for this tonight.',
      category: ScenarioCategory.sayingNo,
      note: 'Direct, brief, and does not invent an excuse.',
    ),
    PhraseEntry(
      id: 'bn_2',
      text: 'I cannot take this on right now, but I hope it works out.',
      category: ScenarioCategory.sayingNo,
      note: 'Clear no with a warm close.',
    ),
    PhraseEntry(
      id: 'bn_3',
      text: 'I need to keep this evening for rest.',
      category: ScenarioCategory.sayingNo,
      note: 'Names your own need without over-explaining.',
    ),
    PhraseEntry(
      id: 'bn_4',
      text: 'I can help for twenty minutes tomorrow, not tonight.',
      category: ScenarioCategory.sayingNo,
      note: 'Offers only what genuinely works for you.',
    ),
    PhraseEntry(
      id: 'bn_5',
      text: 'Thanks for thinking of me. I am going to pass this time.',
      category: ScenarioCategory.sayingNo,
      note: 'Polite refusal that leaves no false hope.',
    ),

    // Asking for help
    PhraseEntry(
      id: 'ah_1',
      text: 'Could you help me work out which of these tasks matters most first?',
      category: ScenarioCategory.askingForHelp,
      note: 'Specific, practical, and easy to act on.',
    ),
    PhraseEntry(
      id: 'ah_2',
      text: 'I have the outline done and need two more days to finish the analysis.',
      category: ScenarioCategory.askingForHelp,
      note: 'Shows progress and states a concrete request.',
    ),
    PhraseEntry(
      id: 'ah_3',
      text: 'Could you explain the rubric once more so I can check my approach?',
      category: ScenarioCategory.askingForHelp,
      note: 'Asks for clarification early rather than guessing.',
    ),
    PhraseEntry(
      id: 'ah_4',
      text: 'I could use someone to listen for a few minutes, not solve it.',
      category: ScenarioCategory.askingForHelp,
      note: 'Names the kind of support that would help most.',
    ),
    PhraseEntry(
      id: 'ah_5',
      text: 'I am at capacity today. Can we review priorities together?',
      category: ScenarioCategory.askingForHelp,
      note: 'Raises workload calmly and invites a plan.',
    ),

    // Calm responses under pressure
    PhraseEntry(
      id: 'cp_1',
      text: 'I understand this matters to you, and my answer is still no.',
      category: ScenarioCategory.handlingPushyPeople,
      note: 'Acknowledges the other person while holding your limit.',
    ),
    PhraseEntry(
      id: 'cp_2',
      text: 'I am going to stick with what I said earlier.',
      category: ScenarioCategory.handlingPushyPeople,
      note: 'Calm broken-record repetition without debating.',
    ),
    PhraseEntry(
      id: 'cp_3',
      text: 'I am not discussing this further right now. Let us talk tomorrow.',
      category: ScenarioCategory.handlingPushyPeople,
      note: 'Ends a loop politely and creates space.',
    ),
    PhraseEntry(
      id: 'cp_4',
      text: 'I can hear you are stressed, and I still need to leave at five.',
      category: ScenarioCategory.handlingPushyPeople,
      note: 'Recognises pressure without absorbing it.',
    ),
    PhraseEntry(
      id: 'cp_5',
      text: 'I would like to finish my point before we move on.',
      category: ScenarioCategory.handlingPushyPeople,
      note: 'Reclaims the floor calmly when interrupted.',
    ),
  ];

  static List<PhraseEntry> filter(
    List<PhraseEntry> entries, {
    String query = '',
    ScenarioCategory? category,
    bool bookmarkedOnly = false,
    bool personalOnly = false,
  }) {
    final normalized = query.trim().toLowerCase();
    return entries.where((entry) {
      if (bookmarkedOnly && !entry.isBookmarked) return false;
      if (personalOnly && !entry.isPersonal) return false;
      if (category != null && entry.category != category) return false;
      if (normalized.isEmpty) return true;
      return entry.text.toLowerCase().contains(normalized) ||
          entry.note.toLowerCase().contains(normalized) ||
          entry.category.title.toLowerCase().contains(normalized);
    }).toList();
  }
}
