# BoundaryBuddy

BoundaryBuddy is an offline-first Flutter role-play trainer for practising respectful
boundaries: saying no, asking for help, and responding to repeated pressure. It is a
supportive, educational practice tool — **not therapy, diagnosis, medical advice, or
emergency support**. No clinical effectiveness or real-world communication improvement is
claimed.

## Download and install (Android)

- **Latest GitHub Release:** <https://github.com/SOCS-Elite-WR-2027/26BCS061/releases/latest>
- **Direct APK download:** <https://github.com/SOCS-Elite-WR-2027/26BCS061/releases/latest/download/BoundaryBuddy.apk>
- **Asset name:** `BoundaryBuddy.apk`
- **Version / package:** `0.1.0+1` (`com.example.boundary_buddy`)
- **Release tag:** `v0.1.0`
- **APK size / SHA-256:** `51,987,310` bytes / `c105654d37ef9452319e643a9080ba5d72dc66645041515d757e0fbaa4fb99eb`
- **Minimum Android SDK:** 24 (Android 7.0; Flutter 3.50.4 generated-project default)
- **Local build output (generated, not committed):** `apk/BoundaryBuddy.apk`

Install on an Android phone with USB debugging enabled:

```powershell
adb install -r apk\BoundaryBuddy.apk
```

Or download `BoundaryBuddy.apk` from the latest release, copy it to the phone, and open it
from a file manager (allow "Install unknown apps" for that file manager when prompted).
If updating over an older build fails, uninstall the previous package first:

```powershell
adb uninstall com.example.boundary_buddy
```

The app requires no account, sign-in, or internet connection. Optional spoken practice
needs microphone permission and an on-device speech recogniser; typed replies remain
available if speech is unsupported or permission is denied. Release builds currently use
the Flutter debug signing configuration — configure a production keystore before
publishing to Google Play or distributing production-signed builds.

## Project structure

```text
Common-Template/
├─ README.md                     # Project overview, setup, features, verification, limits
├─ CHANGELOG.md                  # Commit-by-commit progression log
├─ PROMPT.md                     # Original five-step build prompt/template instructions
├─ opencode.json                 # Root OpenCode config wiring the commit skill
├─ .github/workflows/
│  └─ build-apk.yml              # CI: analyze/test gates, build APK, publish release
├─ .agents/skills/
│  └─ commit-progression-changelog-builder/
│     ├─ SKILL.md                # Two-commit changelog workflow instructions
│     └─ scripts/update_changelog.py
├─ Source-Code/                  # Flutter application (all flutter commands run here)
│  ├─ lib/
│  │  ├─ main.dart               # Entry point (runApp)
│  │  ├─ app.dart                # App shell, 4-tab navigation, session/reflection wiring
│  │  ├─ data/scripted_scenarios.dart    # 3 branching dialogue graphs
│  │  ├─ engine/dialogue_engine.dart     # Pure-Dart dialogue state/transition engine
│  │  ├─ models/                 # Settings, scenarios, dialogue, records, phrases, builder
│  │  ├─ screens/                # Home, Practice tab is in app.dart, catalogue, conversation,
│  │  │                          # phrase library, personal practice builder
│  │  ├─ services/               # Offline logic and local storage services
│  │  ├─ state/                  # ChangeNotifier navigation/settings/progress states
│  │  ├─ theme/                  # Material 3 colours, typography, spacing, strings
│  │  └─ widgets/                # Cards, sheets, feedback/wording/spoken-practice panels
│  ├─ test/
│  │  ├─ unit/                   # Rubric, dialogue engine, free text, progress storage
│  │  └─ widget/                 # Conversation, catalogue, replay, settings deletion
│  ├─ pubspec.yaml               # Flutter package name, version, dependencies
│  ├─ analysis_options.yaml      # Ignores Flutter 3.50 material-import deprecation notices
│  └─ README.md                  # Detailed application/developer documentation
├─ apk/README.md                 # Release artifact and installation instructions
├─ assets/README.md              # Screenshot conventions and bundled asset notes
├─ assets/screenshots/.gitkeep   # Screenshot folder (no screenshots committed yet)
└─ setup/                        # Template scaffolding: keylogger, AGENTS.md, commit prompt,
                                 # setup README; reusable across projects
```

