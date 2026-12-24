# BoundaryBuddy — Flutter application (`Source-Code/`)

This folder contains the complete Flutter source for **BoundaryBuddy**, an offline-first
role-play trainer for practising respectful boundaries (saying no, asking for help, and
responding to repeated pressure). It is an educational practice tool — **not therapy,
diagnosis, medical advice, or emergency support**. No clinical effectiveness or real-world
communication improvement is claimed.

All `flutter` commands are run from this folder.

## Requirements

- Flutter SDK with Dart `>=3.3.0 <4.0.0` (the release workflow and verification results
  below use Flutter `3.50.4` stable; no local Flutter toolchain was available in this
  workspace).
- Java 17 and an Android SDK for APK builds (platform tools, a current Android platform,
  build-tools).
- Optional: a connected Android device or emulator with USB debugging enabled.

Direct dependencies (`pubspec.yaml`):

- `flutter` (SDK)
- `speech_to_text: ^7.0.0` — optional spoken practice only
- `shared_preferences: ^2.3.0` — local settings, progress, and conversation draft
- Dev: `flutter_test` (SDK), `flutter_lints: ^4.0.0`

App metadata: package name `boundary_buddy`, version `0.1.0+1`, Android application ID
`com.example.boundary_buddy` (generated with `--org com.example`), display label
`BoundaryBuddy`.

## Quick start

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run            # connected Android device / emulator
```

## Android platform files and permissions

`android/` is not committed in this checkout. The CI workflow generates it in a temporary
folder and copies it into `Source-Code/` before building. To build locally, generate a
platform project in an isolated folder (so existing app files are untouched) and copy
`android/` into this folder:

```powershell
cd Source-Code
flutter create --platforms=android --project-name boundary_buddy --org com.example "$env:TEMP\boundary_buddy_platform"
Copy-Item "$env:TEMP\boundary_buddy_platform\android" .\android -Recurse
```

Or run `flutter create --platforms=android --project-name boundary_buddy --org com.example .`
inside `Source-Code/` if you prefer in-place generation and review any project-file updates.

Then ensure `android/app/src/main/AndroidManifest.xml` contains the microphone permission,
speech-recognition service query, and `BoundaryBuddy` label required by `speech_to_text`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.RECORD_AUDIO" />

    <queries>
        <intent>
            <action android:name="android.speech.RecognitionService" />
        </intent>
    </queries>

    <application android:label="BoundaryBuddy" ...>
        ...
    </application>
</manifest>
```

The CI workflow patches exactly these entries after generating the Android project.
Spoken practice is opt-in inside the app and always falls back to typed text if speech
recognition is unavailable or permission is denied. For iOS platform builds, add
`NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription` to `Info.plist`.
Never commit `android/local.properties` or generated build output (`build/`, `.dart_tool/`).

