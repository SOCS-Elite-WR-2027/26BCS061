import 'package:flutter/material.dart';

import '../models/user_preferences.dart';

/// Settings screen for theme, optional speech input, and gentle tips.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.preferences,
    required this.onChanged,
  });

  final UserPreferences preferences;
  final void Function(UserPreferences next) onChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              title: const Text('Dark theme'),
              subtitle: const Text('Use calm dark colours across the app.'),
              value: preferences.darkMode,
              onChanged: (value) =>
                  onChanged(preferences.copyWith(darkMode: value)),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: SwitchListTile(
              title: const Text('Show gentle tips'),
              subtitle:
                  const Text('Display optional ideas after each practice turn.'),
              value: preferences.showGentleTips,
              onChanged: (value) =>
                  onChanged(preferences.copyWith(showGentleTips: value)),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: SwitchListTile(
              title: const Text('Optional speech input'),
              subtitle: const Text(
                'Enable on-device voice replies when supported (uses mic permission).',
              ),
              value: preferences.useSpeechInput,
              onChanged: (value) =>
                  onChanged(preferences.copyWith(useSpeechInput: value)),
            ),
          ),
        ],
      ),
    );
  }
}