### Android platform files

`Source-Code/android/` is not committed in this checkout. The release workflow generates a
standard Flutter Android project in a temporary folder, copies `android/` into
`Source-Code/`, adds the microphone/speech manifest entries, and builds the APK. Local
builds can do the same with the commands below.

## Setup and build

Requirements:

- Flutter SDK with Dart `>=3.3.0 <4.0.0`. The release workflow uses Flutter `3.50.4`
  stable.
- Java 17 (Temurin in CI) and an Android SDK for APK builds (platform tools, a current
  Android platform, and build-tools).
- Optional: an Android phone/emulator with USB debugging for `flutter run` / `adb install`.

Local development:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run            # connected Android device/emulator
```

Generate the Android platform project if `Source-Code/android` is absent (generate in a
temporary folder so existing app files are not overwritten, then copy `android/` in):

```powershell
cd Source-Code
flutter create --platforms=android --project-name boundary_buddy --org com.example "$env:TEMP\boundary_buddy_platform"
Copy-Item "$env:TEMP\boundary_buddy_platform\android" .\android -Recurse
```

Before building, make sure `Source-Code/android/app/src/main/AndroidManifest.xml` contains
the `speech_to_text` declarations and the `BoundaryBuddy` label:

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

For iOS builds add `NSMicrophoneUsageDescription` and
`NSSpeechRecognitionUsageDescription` to `Info.plist`. Never commit
`android/local.properties`, `build/`, `.dart_tool/`, or log files.

Release APK build:

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\BoundaryBuddy.apk
```

### Automated release workflow

`.github/workflows/build-apk.yml` runs on `workflow_dispatch` (with an optional
`release_tag` input) or on `v*` tags. It:

1. sets up Java 17 and Flutter 3.50.4;
2. generates the Android platform project if needed and patches the manifest;
3. runs `flutter pub get`, `flutter analyze`, and `flutter test` as required checks before
   building;
4. builds `flutter build apk --release`;
5. copies the APK to `apk/BoundaryBuddy.apk` and uploads it as the `BoundaryBuddy-apk`
   workflow artifact;
6. publishes the APK to the GitHub Release for the requested tag and marks it as latest.

Trigger it manually from **Actions → Build release APK → Run workflow** (branch `main-2`,
`release_tag: v0.1.0`) or with the GitHub CLI:

```powershell
gh workflow run build-apk.yml --ref main-2 -f release_tag=v0.1.0
```

Direct dependencies (`Source-Code/pubspec.yaml`):

- `speech_to_text: ^7.0.0` — optional dictation only
- `shared_preferences: ^2.3.0` — local settings, progress, and draft storage
- dev: `flutter_lints: ^4.0.0`

## What the app does today

### Navigation

The app has a Material 3 `NavigationBar` with four tabs: **Home**, **Practice**,
**Progress**, and **Settings**. All content is offline and no sign-in is required.

### Home dashboard

`Source-Code/lib/screens/home_screen.dart` provides:

- the BoundaryBuddy header and tagline plus a primary **Start practice** button;
- a "Private, offline-first practice - no sign-in required" line;
- an `AssertiveIntroCard` explaining the educational, non-judgmental approach;
- a gentle-reminder card that links to Settings → reminders;
- the **Adaptive practice** card: goal chips (Build confidence, Say no clearly, Ask for
  help, Stay calm under pressure), a suggested catalogue scenario with an adjustment label
  and reason, **Practise this**, **Request a hint**, and **Choose a new scenario**;
- the **Your progress** card showing completed sessions and areas explored;
- a **Browse phrase library** button that pushes `PhraseLibraryScreen`;
- scenario category cards for Saying No, Asking for Help, and Handling Pushy People;
- a **Recent sessions** list (up to three latest records) with replay, or an empty-state
  card.

Note: `Start practice`, **Practise this**, category cards, and replay currently update the
lightweight session state shown on the Practice tab; they do not open a scripted
`DialogueEngine` conversation. `Choose a new scenario` selects the first suggested goal
category and starts that same session state.

### Practice tab

