/// Local, privacy-first user preferences stored on device.
class UserPreferences {
  const UserPreferences({
    this.darkMode = false,
    this.useSpeechInput = false,
    this.showGentleTips = true,
  });

  final bool darkMode;
  final bool useSpeechInput;
  final bool showGentleTips;

  UserPreferences copyWith({
    bool? darkMode,
    bool? useSpeechInput,
    bool? showGentleTips,
  }) =>
      UserPreferences(
        darkMode: darkMode ?? this.darkMode,
        useSpeechInput: useSpeechInput ?? this.useSpeechInput,
        showGentleTips: showGentleTips ?? this.showGentleTips,
      );

  Map<String, dynamic> toJson() => {
        'darkMode': darkMode,
        'useSpeechInput': useSpeechInput,
        'showGentleTips': showGentleTips,
      };

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      UserPreferences(
        darkMode: (json['darkMode'] as bool?) ?? false,
        useSpeechInput: (json['useSpeechInput'] as bool?) ?? false,
        showGentleTips: (json['showGentleTips'] as bool?) ?? true,
      );
}
