import 'package:flutter/material.dart';

import '../models/phrase_entry.dart';
import '../models/scenario_category.dart';
import '../state/phrase_library_state.dart';
import '../theme/app_theme.dart';
import '../widgets/phrase_card.dart';
import '../widgets/safety_notice_card.dart';

/// Searchable library of example boundary statements, help requests, and calm
/// pressure responses, with bookmarks and editable personal phrases.
class PhraseLibraryScreen extends StatefulWidget {
  const PhraseLibraryScreen({super.key, required this.state});

  final PhraseLibraryState state;

  @override
  State<PhraseLibraryScreen> createState() => _PhraseLibraryScreenState();
}

class _PhraseLibraryScreenState extends State<PhraseLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  ScenarioCategory? _category;
  bool _bookmarkedOnly = false;
  bool _personalOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openPhraseEditor({PhraseEntry? existing}) async {
    final textController = TextEditingController(text: existing?.text ?? '');
    final noteController = TextEditingController(text: existing?.note ?? '');
    var category = existing?.category ?? ScenarioCategory.sayingNo;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(existing == null ? 'Add your own phrase' : 'Edit your phrase'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: textController,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Phrase',
                    hintText: 'Write words that sound like you...',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<ScenarioCategory>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final item in ScenarioCategory.values)
                      DropdownMenuItem(
                        value: item,
                        child: Text(item.title),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => category = value);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: noteController,
                  minLines: 1,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Personal note (optional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (textController.text.trim().isEmpty) return;
                if (existing == null) {
                  widget.state.addPersonalPhrase(
                    text: textController.text,
                    category: category,
                    note: noteController.text,
                  );
                } else {
                  widget.state.updatePersonalPhrase(
                    existing.id,
                    text: textController.text,
                    note: noteController.text,
                  );
                }
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    textController.dispose();
    noteController.dispose();
    if (saved == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Phrase library')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.state,
          builder: (context, _) {
            final results = widget.state.filter(
              query: _searchController.text,
              category: _category,
              bookmarkedOnly: _bookmarkedOnly,
              personalOnly: _personalOnly,
            );

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const SafetyNoticeCard(),
                Text(
                  'Words you can borrow',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Search or bookmark example statements, and add personal phrases in your own words.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  textField: true,
                  label: 'Search phrases',
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Search phrases or notes...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    FilterChip(
                      label: const Text('Bookmarked'),
                      selected: _bookmarkedOnly,
                      onSelected: (value) =>
                          setState(() => _bookmarkedOnly = value),
                    ),
                    FilterChip(
                      label: const Text('My phrases'),
                      selected: _personalOnly,
                      onSelected: (value) =>
                          setState(() => _personalOnly = value),
                    ),
                    for (final category in ScenarioCategory.values)
                      FilterChip(
                        label: Text(category.title),
                        selected: _category == category,
                        onSelected: (value) => setState(
                          () => _category = value ? category : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () => _openPhraseEditor(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add a personal phrase'),
                ),
                const SizedBox(height: AppSpacing.md),
                if (results.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        'No phrases match these filters. Try another search, or add your own phrase.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  for (final entry in results)
                    PhraseCard(
                      entry: entry,
                      onToggleBookmark: () =>
                          widget.state.toggleBookmark(entry.id),
                      onEdit: entry.isPersonal
                          ? () => _openPhraseEditor(existing: entry)
                          : null,
                      onDelete: entry.isPersonal
                          ? () => widget.state.deletePersonalPhrase(entry.id)
                          : null,
                    ),
                const SizedBox(height: AppSpacing.lg),
              ],
            );
          },
        ),
      ),
    );
  }
}
