import 'package:flutter/material.dart';

import '../data/seed_dialogues.dart';
import '../models/feedback_report.dart';
import '../models/practice_session.dart';
import '../models/response_option.dart';
import '../models/scenario.dart';
import '../services/conversation_engine.dart';
import '../services/feedback_service.dart';
import '../services/reply_analyser.dart';

/// Chat-style conversation screen with clear dialogue bubbles, ready-made
/// reply choices, custom reply input (keyboard-accessible), a pause menu,
/// and a separate supportive feedback area.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.scenario,
    required this.onComplete,
    this.isReplay = false,
  });

  final Scenario scenario;
  final void Function(PracticeSession session) onComplete;
  final bool isReplay;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController _replyController = TextEditingController();
  final FeedbackService _feedbackService = const FeedbackService();
  final ReplyAnalyser _replyAnalyser = const ReplyAnalyser();
  late ConversationEngine _engine;
  final List<_ChatBubble> _messages = [];
  FeedbackReport? _feedback;
  bool _hideFeedback = false;
  bool _isPaused = false;
  int _confidence = 3;

  @override
  void initState() {
    super.initState();
    _initEngine();
  }

  void _initEngine() {
    _engine = ConversationEngine(
      scenario: widget.scenario,
      nodes: buildDialogueFor(widget.scenario),
    );
    _messages.clear();
    _feedback = null;
    final start = _engine.currentNode;
    if (start != null) {
      _messages.add(_ChatBubble(text: start.promptText, isUser: false));
    }
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _handleOption(ResponseOption option) {
    setState(() {
      _messages.add(_ChatBubble(text: option.label, isUser: true));
      final next = _engine.chooseOption(option);
      if (next != null) {
        _messages.add(_ChatBubble(text: next.promptText, isUser: false));
      }
      _feedback = _feedbackService.buildReport(
        scenario: widget.scenario,
        steps: _engine.steps,
      );
    });
  }

  void _handleFreeText() {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;

    final analysis = _replyAnalyser.analyse(text);
    if (!analysis.isClear) {
      setState(() {
        _feedback = FeedbackReport(
          headline: 'Reply needs a bit more clarity',
          strengthSummary: analysis.feedback,
          gentleSuggestion: 'You can edit your reply or tap a ready-made choice.',
          samplePhrasing: widget.scenario.samplePhrasing,
          encouragement: 'No rush — clear boundaries take practice.',
        );
      });
      return;
    }

    _replyController.clear();
    setState(() {
      _messages.add(_ChatBubble(text: text, isUser: true));
      final nextId = _engine.currentNode?.id == 'start' ? 'pushback' : 'end';
      final next = _engine.submitFreeText(
        text,
        style: analysis.style,
        nextNodeId: nextId,
      );
      if (next != null) {
        _messages.add(_ChatBubble(text: next.promptText, isUser: false));
      }
      _feedback = _feedbackService.buildReport(
        scenario: widget.scenario,
        steps: _engine.steps,
      );
    });
  }

  void _replay() {
    setState(() {
      _engine.replay();
      _isPaused = false;
      _initEngine();
    });
  }

  void _finishAndSave() {
    final session = PracticeSession(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      scenarioId: widget.scenario.id,
      category: widget.scenario.category,
      steps: _engine.steps,
      confidenceRating: _confidence,
      completedAt: DateTime.now(),
      isReplay: widget.isReplay,
    );
    widget.onComplete(session);
    Navigator.of(context).pop();
  }

  Future<void> _showPauseSheet() async {
    setState(() => _isPaused = true);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Session paused',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              const Text('Take a breath. You can resume, restart, or leave anytime.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Resume'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _replay();
                },
                child: const Text('Restart scenario'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('Leave'),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted) setState(() => _isPaused = false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final node = _engine.currentNode;
    final isComplete = _engine.isComplete;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.scenario.title),
        actions: [
          IconButton(
            tooltip: 'Show hint',
            icon: const Icon(Icons.lightbulb_outline_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Hint: ${widget.scenario.samplePhrasing}'),
                ),
              );
            },
          ),
          IconButton(
            tooltip: _isPaused ? 'Paused' : 'Pause session',
            icon: const Icon(Icons.pause_circle_outline_rounded),
            onPressed: _showPauseSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat dialogue area
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._messages.map((m) => _BubbleTile(bubble: m)),
                if (!isComplete && node != null && node.options.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Ready-made replies',
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...node.options.map(
                    (opt) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        onPressed: _isPaused ? null : () => _handleOption(opt),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(opt.label),
                        ),
                      ),
                    ),
                  ),
                ],
                if (isComplete) ...[
                  const SizedBox(height: 12),
                  Text(
                    'How confident did you feel? ($_confidence/5)',
                    style: textTheme.labelLarge,
                  ),
                  Slider(
                    value: _confidence.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: '$_confidence',
                    onChanged: (v) => setState(() => _confidence = v.round()),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _replay,
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Replay'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _finishAndSave,
                          child: const Text('Done'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Separate supportive feedback area
          if (_feedback != null && !_hideFeedback)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer.withOpacity(0.55),
                border: Border(
                  top: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _feedback!.isUncertain
                              ? '${_feedback!.headline} (Uncertain)'
                              : _feedback!.headline,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _hideFeedback = true),
                        child: const Text('Skip'),
                      ),
                    ],
                  ),
                  Text(
                    '${_feedback!.strengthSummary} ${_feedback!.gentleSuggestion}',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                  if (_feedback!.whySuggestion.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Why: ${_feedback!.whySuggestion}',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer.withOpacity(0.85),
                      ),
                    ),
                  ],
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        setState(() => _hideFeedback = true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Noted — feedback is only a suggestion, not a rule.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Disagree'),
                    ),
                  ),
                ],
              ),
            ),

          // Keyboard-accessible custom reply box + optional microphone button
          if (!isComplete)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Optional voice input (never judges emotion)',
                      icon: const Icon(Icons.mic_none_rounded),
                      onPressed: _isPaused
                          ? null
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Optional speech-to-text is ready when enabled on device. Text input is always available.',
                                  ),
                                ),
                              );
                            },
                    ),
                    Expanded(
                      child: TextField(
                        controller: _replyController,
                        enabled: !_isPaused,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _handleFreeText(),
                        decoration: InputDecoration(
                          hintText: 'Type your own reply...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Send reply',
                      icon: const Icon(Icons.send_rounded),
                      onPressed: _isPaused ? null : _handleFreeText,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChatBubble {
  const _ChatBubble({required this.text, required this.isUser});

  final String text;
  final bool isUser;
}

class _BubbleTile extends StatelessWidget {
  const _BubbleTile({required this.bubble});

  final _ChatBubble bubble;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final align = bubble.isUser ? Alignment.centerRight : Alignment.centerLeft;
    final bg = bubble.isUser
        ? scheme.primaryContainer
        : scheme.surfaceContainerHighest;
    final fg = bubble.isUser ? scheme.onPrimaryContainer : scheme.onSurface;

    return Align(
      alignment: align,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(bubble.text, style: TextStyle(color: fg)),
      ),
    );
  }
}
