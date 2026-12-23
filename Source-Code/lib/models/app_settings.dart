/// User-adjustable preferences stored locally.
class AppSettings {
  const AppSettings({
    this.textScale = 1.0,
    this.themeModeName = 'system',
    this.spokenPracticeEnabled = false,
    this.remindersEnabled = false,
    this.reminderHour = 18,
    this.reminderMinute = 0,
  });

  /// Multiplier applied to system text size (0.9 - 1.4).
  final double textScale;
  final String themeModeName; // system | light | dark
  final bool spokenPracticeEnabled;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;

  static const AppSettings defaults = AppSettings();

  AppSettings copyWith({
    double? textScale,
    String? themeModeName,
    bool? spokenPracticeEnabled,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return AppSettings(
      textScale: textScale ?? this.textScale,
      themeModeName: themeModeName ?? this.themeModeName,
      spokenPracticeEnabled: spokenPracticeEnabled ?? this.spokenPracticeEnabled,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  Map<String, dynamic> toJson() => {
        'textScale': textScale,
        'themeModeName': themeModeName,
        'spokenPracticeEnabled': spokenPracticeEnabled,
        'remindersEnabled': remindersEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
      };

  static AppSettings fromJson(Map<String, dynamic> json) {
    final scale = (json['textScale'] as num?)?.toDouble() ?? 1.0;
    final hour = (json['reminderHour'] as num?)?.toInt() ?? 18;
    final minute = (json['reminderMinute'] as num?)?.toInt() ?? 0;
    final mode = json['themeModeName'] as String? ?? 'system';
    const allowedModes = {'system', 'light', 'dark'};
    return AppSettings(
      textScale: scale.clamp(0.9, 1.4),
      themeModeName: allowedModes.contains(mode) ? mode : 'system',
      spokenPracticeEnabled: json['spokenPracticeEnabled'] as bool? ?? false,
      remindersEnabled: json['remindersEnabled'] as bool? ?? false,
      reminderHour: hour.clamp(0, 23),
      reminderMinute: minute.clamp(0, 59),
    );
  }
}