`_PracticeTabView` in `Source-Code/lib/app.dart` shows either a "Ready to practise?" card
or an active/paused session card:

- with no active session: **Start practice**, **Build a personal practice**, and
  **Open conversation demo** (label notes when spoken practice is enabled);
- with an active session: the session title, "Step N saved on this device.", **Resume
  conversation** when paused or **Next prompt** otherwise, **Pause**, **Restart**, **Exit**,
  **Build a personal practice**, **End session and reflect**, and **Open conversation demo**.

The active-session controls are local navigation state; they do not themselves contain a
conversation. Real conversations are opened by the demo and personal builder actions below.

### Conversation screen

`Source-Code/lib/screens/conversation_screen.dart` is used by the conversation demo and
the personal practice builder. It provides:

- an app bar with the scenario title, partner name, a pause/restart/exit sheet button, and
  a close button;
- partner and user dialogue bubbles (`DialogueBubble`);
- optional suggested response choices;
- a free-text reply field with keyboard submit and a send button; empty replies show a
  supportive inline notice;
- a separate non-judgmental `FeedbackPanel` for suggested-choice feedback and a
  `WordingFeedbackCard` for typed/transcript feedback with **Disagree** and **Skip**
  controls;
- `SpokenPracticePanel` when spoken practice is enabled: Start/Stop mic button, editable
  transcript field, status message, and **Use transcript**; text input is always available;
- inline notices for empty input, recovered drafts, and speech errors;
- recovery of one unfinished conversation draft stored locally and cleared after a reply
  is sent or a suggested choice is picked;
- microphone release on pause/exit/dispose and on app background/inactive/detached
  lifecycle events; no background or continuous recording.

The **Open conversation demo** action launches a hardcoded "Saying No - Warm-up"
conversation with fictional partner **Sam**, two suggested reply choices, and a follow-up
partner reply per choice. Custom typed replies (and speech transcripts used as replies) are
analysed locally by `FreeTextAnalyzer` and `ToneWordingEvaluator`. Exiting the demo opens the
optional reflection sheet and ends the session state.

### Personal practice builder

`Source-Code/lib/screens/practice_builder_screen.dart` and
`Source-Code/lib/services/personal_practice_template_service.dart`:

- choose one of 5 settings (Workplace, Classroom, Friendship, Family, Community), 4 goals
  (Build confidence, Say no clearly, Ask for help, Stay calm under pressure), and 3
  difficulty levels (Gentle, Moderate, Challenging);
- a fictional partner name per setting is used by default (Alex, Prof. Rivera, Priya,
  Casey, Robin) and can be edited;
- preview and edit the generated title, opening prompt, context, and follow-up lines before
  starting;
- starting opens `ConversationScreen` with the generated opening prompt, two suggested
  responses, and the selected difficulty's follow-up beats.

Templates and generated content are fully local. No paid APIs, cloud calls, or network
requests are used.

### Phrase library

`Source-Code/lib/screens/phrase_library_screen.dart` and
`Source-Code/lib/services/phrase_library_repository.dart` contain **15 bundled phrases**
(5 each for Saying No, Asking for Help, and Handling Pushy People), plus:

- search across phrase text, notes, and category;
- category chips and filters for Bookmarked and My phrases;
- bookmark toggling;
- add, edit, and delete personal phrases;
- a safety notice card.

Bundled phrases, bookmarks, and personal phrases live in memory in
`PhraseLibraryState` for the current app run only; they are not persisted.

### Progress tab

`_ProgressTabView` in `Source-Code/lib/app.dart` shows:

- `WeeklyPracticeCard`: participation and optional self-ratings across the last four
  calendar weeks (Monday–Sunday);
- `SkillsSummaryCard`: practice counts by category and total sessions;
- `ReflectionProgressCard`: summary of in-memory session reflections for the current app
  run.

Progress records and optional self-ratings are persisted locally. The reflection summary
list is in memory for the current app run and clears on app restart.

### Settings tab

`_SettingsTabView` in `Source-Code/lib/app.dart` provides:

- appearance: System / Light / Dark theme and a text-scale slider from 0.9x to 1.4x;
- practice options: opt-in spoken practice toggle (shows microphone controls and editable
  transcript; text feedback only);
