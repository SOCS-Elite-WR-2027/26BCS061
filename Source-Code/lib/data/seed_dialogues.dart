import '../models/dialogue_node.dart';
import '../models/response_option.dart';
import '../models/scenario.dart';

/// Builds original, stereotype-free branching dialogues tailored to each [Scenario].
Map<String, DialogueNode> buildDialogueFor(Scenario scenario) {
  switch (scenario.id) {
    case 'no_extra_task':
      return _declineExtraTaskDialogue(scenario);
    case 'help_stuck_assignment':
      return _askTeacherForHelpDialogue(scenario);
    case 'help_clarify_instructions':
      return _askColleagueForHelpDialogue(scenario);
    case 'pressure_stay_late':
    case 'pressure_guilt_trip':
      return _repeatedPressureDialogue(scenario);
    default:
      return _defaultDialogue(scenario);
  }
}

Map<String, DialogueNode> _declineExtraTaskDialogue(Scenario scenario) => {
      'start': const DialogueNode(
        id: 'start',
        speaker: 'Colleague',
        promptText:
            'Hey, I know it is close to the deadline, but could you finish my slides too? You are faster at formatting.',
        allowFreeText: true,
        options: [
          ResponseOption(
            id: 'opt_clear_no',
            label: 'I can’t take on extra slides today because I’m finishing my own part.',
            style: ResponseStyle.respectful,
            nextNodeId: 'pushback',
            strengthNote: 'Clear, direct, and grounded in your workload.',
          ),
          ResponseOption(
            id: 'opt_alt',
            label: 'I can’t build them, though I can share the template I used.',
            style: ResponseStyle.respectful,
            nextNodeId: 'alt_response',
            strengthNote: 'Maintains your boundary while offering a small, fair option.',
          ),
          ResponseOption(
            id: 'opt_hesitant',
            label: 'Sorry, I’m really busy, maybe later if I have energy...',
            style: ResponseStyle.hesitant,
            nextNodeId: 'pushback',
            strengthNote: 'Considerate of your colleague.',
            gentleTip: 'Leaving the door open can invite follow-up pressure. Try a clearer no.',
          ),
        ],
      ),
      'pushback': DialogueNode(
        id: 'pushback',
        speaker: 'Colleague',
        promptText:
            'Come on, it would only take you twenty minutes. Are you sure you can’t squeeze it in?',
        allowFreeText: true,
        options: [
          ResponseOption(
            id: 'opt_hold_firm',
            label: scenario.samplePhrasing,
            style: ResponseStyle.respectful,
            nextNodeId: 'end',
            strengthNote: 'Steady and calm without over-explaining.',
          ),
          const ResponseOption(
            id: 'opt_redirect',
            label: 'I hear that it’s tight, and I still need to stick to my own tasks today.',
            style: ResponseStyle.respectful,
            nextNodeId: 'end',
            strengthNote: 'Acknowledges their stress while holding your boundary.',
          ),
        ],
      ),
      'alt_response': const DialogueNode(
        id: 'alt_response',
        speaker: 'Colleague',
        promptText:
            'Okay, fair enough. Sending the template actually helps me get started faster.',
        isEnd: true,
      ),
      'end': const DialogueNode(
        id: 'end',
        speaker: 'BoundaryBuddy',
        promptText:
            'You held a respectful boundary under follow-up pressure. Review your feedback or replay to explore another reply.',
        isEnd: true,
      ),
    };

Map<String, DialogueNode> _askTeacherForHelpDialogue(Scenario scenario) => {
      'start': const DialogueNode(
        id: 'start',
        speaker: 'Teacher',
        promptText: 'Hi! Do you have a question about the assignment?',
        allowFreeText: true,
        options: [
          ResponseOption(
            id: 'opt_specific',
            label: 'Yes, I tried the first step and got stuck on step two. Could you spare five minutes to point me in the right direction?',
            style: ResponseStyle.respectful,
            nextNodeId: 'follow_up',
            strengthNote: 'Specific, respectful of their time, and shows your effort.',
          ),
          const ResponseOption(
            id: 'opt_hesitant',
            label: 'Sorry to bother you, I probably just missed something obvious.',
            style: ResponseStyle.hesitant,
            nextNodeId: 'reassure',
            strengthNote: 'Polite approach.',
            gentleTip: 'You do not need to apologise for asking a learning question.',
          ),
        ],
      ),
      'reassure': const DialogueNode(
        id: 'reassure',
        speaker: 'Teacher',
        promptText: 'No bother at all—that is what office hours are for. Which part is unclear?',
        allowFreeText: true,
        options: [
          ResponseOption(
            id: 'opt_name_part',
            label: 'Could you explain what you are looking for in the conclusion section?',
            style: ResponseStyle.respectful,
            nextNodeId: 'end',
            strengthNote: 'Clear and easy for the teacher to answer.',
          ),
        ],
      ),
      'follow_up': const DialogueNode(
        id: 'follow_up',
        speaker: 'Teacher',
        promptText:
            'Of course. Show me what you have so far—asking early saves a lot of guesswork.',
        isEnd: true,
      ),
      'end': const DialogueNode(
        id: 'end',
        speaker: 'BoundaryBuddy',
        promptText:
            'Nice work asking for support clearly. Check your feedback below or replay to try a different phrasing.',
        isEnd: true,
      ),
    };

