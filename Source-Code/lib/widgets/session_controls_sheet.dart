import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Action chosen by the user for an active role-play conversation.
enum SessionAction {
  pause,
  restart,
  exit,
}

/// Shows a calm, clear bottom sheet with Pause, Restart, and Exit options
/// for any ongoing role-play conversation.
Future<SessionAction?> showSessionControlsSheet(
  BuildContext context, {
  required String scenarioTitle,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;

  return showModalBottomSheet<SessionAction>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Session options',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'You are practising "$scenarioTitle". Take a break or start fresh anytime.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, SessionAction.pause),
                icon: const Icon(Icons.pause_circle_outline_rounded),
                label: const Text('Pause and save place'),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, SessionAction.restart),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Restart conversation'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton.icon(
                onPressed: () => Navigator.pop(context, SessionAction.exit),
                icon: Icon(
                  Icons.exit_to_app_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                label: Text(
                  'Exit to Home',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
