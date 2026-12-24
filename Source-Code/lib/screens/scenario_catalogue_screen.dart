import 'package:flutter/material.dart';

import '../models/scenario.dart';
import '../models/scenario_category.dart';
import '../services/scenario_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/scenario_card.dart';

/// Searchable catalogue of BoundaryBuddy scenarios.
///
/// Users can filter by category, search by keyword, choose a scenario,
/// or skip scenarios freely without penalties.
class ScenarioCatalogueScreen extends StatefulWidget {
  const ScenarioCatalogueScreen({
    super.key,
    required this.onChooseScenario,
    this.initialCategory,
    this.repository = const ScenarioRepository(),
  });

  final ValueChanged<Scenario> onChooseScenario;
  final ScenarioCategory? initialCategory;
  final ScenarioRepository repository;

  @override
  State<ScenarioCatalogueScreen> createState() =>
      _ScenarioCatalogueScreenState();
}

class _ScenarioCatalogueScreenState extends State<ScenarioCatalogueScreen> {
  final TextEditingController _searchController = TextEditingController();
  late ScenarioCategory? _selectedCategory = widget.initialCategory;
  final Set<String> _skippedIds = {};
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _skipScenario(Scenario scenario) {
    setState(() => _skippedIds.add(scenario.id));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Skipped for now — no penalty at all.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) return;
              setState(() => _skippedIds.remove(scenario.id));
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scenarios = widget.repository.filter(
      query: _query,
      category: _selectedCategory,
      skippedIds: _skippedIds,
    );
    final invalidSkipped = widget.repository.invalidScenarioCount;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scenario catalogue',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Choose what feels helpful today, or skip any scenario with no penalty.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (invalidSkipped > 0) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Some unavailable scenario data was skipped so practice can keep running smoothly.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  textField: true,
                  label: 'Search practice scenarios',
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'Search scenarios, context, or goal...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Category filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: AppSpacing.sm),
                for (final category in ScenarioCategory.values) ...[
                  FilterChip(
                    label: Text(category.title),
                    selected: _selectedCategory == category,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),

          if (_skippedIds.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_skippedIds.length} skipped (no penalty)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _skippedIds.clear()),
                    child: const Text('Show skipped'),
                  ),
                ],
              ),
            ),

          const SizedBox(height: AppSpacing.sm),

          // Scenario list
          Expanded(
            child: scenarios.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        'No matching scenarios right now. Try clearing your search or showing skipped scenarios.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      AppSpacing.lg,
                    ),
                    itemCount: scenarios.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final scenario = scenarios[index];
                      return ScenarioCard(
                        scenario: scenario,
                        onChoose: () => widget.onChooseScenario(scenario),
                        onSkip: () => _skipScenario(scenario),
                      );
                    },
                  ),
          ),
        ],
      ),
      ),
    );
  }
}