- gentle reminders: opt-in toggle and time picker. This is an in-app preference displayed on
  the Home reminder card only — no OS notification scheduling, alarm, or permission is
  implemented;
- your data: **Reset progress** (clears saved progress records and in-memory reflections)
  and **Delete all local data** (also removes the stored settings key, resets the in-memory
  settings to defaults, and clears the conversation draft), both with confirmation dialogs;
- the `PrivacySupportCard` with educational-not-therapy, safety, and privacy notices.

### Optional spoken practice

`Source-Code/lib/services/speech_input_service.dart` wraps `speech_to_text` and
`Source-Code/lib/widgets/spoken_practice_panel.dart` renders the controls. Spoken practice
is off by default and only shown in `ConversationScreen` when enabled in Settings. A visible
Start/Stop button controls listening; the editable transcript can be corrected before use;
wording feedback uses transcript text only and never infers vocal tone, emotion, intent, or
personality. If speech recognition is unavailable or permission is denied, the panel shows
a plain message and typing continues to work.

## Features implemented in code but not wired into the live UI

These pieces are implemented, unit/widget tested, and part of the project, but are not
currently reachable from the running app's navigation:

- **Scenario catalogue screen** (`Source-Code/lib/screens/scenario_catalogue_screen.dart`,
  `Source-Code/lib/services/scenario_repository.dart`): 9 original, offline scenarios across
  3 categories with search, category chips, difficulty labels, context/learning goals, a
  "Skip" action with Undo, invalid-data notice, and defensive validation.
- **Dialogue engine and scripted graphs** (`Source-Code/lib/engine/dialogue_engine.dart`,
  `Source-Code/lib/data/scripted_scenarios.dart`): 3 complete branching role-plays with
  alternative endings (`no_extra_shift`, `help_deadline`, `pressure_repeat`), validation of
  node/option references, completed/exited statuses, and state reset.
- **Assertiveness rubric** (`Source-Code/lib/services/assertiveness_rubric.dart`): a
  four-criterion, explainable, non-judgmental rubric (`Clear request`, `Direct boundary`,
  `Respectful language`, `Unnecessary escalation`) recognising five styles: Firm under
  pressure, Warm & direct, Concise & direct, Clear help-seeking, and Open / exploratory.

`ScenarioCatalogueScreen` is not referenced by the app shell; `DialogueEngine`/scripted
graphs and `AssertivenessRubric` are exercised by tests but not called by the live
`ConversationScreen`. This is a known wiring limitation, not a build failure.

## Scenario coverage

### Catalogue (9 scenarios)

| Category | Scenario ID | Title | Difficulty |
| --- | --- | --- | --- |
| Saying No | `no_extra_shift` | Declining a last-minute extra shift | Gentle |
| Saying No | `no_group_work` | Saying no to taking over a group task | Moderate |
| Saying No | `no_weekend_plans` | Turning down weekend plans when tired | Gentle |
| Asking for Help | `help_deadline` | Asking for a deadline extension | Gentle |
| Asking for Help | `help_clarify` | Asking a manager to clarify priorities | Moderate |
| Asking for Help | `help_friend` | Asking a friend for emotional support | Gentle |
| Handling Pushy People | `pressure_guilt` | Responding to guilt-tripping after saying no | Challenging |
| Handling Pushy People | `pressure_repeat` | Holding firm when asked a second time | Moderate |
| Handling Pushy People | `pressure_interrupt` | Handling someone who talks over you | Challenging |

### Scripted branching graphs (3 scenarios)

| Scenario ID | Fictional partner | Start node | Branching / endings |
| --- | --- | --- | --- |
| `no_extra_shift` | Sam (Teammate) | `shift_start` | Clear no, soft no, or trade → follow-up/hold firm or alternative endings (`shift_accept`, `shift_accept_alt`) |
| `help_deadline` | Prof. Rivera (Teacher) | `deadline_start` | Direct plan or clarify first → extension/support paths (`deadline_support`, `deadline_done`) |
| `pressure_repeat` | Jordan (Colleague) | `repeat_start` | Broken record or acknowledge → repeated push → firm ending (`repeat_end`) |

