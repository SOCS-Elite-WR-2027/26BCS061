import '../models/dialogue_message.dart';
import '../models/dialogue_node.dart';

/// Original, stereotype-free branching role-play scripts for BoundaryBuddy.
///
/// Covers:
/// 1. Declining a request (`no_extra_shift`)
/// 2. Asking a teacher for help (`help_deadline`)
/// 3. Responding to repeated pressure (`pressure_repeat`)
abstract final class ScriptedScenarios {
  static const Map<String, Map<String, DialogueNode>> byScenarioId = {
    'no_extra_shift': _extraShiftNodes,
    'help_deadline': _deadlineHelpNodes,
    'pressure_repeat': _repeatedPressureNodes,
  };

  // ---------------------------------------------------------------------------
  // 1. Declining a request — teammate asking for last-minute shift cover
  // ---------------------------------------------------------------------------
  static const Map<String, DialogueNode> _extraShiftNodes = {
    'shift_start': DialogueNode(
      id: 'shift_start',
      speakerName: 'Sam (Teammate)',
      prompt:
          'Hey, I know it is your day off, but something came up. Could you cover my evening shift tonight?',
      options: [
        DialogueOption(
          id: 'shift_clear_no',
          label:
              'I am sorry things got hectic, Sam. I cannot cover tonight, but I hope you find someone.',
          toneTag: 'Clear & warm',
          nextNodeId: 'shift_accept',
          feedback: FeedbackItem(
            toneSummary: 'Clear and considerate',
            whatWorked:
                'You acknowledged their situation without inventing an excuse or leaving false hope.',
            alternativePhrase:
                'I cannot take the shift tonight, Sam. Hope it works out.',
          ),
        ),
        DialogueOption(
          id: 'shift_soft_no',
          label:
              'I was really hoping to rest tonight, so I probably shouldn’t take it on.',
          toneTag: 'Gentle but tentative',
          nextNodeId: 'shift_follow_up',
          feedback: FeedbackItem(
            toneSummary: 'Kind, slightly open-ended',
            whatWorked:
                'You named your need to rest honestly.',
            alternativePhrase:
                'I am keeping tonight as my rest day, so I am going to say no.',
          ),
        ),
        DialogueOption(
          id: 'shift_trade',
          label:
              'I cannot do tonight, though I could swap next Tuesday afternoon if that helps.',
          toneTag: 'Boundary + alternative',
          nextNodeId: 'shift_accept_alt',
          feedback: FeedbackItem(
            toneSummary: 'Collaborative boundary',
            whatWorked:
                'You protected tonight while offering an option that actually works for you.',
            alternativePhrase:
                'Tonight does not work for me, but I can check my schedule for next week.',
          ),
        ),
      ],
    ),
    'shift_follow_up': DialogueNode(
      id: 'shift_follow_up',
      speakerName: 'Sam (Teammate)',
      prompt:
          'Oh, I understand. It is just really short notice — are you sure you could not do just the first two hours?',
      options: [
        DialogueOption(
          id: 'shift_hold_firm',
          label:
              'I appreciate you checking, but I am going to stick with no for tonight.',
          toneTag: 'Steady boundary',
          nextNodeId: 'shift_accept',
          feedback: FeedbackItem(
            toneSummary: 'Calm and consistent',
            whatWorked:
                'You kept your answer simple and kind when asked a second time.',
            alternativePhrase:
                'I am not available for any part of tonight’s shift, Sam.',
          ),
        ),
        DialogueOption(
          id: 'shift_direct_end',
          label:
              'I cannot come in tonight at all. Have you tried checking the team board?',
          toneTag: 'Direct & helpful',
          nextNodeId: 'shift_accept_alt',
          feedback: FeedbackItem(
            toneSummary: 'Clear with a practical redirect',
            whatWorked:
                'You restated your limit clearly and pointed them to another resource.',
            alternativePhrase:
                'I need to pass tonight. Posting in the group chat might get a faster reply.',
          ),
        ),
      ],
    ),
    'shift_accept': DialogueNode(
      id: 'shift_accept',
      speakerName: 'Sam (Teammate)',
      prompt:
          'Okay, thanks for letting me know quickly. I will message the rest of the team. Enjoy your evening!',
      isTerminal: true,
      closingNote:
          'You declined a last-minute request clearly and respectfully without over-explaining.',
    ),
    'shift_accept_alt': DialogueNode(
      id: 'shift_accept_alt',
      speakerName: 'Sam (Teammate)',
      prompt:
          'That is fair, thanks for being upfront. I will check other options and follow up if we need to swap later.',
      isTerminal: true,
      closingNote:
          'You kept your boundary intact while staying supportive and cooperative.',
    ),
  };

