import 'package:flutter/material.dart';

import '../models/personal_practice_session.dart';
import '../models/practice_builder_options.dart';
import '../models/practice_goal.dart';
import '../models/scenario.dart';
import '../state/practice_builder_state.dart';
import '../theme/app_theme.dart';
import '../widgets/safety_notice_card.dart';

/// Builds a personal practice session from approved local templates, with an
/// editable preview and fictional partner names by default.
class PracticeBuilderScreen extends StatefulWidget {
  const PracticeBuilderScreen({
    super.key,
    required this.state,
    required this.onStartSession,
  });

  final PracticeBuilderState state;
  final ValueChanged<PersonalPracticeSession> onStartSession;

  @override
  State<PracticeBuilderScreen> createState() => _PracticeBuilderScreenState();
}

class _PracticeBuilderScreenState extends State<PracticeBuilderScreen> {
  int _previewRevision = 0;

  void _update(PersonalPracticeSession updated) {
    widget.state.updatePreview(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Personal practice builder')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.state,
          builder: (context, _) {
            final state = widget.state;
            final preview = state.preview;

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const SafetyNoticeCard(),
                Text(
                  'Build your own scenario',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Choose a setting, goal, and difficulty. Sessions are generated from approved offline templates, with fictional names by default. You can preview and edit everything before starting.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Setting', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final setting in PracticeSetting.values)
                      ChoiceChip(
                        label: Text(setting.label),
                        selected: state.setting == setting,
                        onSelected: (_) => state.setSetting(setting),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  state.setting.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Communication goal', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final goal in PracticeGoal.values)
                      ChoiceChip(
                        label: Text(goal.label),
                        selected: state.goal == goal,
                        onSelected: (_) => state.setGoal(goal),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  state.goal.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Difficulty', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                SegmentedButton<ScenarioDifficulty>(
                  segments: const [
                    ButtonSegment(
                      value: ScenarioDifficulty.gentle,
                      label: Text('Gentle'),
                    ),
                    ButtonSegment(
                      value: ScenarioDifficulty.moderate,
                      label: Text('Moderate'),
                    ),
                    ButtonSegment(
                      value: ScenarioDifficulty.challenging,
                      label: Text('Challenging'),
                    ),
                  ],
                  selected: {state.difficulty},
                  onSelectionChanged: (selection) =>
                      state.setDifficulty(selection.first),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  onChanged: state.setPartnerName,
                  decoration: InputDecoration(
                    labelText: 'Partner name (optional)',
                    hintText: state.setting.defaultPartnerName,
                    helperText:
                        'A fictional name is used by default (${state.setting.defaultPartnerName}). '
                        'You can choose a different fictional name if you prefer.',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () {
                    state.generate();
                    setState(() => _previewRevision++);
                  },
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Text(
                    preview == null ? 'Generate preview' : 'Regenerate preview',
                  ),
                ),
                if (preview != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Preview and edit',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Change any wording below. Nothing is saved until you start.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  KeyedSubtree(
                    key: ValueKey<int>(_previewRevision),
                    child: _PreviewEditor(
                      session: preview,
                      onChanged: _update,
                      onStart: () => widget.onStartSession(preview),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PreviewEditor extends StatelessWidget {
  const _PreviewEditor({
    required this.session,
    required this.onChanged,
    required this.onStart,
  });

  final PersonalPracticeSession session;
  final ValueChanged<PersonalPracticeSession> onChanged;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              initialValue: session.title,
              decoration: const InputDecoration(labelText: 'Session title'),
              onChanged: (value) =>
                  onChanged(session.copyWith(title: value)),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              initialValue: session.partnerName,
              decoration: const InputDecoration(
                labelText: 'Fictional partner name',
              ),
              onChanged: (value) =>
                  onChanged(session.copyWith(partnerName: value)),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              initialValue: session.context,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Context'),
              onChanged: (value) =>
                  onChanged(session.copyWith(context: value)),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              initialValue: session.learningGoal,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Learning goal'),
              onChanged: (value) =>
                  onChanged(session.copyWith(learningGoal: value)),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              initialValue: session.openingPrompt,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Opening partner line',
              ),
              onChanged: (value) =>
                  onChanged(session.copyWith(openingPrompt: value)),
            ),
            if (session.followUpBeats.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                'Partner follow-ups (editable)',
                style: theme.textTheme.titleSmall,
              ),
              for (var i = 0; i < session.followUpBeats.length; i++) ...[
                const SizedBox(height: AppSpacing.xs),
                TextFormField(
                  initialValue: session.followUpBeats[i],
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Follow-up ${i + 1}',
                  ),
                  onChanged: (value) {
                    final beats = List<String>.of(session.followUpBeats);
                    beats[i] = value;
                    onChanged(session.copyWith(followUpBeats: beats));
                  },
                ),
              ],
            ],
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: session.title.trim().isEmpty ||
                      session.partnerName.trim().isEmpty
                  ? null
                  : onStart,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start this practice'),
            ),
          ],
        ),
      ),
    );
  }
}
