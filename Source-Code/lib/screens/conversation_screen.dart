import 'package:flutter/material.dart';

import '../models/dialogue_message.dart';
import '../services/conversation_draft_service.dart';
import '../services/free_text_analyzer.dart';
import '../services/speech_input_service.dart';
import '../services/tone_wording_evaluator.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogue_bubble.dart';
import '../widgets/feedback_panel.dart';
import '../widgets/session_controls_sheet.dart';
import '../widgets/spoken_practice_panel.dart';
import '../widgets/wording_feedback_card.dart';

/// Virtual partner chat screen with readable bubbles, suggested response
/// choices, custom text input, optional opt-in speech-to-text transcript,
/// pause button, and separate non-judgmental feedback panels.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.scenarioTitle,
    required this.partnerName,
    required this.initialMessages,
    required this.choices,
    required this.onPause,
    required this.onRestart,
    required this.onExit,
    this.enableSpokenPractice = false,
  });

  final String scenarioTitle;
  final String partnerName;
  final List<DialogueMessage> initialMessages;
  final List<ResponseChoice> choices;
  final VoidCallback onPause;
  final VoidCallback onRestart;
  final VoidCallback onExit;
  final bool enableSpokenPractice;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen>
    with WidgetsBindingObserver {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _transcriptController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final SpeechInputService _speech = SpeechInputService();
  final ConversationDraftService _drafts = ConversationDraftService();
  final ScrollController _messageScrollController = ScrollController();

  late final List<DialogueMessage> _messages = List.of(widget.initialMessages);
  FeedbackItem? _activeFeedback;
  ToneWordingFeedback? _wordingFeedback;
  bool _speechSupported = false;
  bool _isListening = false;
  String _speechStatus = 'Microphone off. You can type anytime.';
  String? _inlineNotice;
  bool _speechInitFailed = false;

  String get _draftKey => '${widget.scenarioTitle}::${widget.partnerName}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _transcriptController.addListener(() => setState(() {}));
    _restoreDraft();
    if (widget.enableSpokenPractice) {
      _initSpeech();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      // Release mic and preserve draft when the app is interrupted/backgrounded.
      _saveDraft();
      _releaseSpeech();
    }
  }

  Future<void> _restoreDraft() async {
    final draft = await _drafts.load();
    if (!mounted || draft == null) return;
    if (draft['key'] != _draftKey) return;
    final text = draft['text'] as String? ?? '';
    final transcript = draft['transcript'] as String? ?? '';
    if (text.isEmpty && transcript.isEmpty) return;
    setState(() {
      if (text.isNotEmpty) _inputController.text = text;
      if (transcript.isNotEmpty) _transcriptController.text = transcript;
      _inlineNotice =
          'Recovered an unfinished draft from an interrupted session. You can edit it, send it, or clear it.';
    });
  }

  Future<void> _saveDraft() async {
    final text = _inputController.text;
    final transcript = _transcriptController.text;
    if (text.trim().isEmpty && transcript.trim().isEmpty) {
      await _drafts.clear();
      return;
    }
    await _drafts.save({
      'key': _draftKey,
      'text': text,
      'transcript': transcript,
      'savedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (!mounted) return;
        setState(() {
          _isListening = _speech.isListening;
          _speechStatus = _statusLabel(status);
        });
      },
      onError: (error) {
        if (!mounted) return;
        final msg = error.toLowerCase();
        final denied = msg.contains('denied') || msg.contains('permission');
        setState(() {
          _isListening = false;
          _speechInitFailed = true;
          _speechStatus = denied
              ? 'Microphone permission was not granted. You can keep typing your reply instead.'
              : 'Speech-to-text is unavailable right now. Typing still works.';
        });
      },
    );
    if (!mounted) return;
    setState(() {
      _speechSupported = available;
      _speechStatus = available
          ? 'Microphone ready. Tap Start mic to dictate, then edit if needed.'
          : 'Speech-to-text is not supported on this device. You can keep typing your reply.';
    });
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'listening':
        return 'Listening... tap Stop when you are done.';
      case 'notListening':
        return 'Microphone off. You can edit the transcript or type below.';
      case 'done':
        return 'Transcript ready. Review/edit it, then use it or type your reply.';
      default:
        return 'Speech status: $status. Typing still works.';
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Fire-and-forget: persist latest draft and release microphone resources.
    _saveDraft();
    _speech.cancel();
    _inputController.dispose();
    _transcriptController.dispose();
    _inputFocusNode.dispose();
    _messageScrollController.dispose();
    super.dispose();
  }

  void _scrollToLatestMessage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_messageScrollController.hasClients) return;
      _messageScrollController.animateTo(
        _messageScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _releaseSpeech() async {
    if (_isListening) {
      await _speech.stopListening();
    } else {
      await _speech.cancel();
    }
    if (mounted) {
      setState(() => _isListening = false);
    }
  }

  Future<void> _openPauseControls() async {
    final action = await showSessionControlsSheet(
      context,
      scenarioTitle: widget.scenarioTitle,
    );
    if (!mounted || action == null) return;
    await _saveDraft();
    await _releaseSpeech();
    switch (action) {
      case SessionAction.pause:
        widget.onPause();
      case SessionAction.restart:
        widget.onRestart();
      case SessionAction.exit:
        widget.onExit();
    }
  }

  void _selectChoice(ResponseChoice choice) {
    setState(() {
      _messages.add(
        DialogueMessage(
          id: 'u_${_messages.length}',
          sender: DialogueSender.user,
          speakerName: 'You',
          text: choice.label,
        ),
      );
      _activeFeedback = choice.feedback;
      _wordingFeedback = null;
      _inlineNotice = null;
      if (choice.nextPartnerReply != null) {
        _messages.add(
          DialogueMessage(
            id: 'p_${_messages.length}',
            sender: DialogueSender.partner,
            speakerName: widget.partnerName,
            text: choice.nextPartnerReply!,
          ),
        );
      }
    });
    _drafts.clear();
    _scrollToLatestMessage();
  }

  void _sendText(String rawText, {required String sourceLabel}) {
    final text = rawText.trim();
    if (text.isEmpty) {
      setState(() {
        _inlineNotice = 'Nothing to send yet. You can type a reply, use a suggestion, or leave this conversation anytime.';
      });
      return;
    }

    final analysis = FreeTextAnalyzer.analyze(text);
    final wording = ToneWordingEvaluator.evaluate(text);

    setState(() {
      _messages.add(
        DialogueMessage(
          id: 'u_${_messages.length}',
          sender: DialogueSender.user,
          speakerName: 'You',
          text: text,
        ),
      );
      _activeFeedback = analysis.feedback;
      _wordingFeedback = wording;
      _speechStatus = sourceLabel;
      _inlineNotice = null;
    });
    _drafts.clear();
    _inputFocusNode.requestFocus();
    _scrollToLatestMessage();
  }

  void _sendCustomReply() {
    final text = _inputController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _inlineNotice = 'Reply is empty. You can type a few words, pick a suggested option, or stop whenever you want.';
      });
      return;
    }
    _inputController.clear();
    _sendText(text, sourceLabel: 'Typed reply sent. You can keep typing anytime.');
  }

  void _useTranscript() {
    final text = _transcriptController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _inlineNotice = 'Transcript is empty. You can dictate again or type your reply instead.';
      });
      return;
    }
    _sendText(
      text,
      sourceLabel:
          'Transcript used for wording feedback only. No vocal tone or emotion was inferred.',
    );
  }

  Future<void> _toggleListening() async {
    if (!_speechSupported) return;
    if (_isListening) {
      await _speech.stopListening();
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _speechStatus = 'Microphone off. Review/edit the transcript before sending.';
      });
      _saveDraft();
      return;
    }

    setState(() {
      _speechStatus = 'Listening... speak in your own words.';
      _isListening = true;
      _inlineNotice = null;
    });
    final started = await _speech.startListening(
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _transcriptController.value = TextEditingValue(
            text: result.recognizedWords,
            selection: TextSelection.collapsed(offset: result.recognizedWords.length),
          );
          if (result.finalResult) {
            _isListening = false;
            _speechStatus =
                'Transcript ready. Edit if needed, then tap "Use transcript".';
            _saveDraft();
          }
        });
      },
    );
    if (!started && mounted) {
      setState(() {
        _isListening = false;
        _speechStatus =
            'Could not start the microphone. You can keep typing your reply instead.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.scenarioTitle,
              style: theme.textTheme.titleMedium,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Practising with ${widget.partnerName}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openPauseControls,
            tooltip: 'Pause, restart, or exit conversation',
            icon: const Icon(Icons.pause_circle_outline_rounded),
          ),
          IconButton(
            onPressed: () async {
              await _saveDraft();
              await _releaseSpeech();
              widget.onExit();
            },
            tooltip: 'Leave conversation for now',
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              Expanded(
                child: _messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Text(
                            'This scenario could not be loaded fully. You can go back and choose another practice, or type a reply if you want to continue.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _messageScrollController,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) =>
                            DialogueBubble(message: _messages[index]),
                      ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.55,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_inlineNotice != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            0,
                            AppSpacing.md,
                            AppSpacing.sm,
                          ),
                          child: Card(
                            color: scheme.secondaryContainer
                                .withValues(alpha: 0.45),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              child: Text(
                                _inlineNotice!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (_activeFeedback != null)
                        FeedbackPanel(
                          feedback: _activeFeedback!,
                          onDismiss: () =>
                              setState(() => _activeFeedback = null),
                        ),
                      if (_wordingFeedback != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            0,
                            AppSpacing.md,
                            AppSpacing.sm,
                          ),
                          child: WordingFeedbackCard(
                            feedback: _wordingFeedback!,
                            onDisagree: () =>
                                setState(() => _wordingFeedback = null),
                            onSkip: () =>
                                setState(() => _wordingFeedback = null),
                          ),
                        ),
                      SpokenPracticePanel(
                        enabled: widget.enableSpokenPractice,
                        isListening: _isListening,
                        isSupported: _speechSupported && !_speechInitFailed,
                        statusMessage: _speechStatus,
                        transcriptController: _transcriptController,
                        onToggleListening: _toggleListening,
                        onTranscriptChanged: (_) {},
                        onUseTranscript: _useTranscript,
                      ),
                      if (widget.choices.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.xs,
                            AppSpacing.md,
                            AppSpacing.sm,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Try a response (optional)',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              for (final choice in widget.choices) ...[
                                OutlinedButton(
                                  onPressed: () => _selectChoice(choice),
                                  style: OutlinedButton.styleFrom(
                                    alignment: Alignment.centerLeft,
                                  ),
                                  child: Text(choice.label),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                              ],
                            ],
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          0,
                          AppSpacing.md,
                          AppSpacing.xs,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'You can stop or leave this conversation at any time.',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: scheme.outline.withValues(alpha: 0.4),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        textField: true,
                        label: 'Write your own response',
                        child: TextField(
                          controller: _inputController,
                          focusNode: _inputFocusNode,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendCustomReply(),
                          decoration: const InputDecoration(
                            hintText: 'Or type your own reply...',
                            helperText: 'Text input is always available.',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton.filled(
                      onPressed: _sendCustomReply,
                      tooltip: AppStrings.sendReplyLabel,
                      icon: const Icon(Icons.send_rounded),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(
                          AppSpacing.minTouchTarget,
                          AppSpacing.buttonHeight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
