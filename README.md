# BoundaryBuddy

BoundaryBuddy is an offline-first Flutter role-play trainer for practising respectful boundaries: saying no, asking for help, and responding to repeated pressure. It is a supportive, educational practice tool — **not therapy, diagnosis, medical advice, or emergency support**. No clinical effectiveness or real-world communication improvement is claimed.

## Current build status

A release APK was **not produced** in this environment. Running `flutter build apk --release` in `Source-Code/` failed with `flutter : The term 'flutter' is not recognized as the name of a cmdlet, function, script file, or operable program` (`CommandNotFoundException`, exit code 1). No placeholder or substitute `apk/BoundaryBuddy.apk` was created.

## Setup

Requirements: Flutter SDK with Dart `>=3.3.0 <4.0.0`, and the Android SDK for APK builds.

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```

Release APK (in a Flutter-enabled environment):

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\BoundaryBuddy.apk
```

Install with `adb install -r apk\BoundaryBuddy.apk` when a device is connected. Release builds use the Flutter debug signing config until a production keystore is configured.

**Platform project files:** `Source-Code/android/` and `Source-Code/ios/` are not present in this checkout, and `Source-Code/pubspec.lock` is not committed. Before an Android build, generate platform files inside `Source-Code/` with `flutter create --platforms=android .`, then configure `speech_to_text` and microphone permissions (`RECORD_AUDIO` on Android; `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription` on iOS) if spoken practice is enabled. Do not commit `android/local.properties`.

## Features and scenario coverage

