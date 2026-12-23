import 'package:flutter/material.dart';

import '../models/phrase_entry.dart';
import '../theme/app_theme.dart';

/// One reusable phrase with bookmark, edit, and delete actions.
class PhraseCard extends StatelessWidget {
  const PhraseCard({
    super.key,
    required this.entry,
    required this.onToggleBookmark,
    this.onEdit,
    this.onDelete,
  });

  final PhraseEntry entry;
  final VoidCallback onToggleBookmark;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.isPersonal
                        ? '${entry.category.title} · Your phrase'
                        : entry.category.title,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  selected: entry.isBookmarked,
                  label: entry.isBookmarked
                      ? 'Remove bookmark from phrase'
                      : 'Bookmark phrase',
                  child: IconButton(
                    onPressed: onToggleBookmark,
                    tooltip:
                        entry.isBookmarked ? 'Remove bookmark' : 'Bookmark phrase',
                    icon: Icon(
                      entry.isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              '"${entry.text}"',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              entry.note,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (entry.isPersonal) ...[
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onEdit != null)
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  if (onDelete != null)
                    TextButton.icon(
                      onPressed: onDelete,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: scheme.error,
                      ),
                      label: Text(
                        'Delete',
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