## Feedback rules

- **Free-text analyser (`FreeTextAnalyzer`):** transparent offline keyword/regex rules
  detect clear refusal phrases (`cannot`, `can't`, `won't`, `not able`, `no thanks`,
  `pass tonight`, etc.), apology phrasing, help/clarification words, sharp wording, and
  alternative-time words. It returns a recognised style plus what worked and an optional
  alternative phrase. Empty input returns a gentle empty-reply prompt; unknown/ambiguous
  input openly states that simple offline rules cannot judge every phrasing.
- **Wording evaluator (`ToneWordingEvaluator`):** reports only observable text features:
  word count, presence of a direct refusal word, softening qualifiers (`maybe`, `probably`,
  `sort of`, `kind of`, `i guess`, `just`), apology count ≥ 2, uppercase words (`[A-Z]{3,}`),
  and multiple exclamation marks. Feedback is marked uncertain when no observable suggestion
  signals are present; suggestions are labelled optional and users can Disagree/Skip.
- **Assertiveness rubric (service only, not wired):** recognises multiple valid styles,
  never penalises a concise refusal or absence of apology, and never gives a pass/fail
  score.
- **Spoken practice:** transcript text only; no vocal tone, emotion, intent, or personality
  inference; no audio or separate transcript recording is saved.
- **Progress and reflection:** participation-based summaries and the user's own optional
  1–5 check-ins; no streak penalty, guilt notifications, or claims of measuring real
  ability or mental health.

## Privacy behaviour

- **Offline-only:** no sign-in, no cloud sync, and no HTTP/network/analytics/local-socket
  code in `Source-Code/lib`.
- **Local storage keys (`shared_preferences`):**
  - `boundary_buddy_settings_v1` — text scale, theme mode name, spoken-practice toggle,
    reminder enabled toggle, reminder hour/minute.
  - `boundary_buddy_progress_v1` — completed practice records (scenario id/title/category,
    completion date, optional 1–5 self-rating, `reflectionNote`, `takeaway`).
  - `boundary_buddy_conversation_draft_v1` — one in-progress draft (`key`, `text`,
    `transcript`, `savedAt`) used for interrupted-session recovery; cleared after
    sending/picking a choice and by Delete all local data.
- **Reflections/notes:** the reflection sheet accepts an optional 1–5 self-check, short
  reflection note, and takeaway. Saved reflections are held in memory for the current app
  run, while a completed record with rating/note/takeaway is persisted inside progress
  records; both are cleared by Reset progress / Delete all local data.
- **Speech:** transcripts stay on screen to edit/send and are not saved as a separate
  transcript or audio recording; there is no background recording; microphone resources are
  released on pause/exit/dispose/app backgrounding.
- **Deletion:** Settings offer "Reset progress" (clears progress records and in-memory
  reflections) and "Delete all local data" (clears progress records and in-memory
  reflections, removes the stored settings key, resets in-memory settings to defaults, and
  clears the conversation draft). Neither uses penalties or cloud copies.
- **Limits:** storage relies on platform-default `SharedPreferences` protection (no
  app-level encryption at rest). Platform permission manifests and runtime microphone
  behaviour still need on-device verification.
- **Safety:** the app states it is educational support, not therapy, and advises leaving or
  stopping if a situation feels threatening/unsafe and reaching out to trusted people or
  local support services.

## Actual test and verification results

