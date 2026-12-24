import 'package:flutter/material.dart';

import '../data/seed_scenarios.dart';
import '../models/scenario.dart';
import '../widgets/scenario_tile.dart';

/// Searchable scenario list with category filters and zero-penalty skipping.
class PracticeHubScreen extends StatefulWidget {
  const PracticeHubScreen({
    super.key,
    required this.onSelectScenario,
    this.initialCategory,
  });

  final void Function(Scenario scenario) onSelectScenario;
  final ScenarioCategory? initialCategory;

  @override
  State<PracticeHubScreen> createState() => _PracticeHubScreenState();
}

class _PracticeHubScreenState extends State<PracticeHubScreen> {
  final TextEditingController _searchController = TextEditingController();
  late ScenarioCategory? _selectedCategory = widget.initialCategory;
  final Set<String> _skippedIds = {};
  String _query = '';

  @override
  void didUpdateWidget(covariant PracticeHubScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != oldWidget.initialCategory) {
      _selectedCategory = widget.initialCategory;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Scenario> get _filteredScenarios {
    final q = _query.trim().toLowerCase();
    return seedScenarios.where((s) {
      if (_skippedIds.contains(s.id)) return false;
      if (_selectedCategory != null && s.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return s.title.toLowerCase().contains(q) ||
          s.summary.toLowerCase().contains(q) ||
          s.learningGoal.toLowerCase().contains(q);
    }).toList();
  }

  void _skipScenario(Scenario scenario) {
    setState(() => _skippedIds.add(scenario.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Skipped for now — no penalty.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(() => _skippedIds.remove(scenario.id)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scenarios = _filteredScenarios;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice'),
        actions: [
          if (_skippedIds.isNotEmpty)
            TextButton(
              onPressed: () => setState(_skippedIds.clear),
              child: const Text('Show skipped'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search scenarios...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                ...ScenarioCategory.values.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat.label),
                      selected: _selectedCategory == cat,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (scenarios.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No matching scenarios right now. Try clearing your search or showing skipped scenarios.',
                ),
              ),
            )
          else
            ...scenarios.map(
              (scenario) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ScenarioTile(
                  scenario: scenario,
                  onChoose: () => widget.onSelectScenario(scenario),
                  onSkip: () => _skipScenario(scenario),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