## Release build

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\BoundaryBuddy.apk
```

The GitHub Actions workflow `.github/workflows/build-apk.yml` performs this build
automatically and publishes `BoundaryBuddy.apk` to the latest GitHub Release
(<https://github.com/SOCS-Elite-WR-2027/26BCS061/releases/latest>). Release builds currently
use the Flutter debug signing configuration; configure a production keystore before
publishing to a store.

## Project structure

```text
Source-Code/
├─ lib/
│  ├─ main.dart                  # Entry point (runApp(const BoundaryBuddyApp()))
│  ├─ app.dart                   # Root shell: MaterialApp, 4 tabs, session/reflection wiring
│  ├─ data/
│  │  └─ scripted_scenarios.dart # 3 branching dialogue graphs (not wired to UI yet)
│  ├─ engine/
│  │  └─ dialogue_engine.dart    # Pure-Dart dialogue state/transition + graph validation
│  ├─ models/
│  │  ├─ app_settings.dart       # Theme, text scale, speech, reminder preferences
│  │  ├─ completed_exercise.dart # Adaptive-practice history entry
│  │  ├─ dashboard_summary.dart  # Home progress/recent-session summary
│  │  ├─ dialogue_message.dart   # Bubble data + FeedbackItem for suggested choices
│  │  ├─ dialogue_node.dart      # Scripted node/option definitions
│  │  ├─ personal_practice_session.dart
│  │  ├─ phrase_entry.dart       # Phrase text, note, category, bookmark/personal flags
│  │  ├─ practice_builder_options.dart # 5 practice settings + defaults
│  │  ├─ practice_goal.dart      # 4 user-selectable goals
│  │  ├─ practice_record.dart    # Persisted completed session record
│  │  ├─ scenario.dart           # Catalogue scenario model
│  │  ├─ scenario_category.dart  # Saying No / Asking for Help / Handling Pushy People
│  │  └─ session_reflection.dart # Optional self-rating, note, takeaway
│  ├─ screens/
│  │  ├─ home_screen.dart        # Home tab content
│  │  ├─ conversation_screen.dart# Real conversation UI (demo + personal builder)
│  │  ├─ phrase_library_screen.dart # Searchable phrase library with personal phrases
│  │  ├─ practice_builder_screen.dart # Personal practice builder + preview/editor
│  │  └─ scenario_catalogue_screen.dart # Catalogue UI (implemented, not referenced by app)
│  ├─ services/
│  │  ├─ adaptive_practice_service.dart # Pure-Dart easier/similar/harder/repeat suggestions
│  │  ├─ assertiveness_rubric.dart      # 4-criterion explainable rubric (not wired to UI)
│  │  ├─ conversation_draft_service.dart # Single recoverable conversation draft
│  │  ├─ free_text_analyzer.dart        # Offline keyword rules + ambiguous fallback
│  │  ├─ personal_practice_template_service.dart # Approved local session templates
│  │  ├─ phrase_library_repository.dart # 15 bundled phrases + filtering
│  │  ├─ progress_storage_service.dart  # shared_preferences progress persistence
│  │  ├─ progress_summary_service.dart  # Weekly/skill participation summaries
│  │  ├─ reflection_progress_service.dart # In-memory reflection summary + disclaimer
│  │  ├─ scenario_repository.dart       # 9 validated catalogue scenarios
│  │  ├─ settings_storage_service.dart  # shared_preferences settings persistence
│  │  ├─ speech_input_service.dart      # Optional speech_to_text wrapper
│  │  └─ tone_wording_evaluator.dart    # Observable text-feature wording feedback
│  ├─ state/                     # ChangeNotifier states: navigation, settings, progress,
│  │                             # reflection, phrase library, adaptive practice, builder
│  ├─ theme/                     # app_colors, app_strings, app_theme, app_typography
│  └─ widgets/                   # Cards, sheets, bubbles, feedback/wording panels, etc.
├─ test/
│  ├─ unit/
│  │  ├─ assertiveness_rubric_test.dart
│  │  ├─ dialogue_engine_test.dart
│  │  ├─ free_text_analyzer_test.dart
│  │  └─ progress_storage_test.dart
│  └─ widget/
│     ├─ conversation_screen_test.dart
│     ├─ home_replay_test.dart
│     ├─ scenario_catalogue_invalid_data_test.dart
│     ├─ scenario_catalogue_test.dart
│     └─ settings_deletion_test.dart
├─ pubspec.yaml                  # Package metadata and dependencies
├─ analysis_options.yaml         # Ignore Flutter 3.50 material-import deprecations
└─ README.md
```

`analysis_options.yaml` configures the analyzer to ignore Flutter 3.50's
`package:flutter/material.dart` deprecation notices so `flutter analyze` stays green; the
app has not migrated to `package:material_ui/material_ui.dart`.

## Implementation notes

- **Offline-first:** no sign-in, network calls, analytics, or cloud sync. All logic and
  content are bundled locally; data stays on the device via `shared_preferences`.
- **Navigation (`app.dart`, `state/navigation_state.dart`):** four bottom tabs — Home,
  Practice, Progress, Settings. Switching away from an active Practice session pauses it;
  **Resume conversation** returns to Practice, **Restart** resets step count, **Exit** clears
  the active session and returns Home. This navigation state is separate from
  `ConversationScreen` sessions opened by the demo/builder.
- **Home dashboard:** adaptive practice card (goal chips, suggested catalogue scenario,
  hint, new-scenario button), progress overview, browse phrase library, category cards,
  reminder card, and recent sessions with replay. Replay and category taps begin the
  lightweight session state rather than opening a scripted conversation.
- **Conversation UI (`screens/conversation_screen.dart`):** dialogue bubbles, optional
  suggested response choices, custom typed replies with keyboard submit, separate feedback
  and wording cards, inline notices, optional spoken-practice panel with editable transcript,
  pause/restart/exit bottom sheet, draft recovery, and microphone release on pause/exit/
  dispose/app lifecycle changes. Messages scroll and auto-follow the latest bubble; the
  feedback/choices panel is capped at 55% of the body height and scrolls internally so short
  screens do not overflow, while the reply composer stays fixed at the bottom.
- **Personal practice builder:** setting + goal + difficulty + editable preview generates a
  session from local templates with fictional participant names by default, then opens
  `ConversationScreen` with two suggested responses and follow-up beats.
- **Phrase library:** 15 bundled phrases (5 per category), search, category filter,
  bookmarks, add/edit/delete personal phrases, safety notice. Entries live in memory only.
- **Reflection:** exiting a demo/builder conversation or choosing **End session and reflect**
  opens an optional 1–5 self-check, short reflection note, and takeaway sheet. Saved
  reflections populate the in-memory Progress reflection summary; a completed record
  (including rating/note/takeaway) is persisted in `boundary_buddy_progress_v1` unless the
  sheet is skipped.
- **Settings:** theme mode, text-scale slider (0.9–1.4x), opt-in spoken practice, in-app
  gentle reminder preference/time (no OS notification scheduling), **Reset progress**,
  **Delete all local data** (which removes the stored settings key, resets in-memory settings
  to defaults, clears progress/reflections, and removes the conversation draft), and the
  privacy/support card.
- **Catalogue and scripted graphs:** `ScenarioRepository` bundles 9 validated scenarios (3
  per category); `ScriptedScenarios` + `DialogueEngine` implement 3 branching graphs
  (`no_extra_shift`, `help_deadline`, `pressure_repeat`) with alternative endings and
  validation. `ScenarioCatalogueScreen` exists and is tested, but is not referenced by
  `BoundaryBuddyApp`; the scripted graphs and `AssertivenessRubric` are also not called by
  the live UI.
- **Feedback:** non-judgmental, explainable rules only; no pass/fail score, no emotion or
  vocal-tone inference. Empty/unknown replies fall back to an explicit ambiguous message.
- **Privacy:** progress records, settings, and one conversation draft are stored locally and
  can be deleted from Settings. Speech transcripts remain on screen to edit/send and are not
  saved as audio; there is no background recording.
- **Error handling:** invalid bundled scenarios are skipped, malformed local data falls back
  safely, microphone errors are caught, and interrupted sessions recover a draft.
- **Accessibility:** Material 3 light/dark themes, 0.9–1.4x text scaling, 48dp minimum touch
  targets, semantic labels on key controls, and a text fallback for speech.

## Automated tests

```powershell
flutter test
```

Test files:

- `test/unit/assertiveness_rubric_test.dart` — rubric criteria and style recognition.
- `test/unit/dialogue_engine_test.dart` — transitions, alternative endings, safety exit,
  invalid graph/option errors.
- `test/unit/free_text_analyzer_test.dart` — clear-refusal recognition and empty/ambiguous
  fallback.
- `test/unit/progress_storage_test.dart` — round-trip storage, malformed data tolerance,
  record validation/clamping.
- `test/widget/conversation_screen_test.dart` — suggested choices, custom replies,
  feedback, pause/restart/exit controls, spoken-practice fallback, draft behavior.
- `test/widget/home_replay_test.dart` — home summary and replay interaction (scrolls to
  the recent-session card).
- `test/widget/scenario_catalogue_test.dart` — catalogue display/search/category/skip/undo.
- `test/widget/scenario_catalogue_invalid_data_test.dart` — invalid-data handling notice.
- `test/widget/settings_deletion_test.dart` — reset progress and delete-all-local-data flows
  (including removal of the stored settings key and draft).

## Verification

Verified in the final passing GitHub Actions run
[`51517095248`](https://github.com/SOCS-Elite-WR-2027/26BCS061/actions/runs/51517095248)
(`Build release APK`, manually dispatched on `main-2` at commit `d00e4e6` with
`release_tag: v0.1.0`):

- **Toolchain:** Flutter `3.50.4` stable, Java `17.0.21` Temurin on `ubuntu-latest`; Android
  project generated by `flutter create --platforms=android --project-name boundary_buddy
  --org com.example .` and manifest patched by the workflow.
- **`flutter pub get`:** succeeded.
- **`flutter analyze`:** `No issues found! (ran in 4.7s)`.
- **`flutter test`:** **26 tests passed** (0 failed), covering the 9 test files listed above.
- **`flutter build apk --release`:** succeeded (`assembleRelease` 221.5 s); Flutter reported
  `Built build/app/outputs/flutter-apk/app-release.apk (52.0MB)`.
- **Release artifact:** `BoundaryBuddy.apk`, **51,987,310 bytes**, SHA-256
  `c105654d37ef9452319e643a9080ba5d72dc66645041515d757e0fbaa4fb99eb` (CI `sha256sum`),
  published as GitHub Release `v0.1.0` latest asset (API state `uploaded`, same size).
- **Minimum Android SDK:** 24 (Android 7.0), from Flutter 3.50.4's generated-project default
  (`flutter.minSdkVersion = 24` in `FlutterExtension.kt`; not extracted from the APK on a
  device in this environment).

Not verified here: no physical Android device/emulator install, speech-recognition or
microphone-permission runtime test, accessibility test, or screenshot capture was performed.
Earlier runs `51514091810`, `51515881540`, and `51516459246` failed on real compile/test
issues that were then fixed; see `CHANGELOG.md` for the full progression. No local Flutter,
Dart, Java, or Android SDK is installed in this workspace, so commands were run by CI only.

## Known limitations

- The scenario catalogue screen, scripted dialogue graphs, and assertiveness rubric are not
  wired into the app's live navigation/conversation flow.
- Start practice, adaptive "Practise this", category cards, and replay update the Practice
  tab's session state rather than opening a real conversation.
- Keyword/regex feedback can misclassify nuanced, sarcastic, or multilingual replies.
- Speech recognition availability, permission prompts, microphone release, and offline
  behaviour must be verified on a physical Android device.
- Gentle reminders are an in-app preference only; no OS notification is scheduled.
- `pubspec.lock` and generated `android/` are not committed in this checkout; CI resolves
  dependencies and generates the Android project during the release build.
- Device accessibility/contrast/large-text checks have not been performed on hardware.
- Reflection summaries in the Progress tab are in-memory for the current app run; persisted
  progress records include optional rating/note/takeaway.
- No clinical effectiveness, therapeutic outcome, or real-world ability improvement is
  claimed.
