import 'package:flutter/material.dart';

import '../models/session_reflection.dart';
import '../services/reflection_progress_service.dart';
import '../theme/app_theme.dart';

/// Optional end-of-session check-in: self-rated confidence, short reflection,
/// and one practical takeaway. Everything can be skipped.
Future<SessionReflection?> showSessionReflectionSheet(
  BuildContext context, {
  required String scenarioTitle,
}) {
  return showModalBottomSheet<SessionReflection>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _ReflectionSheet(scenarioTitle: scenarioTitle),
  );
}

class _ReflectionSheet extends StatefulWidget {
  const _ReflectionSheet({required this.scenarioTitle});

  final String scenarioTitle;

  @override
  State<_ReflectionSheet> createState() => _ReflectionSheetState();
}

class _ReflectionSheetState extends State<_ReflectionSheet> {
  final _reflectionController = TextEditingController();
  final _takeawayController = TextEditingController();
  int? _selectedRating;

  @override
  void dispose() {
    _reflectionController.dispose();
    _takeawayController.dispose();
    super.dispose();
  }

  void _finish({required bool save}) {
    Navigator.pop(
      context,
      save
          ? SessionReflection(
              scenarioId: widget.scenarioTitle,
              createdAt: DateTime.now(),
              confidenceRating: _selectedRating,
              reflectionNote: _reflectionController.text.trim(),
              takeaway: _takeawayController.text.trim(),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Reflect on this session',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'For "${widget.scenarioTitle}", all of this is optional. '
              'Keep only what feels useful, or skip entirely. Notes stay private on this device and you can delete them later in Settings.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'How confident do you feel right now? (Optional self-check)',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (var rating = 1; rating <= 5; rating++)
                  ChoiceChip(
                    label: Text('$rating'),
                    tooltip: confidenceRatingLabel(rating),
                    selected: _selectedRating == rating,
                    onSelected: (chosen) => setState(
                      () => _selectedRating = chosen ? rating : null,
                    ),
                  ),
                TextButton(
                  onPressed: () => setState(() => _selectedRating = null),
                  child: const Text('Skip rating'),
                ),
              ],
            ),
            if (_selectedRating != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                confidenceRatingLabel(_selectedRating!),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _reflectionController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Short reflection (optional)',
                hintText:
                    'What felt natural, or what would you like to try next?',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _takeawayController,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'One practical takeaway (optional)',
                hintText: 'A phrase or reminder you could use in real life.',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              ReflectionProgressSummary.disclaimer,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _finish(save: false),
                  child: const Text('Skip'),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(
                  onPressed: () => _finish(save: true),
                  child: const Text('Save reflection'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