These are the results recorded from the final passing GitHub Actions run
[`51517095248`](https://github.com/SOCS-Elite-WR-2027/26BCS061/actions/runs/51517095248)
(`Build release APK`, manually dispatched on branch `main-2` at commit `d00e4e6` with
`release_tag: v0.1.0`):

- **Toolchain:** Flutter `3.50.4` stable, Java `17.0.21` (Temurin), Ubuntu runner; Android
  platform project generated by `flutter create` and manifest patched by the workflow.
- **Dependencies:** `flutter pub get` completed successfully.
- **Analyze:** `flutter analyze` — `No issues found! (ran in 4.7s)`.
- **Tests:** `flutter test` — **26 tests passed**, 0 failed (unit + widget test files listed
  below; all 9 test files ran).
- **Build:** `flutter build apk --release` succeeded (Gradle `assembleRelease` 221.5 s),
  reporting `Built build/app/outputs/flutter-apk/app-release.apk (52.0MB)`.
- **Published APK:** copied to `apk/BoundaryBuddy.apk`, **51,987,310 bytes**, SHA-256
  `c105654d37ef9452319e643a9080ba5d72dc66645041515d757e0fbaa4fb99eb` (from the workflow's
  `Collect APK` step), and uploaded as workflow artifact `BoundaryBuddy-apk`.
- **GitHub Release:** tag `v0.1.0` created as the latest release from commit `d00e4e6`, with
  asset `BoundaryBuddy.apk` (GitHub API: `uploaded`, 51,987,310 bytes, content type
  `application/vnd.android.package-archive`). The direct URL
  <https://github.com/SOCS-Elite-WR-2027/26BCS061/releases/latest/download/BoundaryBuddy.apk>
  returned HTTP 200 with `Content-Length: 51987310`; a full download did not finish in this
  workspace because GitHub asset throughput was very slow, so the hash above is the CI value
  for the same uploaded file rather than a locally recomputed download hash.
- **Earlier failed runs (now fixed):** `51514091810` failed to compile
  (`PhraseLibraryState.deletePersonalPhrase` used a `void` result) and showed test/layout
  failures; `51515881540` had 4 widget-test failures; `51516459246` had 1 remaining widget-test
  failure (snackbar Undo off-screen). Each fix is recorded in `CHANGELOG.md`.

**Not verified in this workspace:**

- No physical Android device or emulator install, `adb` run, microphone/speech permission
  flow, or runtime offline/reminder behaviour was tested. The app was executed in widget
  tests and compiled into the APK; it was not manually exercised on a device here.
- No accessibility checks (TalkBack, large text, contrast, small screens) were performed.
- No screenshots were captured or committed (`assets/screenshots/` contains only `.gitkeep`).
- This workspace has no local Flutter, Dart, Java, or Android SDK, so analyze/test/build were
  performed only in GitHub Actions, not locally.

Test files:
- `Source-Code/test/unit/assertiveness_rubric_test.dart`
- `Source-Code/test/unit/dialogue_engine_test.dart`
- `Source-Code/test/unit/free_text_analyzer_test.dart`
- `Source-Code/test/unit/progress_storage_test.dart`
- `Source-Code/test/widget/conversation_screen_test.dart`
- `Source-Code/test/widget/home_replay_test.dart`
- `Source-Code/test/widget/scenario_catalogue_invalid_data_test.dart`
- `Source-Code/test/widget/scenario_catalogue_test.dart`
- `Source-Code/test/widget/settings_deletion_test.dart`

## Known limitations

1. The scenario catalogue screen, scripted `DialogueEngine` graphs, and assertiveness rubric
   are not connected to the live UI flow; real conversations available in the app are the
   hardcoded warm-up demo and personal-practice-builder sessions. **Start practice**,
   **Practise this**, category cards, and replay update the lightweight session state on the
   Practice tab rather than opening `ConversationScreen`.
2. Rule-based feedback can misclassify nuanced, sarcastic, or multilingual text and is not
   a clinical or linguistic assessment.
3. Physical Android device testing has not been completed in this workspace; on-device
   speech permissions/denial, mic release, replay, progress persistence, and offline
   behaviour need physical-device confirmation.
4. `Source-Code/android/` is generated during the CI build rather than committed; local
   builds need `flutter create` (or the CI workflow) and the manifest entries above.
5. Dependency versions and transitive licences are resolved during CI `flutter pub get`;
   `Source-Code/pubspec.lock` is not committed in this checkout.
6. Accessibility checks (TalkBack, large text, contrast, small screens) have not been
   performed on a physical device.
7. Reflection notes/takeaways are stored locally in progress records; minimise or make
   optional if stricter data minimisation is required.
8. Gentle reminders are an in-app preference/card only; no OS notification scheduling is
   implemented.
9. No clinical effectiveness, therapeutic outcome, or real-world communication improvement
   is claimed.