Map<String, DialogueNode> _askColleagueForHelpDialogue(Scenario scenario) => {
      'start': const DialogueNode(
        id: 'start',
        speaker: 'Colleague',
        promptText: 'Hey, I sent over the brief earlier—are you all set to start?',
        allowFreeText: true,
        options: [
          ResponseOption(
            id: 'opt_clarify',
            label: scenario.samplePhrasing,
            style: ResponseStyle.respectful,
            nextNodeId: 'clarified',
            strengthNote: 'Prevents rework by aligning on priorities early.',
          ),
          const ResponseOption(
            id: 'opt_timeframe',
            label: 'Could we take two minutes to confirm what needs to be done first and what can wait?',
            style: ResponseStyle.respectful,
            nextNodeId: 'clarified',
            strengthNote: 'Practical and calm request.',
          ),
        ],
      ),
      'clarified': const DialogueNode(
        id: 'clarified',
        speaker: 'Colleague',
        promptText:
            'Good catch—I didn’t realise I left the priority out. Start with the summary table, and the rest can wait until Friday.',
        isEnd: true,
      ),
      'end': const DialogueNode(
        id: 'end',
        speaker: 'BoundaryBuddy',
        promptText: 'Great job speaking up early to clarify expectations.',
        isEnd: true,
      ),
    };

Map<String, DialogueNode> _repeatedPressureDialogue(Scenario scenario) => {
      'start': DialogueNode(
        id: 'start',
        speaker: 'Virtual partner',
        promptText: scenario.summary,
        allowFreeText: true,
        options: [
          ResponseOption(
            id: 'opt_calm_no',
            label: scenario.samplePhrasing,
            style: ResponseStyle.respectful,
            nextNodeId: 'pressure_2',
            strengthNote: 'Respectful and clear right away.',
          ),
          const ResponseOption(
            id: 'opt_delay',
            label: 'I need a moment to check my schedule before I decide.',
            style: ResponseStyle.respectful,
            nextNodeId: 'pressure_2',
            strengthNote: 'Buys thinking space instead of rushing into a yes.',
          ),
        ],
      ),
      'pressure_2': const DialogueNode(
        id: 'pressure_2',
        speaker: 'Virtual partner',
        promptText:
            'I really didn’t expect you to say no. Everyone else is going along with it—can’t you just make an exception once?',
        allowFreeText: true,
        options: [
          ResponseOption(
            id: 'opt_broken_record',
            label: 'I understand it matters to you, and my answer is still no for today.',
            style: ResponseStyle.respectful,
            nextNodeId: 'end',
            strengthNote: 'Calmly repeats your boundary without arguing.',
          ),
          ResponseOption(
            id: 'opt_blunt',
            label: 'No. Please stop asking me about it.',
            style: ResponseStyle.blunt,
            nextNodeId: 'end',
            strengthNote: 'Firm and unambiguous.',
            gentleTip: 'Directness is valid when repeated pressure continues.',
          ),
        ],
      ),
      'end': const DialogueNode(
        id: 'end',
        speaker: 'BoundaryBuddy',
        promptText:
            'Repeated pressure can be tiring. You stood your ground respectfully—review your feedback or replay anytime.',
        isEnd: true,
      ),
    };

Map<String, DialogueNode> _defaultDialogue(Scenario scenario) => {
      'start': DialogueNode(
        id: 'start',
        speaker: 'Virtual partner',
        promptText: scenario.summary,
        allowFreeText: true,
        options: [
          ResponseOption(
            id: 'opt_respectful',
            label: scenario.samplePhrasing,
            style: ResponseStyle.respectful,
            nextNodeId: 'pushback',
            strengthNote: 'Clear and respectful.',
          ),
          const ResponseOption(
            id: 'opt_hesitant',
            label: 'Sorry, maybe I could try if no one else can...',
            style: ResponseStyle.hesitant,
            nextNodeId: 'pushback',
            strengthNote: 'Warm and considerate.',
            gentleTip: 'Try trimming extra apologies so your limit is clearer.',
          ),
        ],
      ),
      'pushback': const DialogueNode(
        id: 'pushback',
        speaker: 'Virtual partner',
        promptText: 'Are you sure? It would really help me out if you changed your mind.',
        allowFreeText: true,
        options: [
          ResponseOption(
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
        promptText:
            'Nice work finishing this practice round. Check your feedback below or replay to try a different reply.',
        isEnd: true,
      ),
    };