- Four-tab navigation (Home, Scenarios, Phrases, Settings), pause/restart/exit session controls, calm Material 3 light/dark themes, adjustable text scale (0.9–1.4x), and accessibility labels on key controls.
- **Catalogue (`Source-Code/lib/services/scenario_repository.dart`):** 9 original, stereotype-free, offline scenarios across 3 categories — Saying No (3), Asking for Help (3), Handling Pushy People (3) — at gentle, moderate, and challenging difficulty; searchable with a pressure-free "skip" option and defensive validation that ignores invalid entries.
- **Scripted dialogue graphs (`Source-Code/lib/data/scripted_scenarios.dart`, `Source-Code/lib/engine/dialogue_engine.dart`):** 3 complete branching scenarios with alternative endings and safety handling — `no_extra_shift` (declining a last-minute shift), `help_deadline` (asking for a deadline extension), and `pressure_repeat` (holding firm under repeated pressure).
- **Wiring limitation:** `ScenarioCatalogueScreen` is not yet referenced from the app's navigation flow. The UI currently launches a hardcoded "Saying No - Warm-up" demo conversation and personal-practice-builder sessions; the 3 scripted graphs are covered by unit tests but are not reachable from the UI yet.
- Practice tools: phrase library (searchable boundary/help/calm-response phrases, bookmarks, editable personal phrases, safety notice), personal practice builder (approved local templates, preview/edit before start, fictional names by default), pressure-free adaptive suggestions (easier/harder/repeat/hints/new scenario), optional session reflection (1–5 self-rating, short note, one takeaway), and local progress summaries (weekly participation, commonly practised skills, user's own ratings over time).

## Feedback rules

- **Free text (`Source-Code/lib/services/free_text_analyzer.dart`):** transparent offline keyword/regex rules detect clear refusal, apology wording, help requests, sharp wording, and alternative offers. Empty or unrecognised replies receive an explicit ambiguous fallback ("I could not read the exact tone here") rather than a guessed judgement. No AI, hidden scoring, or pass/fail grade.
- **Assertiveness rubric (`Source-Code/lib/services/assertiveness_rubric.dart`):** 4 explainable criteria (clear request, direct boundary, respectful language, unnecessary escalation) and 5 recognised styles (firm under pressure, warm & direct, concise & direct, clear help-seeking, open/exploratory). Concise refusals without apologies are explicitly valid; feedback is separated from the conversation.
- **Observable wording feedback (`Source-Code/lib/services/tone_wording_evaluator.dart`):** reports only observable text features (word count, direct refusal word, softening qualifiers, repeated apologies, uppercase words, multiple exclamation marks), marks uncertainty, offers optional suggestions plus Disagree/Skip, and never infers emotions, intent, vocal tone, or personality.
- **Optional spoken practice (`Source-Code/lib/services/speech_input_service.dart`, `Source-Code/lib/widgets/spoken_practice_panel.dart`):** opt-in, visible Start/Stop mic control, editable on-screen transcript, wording feedback from transcript text only, and a permanent text fallback. Microphone resources are released on pause, exit, dispose, and app backgrounding; there is no continuous or background listening.
- **Progress messaging:** participation summaries and optional self-ratings only; no streak penalties, guilt-based reminders, or claims of measuring real-world ability or mental health.

## Privacy behaviour

- Offline-only: no sign-in, no cloud sync, and no HTTP/network/analytics code found in `Source-Code/lib`.
- Local `shared_preferences` keys: `boundary_buddy_settings_v1` (theme, text scale, speech toggle, gentle in-app reminder preference), `boundary_buddy_progress_v1` (completed records), and `boundary_buddy_conversation_draft_v1` (single current draft for interrupted-session recovery).
- Progress records contain scenario id/title/category/date, optional 1–5 self-rating, `reflectionNote`, and `takeaway`. Reflection text is therefore persisted on-device alongside progress, and is deletable.
- Speech transcripts stay on screen to edit/send; they are not saved as audio or a separate transcript recording. Phrase-library bookmarks and personal phrases are in-memory only.
- Settings offer "Reset progress" and "Delete all local data" (clears progress, in-memory reflections, settings to defaults, and the conversation draft). Reminders are an in-app preference only — no OS notification scheduling or new permissions.
- Only platform-default storage protection applies (no app-level encryption at rest). If a situation feels unsafe or threatening, the app advises leaving, stopping the conversation, and contacting a trusted person or local support service.

## Actual test and verification results

All commands below were attempted in `Source-Code/` unless noted.

| Check | Actual result |
| --- | --- |
| `flutter analyze` | **Failed to execute** — `flutter` not in PATH (`CommandNotFoundException`, exit code 1). No static-analysis result. |
| `flutter test` | **Failed to execute** — same error. 9 test files (4 unit, 5 widget) under `Source-Code/test/` were added but **not executed**. |
| `flutter build apk --release` | **Failed to execute** — same error. No `apk/BoundaryBuddy.apk` produced. |
| `adb devices` | **Failed to execute** — `adb` not in PATH. |
| Physical Android device testing | **Not executed** — no device/ADB/Flutter. Branching, free-text feedback, speech permissions, replay, progress persistence, and offline operation were not verified on a device. |
| Platform permission manifests | **Not auditable** — no `android/app/src/main/AndroidManifest.xml` or iOS plist files in checkout. |
| Dependency licences | **Unverified** — no `pubspec.lock`; `flutter pub get` unavailable. Declared direct dependencies: `speech_to_text: ^7.0.0`, `shared_preferences: ^2.3.0`; dev: `flutter_lints: ^4.0.0`. |

Test files added (unexecuted): `test/unit/{assertiveness_rubric,dialogue_engine,free_text_analyzer,progress_storage}_test.dart` and `test/widget/{conversation_screen,home_replay,scenario_catalogue_invalid_data,scenario_catalogue,settings_deletion}_test.dart`.

## Known limitations

1. Flutter/Dart and ADB are unavailable in this environment, so build, analyzer, test, and device verification remain outstanding; run `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk --release` in a Flutter-enabled environment.
2. Android/iOS platform projects and microphone/speech permission declarations are missing from this checkout; actual STT support, permission-denial UX, locale quality, and background interruption need on-device testing.
3. The scenario catalogue and the 3 scripted `DialogueEngine` graphs are not wired into the practice UI yet.
4. Rule-based feedback can misclassify nuanced, sarcastic, or multilingual text; it is not a clinical or linguistic assessment.
5. Dependency versions, transitive dependencies, and licence compatibility are unverified without `pubspec.lock` and `flutter pub get`.
6. Accessibility checks (TalkBack/VoiceOver, 1.4x text scaling, WCAG contrast, small-screen overflow) have not been run on a device.
7. Reflections and personal notes are stored in local progress records; reduce or make optional if stricter data minimisation is required.
