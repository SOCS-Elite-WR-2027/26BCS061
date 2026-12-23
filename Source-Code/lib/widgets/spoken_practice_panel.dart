import 'package:flutter/material.dart';

import '../theme/app_strings.dart';
import '../theme/app_theme.dart';

/// Visible microphone controls and editable transcript for optional spoken
/// practice. Text fallback remains available at all times.
class SpokenPracticePanel extends StatelessWidget {
  const SpokenPracticePanel({
    super.key,
    required this.enabled,
    required this.isListening,
    required this.isSupported,
    required this.statusMessage,
    required this.transcriptController,
    required this.onToggleListening,
    required this.onTranscriptChanged,
    required this.onUseTranscript,
  });

  final bool enabled;
  final bool isListening;
  final bool isSupported;
  final String statusMessage;
  final TextEditingController transcriptController;
  final VoidCallback onToggleListening;
  final ValueChanged<String> onTranscriptChanged;
  final VoidCallback onUseTranscript;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.mic_none_rounded, color: scheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Optional spoken practice',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Semantics(
                  button: true,
                  label: isListening
                      ? AppStrings.semanticMicStop
                      : AppStrings.semanticMicStart,
                  child: FilledButton.tonalIcon(
                    onPressed: isSupported ? onToggleListening : null,
                    icon: Icon(
                      isListening ? Icons.stop_circle_outlined : Icons.mic_rounded,
                    ),
                    label: Text(isListening ? 'Stop' : 'Start mic'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Opt-in only. The microphone transcribes words to text while you press Start/Stop (no background recording). '
              'Transcripts stay on screen for you to edit or send and are not saved as audio or a separate recording. '
              'Wording feedback uses transcript text only (no vocal tone or emotion inference).',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              textField: true,
              label: AppStrings.semanticTranscriptField,
              child: TextField(
                controller: transcriptController,
                minLines: 2,
                maxLines: 4,
                onChanged: onTranscriptChanged,
                decoration: const InputDecoration(
                  labelText: 'Editable transcript',
                  hintText: 'Spoken words appear here. You can edit before sending.',
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    statusMessage,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  onPressed:
                      transcriptController.text.trim().isEmpty ? null : onUseTranscript,
                  child: const Text('Use transcript'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
