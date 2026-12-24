import '../models/response_option.dart';

/// Result of analysing a user's custom typed reply with transparent rules.
class ReplyAnalysis {
  const ReplyAnalysis({
    required this.isClear,
    required this.style,
    required this.feedback,
  });

  final bool isClear;
  final ResponseStyle style;
  final String feedback;
}

/// Rule-based offline analyser for custom user replies.
/// Never pretends to understand vague or blank input.
class ReplyAnalyser {
  const ReplyAnalyser();

  static final List<String> _clearBoundaryWords = [
    'can’t',
    "can't",
    'cannot',
    'unable',
    'not able',
    'no thanks',
    'no thank you',
    'need time',
    'check my schedule',
    'could you help',
    'could you clarify',
    'spare five minutes',
    'my answer is still no',
  ];

  static final List<String> _hesitantWords = [
    'sorry',
    'maybe',
    'i guess',
    'if no one else',
    'probably',
    'might be able',
  ];

  static final List<String> _bluntWords = [
    'no.',
    'stop asking',
    'leave me alone',
    'shut up',
    'forget it',
  ];

  ReplyAnalysis analyse(String rawText) {
    final text = rawText.trim().toLowerCase();
    if (text.length < 4 || !RegExp(r'[a-zA-Z]').hasMatch(text)) {
      return const ReplyAnalysis(
        isClear: false,
        style: ResponseStyle.hesitant,
        feedback:
            'I’m not sure what you meant yet. Try writing a short sentence saying what you can or can’t do.',
      );
    }

    if (_bluntWords.any(text.contains)) {
      return const ReplyAnalysis(
        isClear: true,
        style: ResponseStyle.blunt,
        feedback:
            'That is very direct. If you want a calmer tone, try adding one brief reason or acknowledgement.',
      );
    }

    if (_clearBoundaryWords.any(text.contains)) {
      return const ReplyAnalysis(
        isClear: true,
        style: ResponseStyle.respectful,
        feedback:
            'Clear and respectful wording! You stated your boundary or request directly.',
      );
    }

    if (_hesitantWords.any(text.contains)) {
      return const ReplyAnalysis(
        isClear: true,
        style: ResponseStyle.hesitant,
        feedback:
            'Polite and thoughtful. Trimming words like “maybe” or extra “sorry” can make your limit clearer.',
      );
    }

    return const ReplyAnalysis(
      isClear: false,
      style: ResponseStyle.hesitant,
      feedback:
          'I couldn’t clearly read your boundary from that reply. Try phrases like “I can’t today” or “Could you help me with…?”.',
    );
  }
}
