import '../models/dialogue_node.dart';
import '../models/response_option.dart';
import '../models/scenario.dart';

/// Builds a simple, supportive branching dialogue map for any [Scenario].
Map<String, DialogueNode> buildDialogueFor(Scenario scenario) {
  return {
    'start': DialogueNode(
      id: 'start',
      speaker: 'Other person',
      promptText: scenario.summary,
      allowFreeText: true,
      options: const [
        ResponseOption(
          id: 'opt_respectful',
          label: 'I understand, though I need to say no this time.',
          style: ResponseStyle.respectful,
          nextNodeId: 'pushback',
          strengthNote: 'Clear and respectful.',
          gentleTip: 'Keeping it brief helps the boundary stick.',
        ),
        ResponseOption(
          id: 'opt_hesitant',
          label: 'Sorry, maybe I could try if no one else can...',
          style: ResponseStyle.hesitant,
          nextNodeId: 'pushback',
          strengthNote: 'Warm and considerate.',
          gentleTip: 'Try trimming extra apologies so your limit is clearer.',
        ),
        ResponseOption(
          id: 'opt_blunt',
          label: 'No, I can’t do that.',
          style: ResponseStyle.blunt,
          nextNodeId: 'end',
          strengthNote: 'Direct and honest.',
          gentleTip: 'Adding one calm sentence can soften delivery if you wish.',
        ),
      ],
    ),
    'pushback': DialogueNode(
      id: 'pushback',
      speaker: 'Other person',
      promptText: 'Are you sure? It would really help me out if you changed your mind.',
      allowFreeText: true,
      options: [
        ResponseOption(
          id: 'opt_steady',
          label: scenario.samplePhrasing,
          style: ResponseStyle.respectful,
          nextNodeId: 'end',
          strengthNote: 'Calm and steady under pushback.',
        ),
        const ResponseOption(
          id: 'opt_time',
          label: 'I hear you, and my answer is still no today.',
          style: ResponseStyle.respectful,
          nextNodeId: 'end',
          strengthNote: 'Consistent and kind.',
        ),
      ],
    ),
    'end': const DialogueNode(
      id: 'end',
      speaker: 'BoundaryBuddy',
      promptText: 'Nice work finishing this practice round. Check your feedback below or replay to try a different reply.',
      isEnd: true,
    ),
  };
}