  // ---------------------------------------------------------------------------
  // 2. Asking a teacher for help — requesting a short deadline extension
  // ---------------------------------------------------------------------------
  static const Map<String, DialogueNode> _deadlineHelpNodes = {
    'deadline_start': DialogueNode(
      id: 'deadline_start',
      speakerName: 'Prof. Rivera (Teacher)',
      prompt:
          'Hi! Do you have a quick question about the assignment due tomorrow?',
      options: [
        DialogueOption(
          id: 'help_direct_plan',
          label:
              'I have finished the outline, but I am stuck on the analysis section. Could I have two extra days to submit it properly?',
          toneTag: 'Prepared & direct',
          nextNodeId: 'deadline_support',
          feedback: FeedbackItem(
            toneSummary: 'Clear and proactive',
            whatWorked:
                'You shared your progress, named the obstacle, and made a specific request.',
            alternativePhrase:
                'I am making steady progress and would appreciate a 48-hour extension to finish well.',
          ),
        ),
        DialogueOption(
          id: 'help_clarify_first',
          label:
              'I am finding part of the rubric confusing. Could we spend five minutes walking through what you expect?',
          toneTag: 'Curious & open',
          nextNodeId: 'deadline_clarify',
          feedback: FeedbackItem(
            toneSummary: 'Constructive help-seeking',
            whatWorked:
                'Asking to clarify expectations early shows care for your work.',
            alternativePhrase:
                'Could you help me check whether my approach matches the rubric?',
          ),
        ),
      ],
    ),
    'deadline_clarify': DialogueNode(
      id: 'deadline_clarify',
      speakerName: 'Prof. Rivera (Teacher)',
      prompt:
          'Of course. The key is connecting one clear example to the main idea. Does that help make tomorrow manageable?',
      options: [
        DialogueOption(
          id: 'help_ask_extension',
          label:
              'That makes much more sense, thank you. Would it be possible to turn it in on Friday instead so I can revise carefully?',
          toneTag: 'Clear follow-up',
          nextNodeId: 'deadline_support',
          feedback: FeedbackItem(
            toneSummary: 'Respectful and specific',
            whatWorked:
                'You thanked them and still asked for the extra time you needed.',
            alternativePhrase:
                'Thank you — could I submit on Friday afternoon so it reflects this feedback?',
          ),
        ),
        DialogueOption(
          id: 'help_feel_ready',
          label:
              'Yes, that clears it up. I will focus on one strong example and submit tomorrow.',
          toneTag: 'Confident close',
          nextNodeId: 'deadline_done',
          feedback: FeedbackItem(
            toneSummary: 'Grounded and clear',
            whatWorked:
                'You got the guidance you needed and chose a realistic next step.',
            alternativePhrase:
                'Great, I feel ready to finish this by tomorrow. Thanks for your time.',
          ),
        ),
      ],
    ),
    'deadline_support': DialogueNode(
      id: 'deadline_support',
      speakerName: 'Prof. Rivera (Teacher)',
      prompt:
          'Thanks for asking before the deadline. Friday at 5 PM works — just drop me a quick email to confirm.',
      isTerminal: true,
      closingNote:
          'Asking clearly and early gave both of you a practical plan.',
    ),
    'deadline_done': DialogueNode(
      id: 'deadline_done',
      speakerName: 'Prof. Rivera (Teacher)',
      prompt:
          'Glad that helped! Feel free to reach out if anything else comes up.',
      isTerminal: true,
      closingNote:
          'You asked for clarification directly without hesitating or apologising unnecessarily.',
    ),
  };

  // ---------------------------------------------------------------------------
  // 3. Responding to repeated pressure — colleague pushing again to stay late
  // ---------------------------------------------------------------------------
  static const Map<String, DialogueNode> _repeatedPressureNodes = {
    'repeat_start': DialogueNode(
      id: 'repeat_start',
      speakerName: 'Jordan (Colleague)',
      prompt:
          'I know you said you were heading out at five, but everyone else is staying an extra hour to tidy up the deck. You can stay too, right?',
      options: [
        DialogueOption(
          id: 'repeat_broken_record',
          label:
              'I am still heading out at five today, Jordan. I can help review it first thing tomorrow.',
          toneTag: 'Calm & firm',
          nextNodeId: 'repeat_push_two',
          feedback: FeedbackItem(
            toneSummary: 'Steady broken-record approach',
            whatWorked:
                'You repeated your boundary calmly without getting defensive.',
            alternativePhrase:
                'I am leaving at five as planned and will pick it up tomorrow morning.',
          ),
        ),
        DialogueOption(
          id: 'repeat_acknowledge',
          label:
              'It sounds like the team wants to wrap this up quickly. I am not able to stay late tonight, though.',
          toneTag: 'Empathetic boundary',
          nextNodeId: 'repeat_push_two',
          feedback: FeedbackItem(
            toneSummary: 'Respectful and grounded',
            whatWorked:
                'You showed understanding without giving up your own schedule.',
            alternativePhrase:
                'I hear why you want it done tonight, and I still need to leave at five.',
          ),
        ),
      ],
    ),
    'repeat_push_two': DialogueNode(
      id: 'repeat_push_two',
      speakerName: 'Jordan (Colleague)',
      prompt:
          'Come on, it is just one hour. It would really save me some stress.',
      options: [
        DialogueOption(
          id: 'repeat_calm_final',
          label:
              'I understand it feels stressful, Jordan, and I still cannot stay tonight. Let us check in at 9 AM.',
          toneTag: 'Firm & respectful',
          nextNodeId: 'repeat_end',
          feedback: FeedbackItem(
            toneSummary: 'Resilient and calm',
            whatWorked:
                'You held your boundary through a second round of pressure without matching the urgency.',
            alternativePhrase:
                'I know it is a busy evening. My answer is still no for tonight.',
          ),
        ),
        DialogueOption(
          id: 'repeat_short_close',
          label:
              'I am going to stick with leaving at five. Hope the rest of the evening goes smoothly.',
          toneTag: 'Brief & composed',
          nextNodeId: 'repeat_end',
          feedback: FeedbackItem(
            toneSummary: 'Short and clear',
            whatWorked:
                'Brief, polite repetition prevents getting pulled into a debate.',
            alternativePhrase:
                'I cannot stay tonight, so I will head out at five. See you tomorrow.',
          ),
        ),
      ],
    ),
    'repeat_end': DialogueNode(
      id: 'repeat_end',
      speakerName: 'Jordan (Colleague)',
      prompt:
          'Alright, fair enough. I will see you tomorrow morning and we can go over the final slides then.',
      isTerminal: true,
      closingNote:
          'Holding steady calmly often de-escalates repeated pressure.',
    ),
  };
}
