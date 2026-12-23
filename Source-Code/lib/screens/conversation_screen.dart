import 'package:flutter/material.dart';

import '../models/dialogue_message.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogue_bubble.dart';
import '../widgets/feedback_panel.dart';
import '../widgets/session_controls_sheet.dart';

/// Virtual partner chat screen with readable bubbles, suggested response
/// choices, custom text input with keyboard submit, pause button, and a
/// separate non-judgmental feedback panel.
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
  });

  final String scenarioTitle;
  final String partnerName;
  final List<DialogueMessage> initialMessages;
  final List<ResponseChoice> choices;
  final VoidCallback onPause;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  late final List<DialogueMessage> _messages =
      List.of(widget.initialMessages);
  FeedbackItem? _activeFeedback;

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  Future<void> _openPauseControls() async {
    final action = await showSessionControlsSheet(
      context,
      scenarioTitle: widget.scenarioTitle,
    );
    if (!mounted || action == null) return;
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
  }

  void _sendCustomReply() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    setState(() {
      _messages.add(
        DialogueMessage(
          id: 'u_${_messages.length}',
          sender: DialogueSender.user,
          speakerName: 'You',
          text: text,
        ),
      );
      _activeFeedback = const FeedbackItem(
        toneSummary: 'Your own words',
        whatWorked:
            'Practising in your own voice makes boundaries feel more natural in real life.',
        alternativePhrase:
            'I hear that this matters to you, and I still cannot take it on tonight.',
      );
    });
    _inputFocusNode.requestFocus();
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
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Readable conversation transcript
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: _messages.length,
                itemBuilder: (context, index) =>
                    DialogueBubble(message: _messages[index]),
              ),
            ),

            // Separate supportive feedback panel
            if (_activeFeedback != null)
              FeedbackPanel(
                feedback: _activeFeedback!,
                onDismiss: () => setState(() => _activeFeedback = null),
              ),

            // Suggested response choices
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
                      'Try a response',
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

            // Custom text input with accessible keyboard controls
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
                  top: BorderSide(color: scheme.outline.withValues(alpha: 0.4)),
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
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    onPressed: _sendCustomReply,
                    tooltip: 'Send reply',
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
    );
  }
}
