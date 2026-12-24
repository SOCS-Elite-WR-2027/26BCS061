# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [61cc952] - 2026-12-24 12:01:03 IST

- **Progression**: `ba7690f` --> `61cc952`
- **Old Commit Hash**: `ba7690f`
- **New Commit Hash**: `61cc952`
- **Timestamp (IST)**: `2026-12-24 12:01:03 IST`
- **Commit Message**: `docs: document verified release APK, CI results, and known limitations`

### Progression Summary
Rewrote the root, `Source-Code/`, `apk/`, `assets/`, `setup/`, and `setup/keylogger/` READMEs to document the actual live UI versus implemented-but-unwired catalogue, dialogue engine, and rubric, plus honest privacy, deletion, reminder, and spoken-practice limits.
Recorded the real GitHub Actions run `51517095248` results (analyze clean, 26/26 tests passed, release built), the published `v0.1.0` release asset `BoundaryBuddy.apk` at 51,987,310 bytes with SHA-256 `c105654d37ef9452319e643a9080ba5d72dc66645041515d757e0fbaa4fb99eb`, and minSdk 24 from the Flutter 3.50.4 template.
Stated plainly that no physical-device install, speech runtime test, accessibility check, or screenshots were captured, and that GitHub asset download was too slow to finish locally so the checksum is the CI value. No code or configuration changed.

### Keylogger Report
The newest available log remains `setup/keylogger/Windows/logs/2026-12-23__20-00-27.log` (9083 bytes, last written 2026-12-23 20:20:01 IST).
It records clipboard copy/paste and typing across WhatsApp and the VS Code opencode window (`Common-Template`), ending with repeated backspace input; no newer session log was produced, and no log content was committed.

---

## [ba7690f] - 2026-12-24 10:52:02 IST

- **Progression**: `6399505` --> `ba7690f`
- **Old Commit Hash**: `6399505`
- **New Commit Hash**: `ba7690f`
- **Timestamp (IST)**: `2026-12-24 10:52:02 IST`
- **Commit Message**: `test: wait for snackbar animation before tapping undo`

### Progression Summary
Changed the scenario catalogue skip/undo widget test to call `pumpAndSettle()` after tapping Skip so the snackbar enters the viewport before the test taps Undo, then settle again before checking the restored scenario.
Only the test file changed; it preserves the existing catalogue behaviour and makes the assertion deterministic on the 800x600 test surface.

### Keylogger Report
No newer keylogger log exists; the newest remains `setup/keylogger/Windows/logs/2026-12-23__20-00-27.log` (9083 bytes, last written 2026-12-23 20:20:01 IST), showing clipboard and typing activity in WhatsApp and the VS Code opencode window (`Common-Template`) and ending in repeated backspace input.
The log remains local and was not committed.

---

## [6399505] - 2026-12-24 10:47:20 IST

- **Progression**: `1fc79af` --> `6399505`
- **Old Commit Hash**: `1fc79af`
- **New Commit Hash**: `6399505`
- **Timestamp (IST)**: `2026-12-24 10:47:20 IST`
- **Commit Message**: `fix: align widget tests and snackbar feedback with actual app behavior`

### Progression Summary
Updated `_SettingsTabView` confirmation flows to hide the current snackbar before showing the next one, so the "Local data was deleted" message appears immediately after a prior reset-progress message.
Corrected stale widget-test expectations: the scenario catalogue test now checks the skip snackbar separately from other "no penalty" copy, and the conversation test now mocks `SharedPreferences` and asserts the actual free-text feedback phrase.
No application features or storage formats were changed beyond the snackbar sequencing.

### Keylogger Report
The newest available log remains `setup/keylogger/Windows/logs/2026-12-23__20-00-27.log` (9083 bytes, last written 2026-12-23 20:20:01 IST).
It shows clipboard copy/paste and typing across WhatsApp and the VS Code opencode window (`Common-Template`) and ends with repeated backspace input; no newer session log was available, and the log itself stays local and gitignored.

---

## [1fc79af] - 2026-12-24 10:43:45 IST

- **Progression**: `837cb2f` --> `1fc79af`
- **Old Commit Hash**: `837cb2f`
- **New Commit Hash**: `1fc79af`
- **Timestamp (IST)**: `2026-12-24 10:43:45 IST`
- **Commit Message**: `fix: repair phrase deletion and stabilize tests and conversation layout`

### Progression Summary
Fixed the `PhraseLibraryState.deletePersonalPhrase` compile error by comparing entry counts instead of using the void `removeWhere` result, and removed an unused import plus updated a deprecated dropdown parameter.
Made `ConversationScreen` resilient on short screens by giving messages a scroll area, capping and scrolling the feedback/choices panel, and auto-scrolling to new messages; `ScenarioCatalogueScreen` now supplies its own `Scaffold`.
Updated the home replay and settings deletion widget tests to scroll to off-screen controls, made `Delete all local data` remove the stored preferences key via a new `SettingsStorageService.clear()`, and configured `analysis_options.yaml` to ignore Flutter 3.50 material import deprecation notices.
The CI workflow no longer masks analyze/test failures with `continue-on-error`.

### Keylogger Report
The newest available log is `setup/keylogger/Windows/logs/2026-12-23__20-00-27.log` (9083 bytes, 59 lines, last written 2026-12-23 20:20:01 IST).
It records clipboard copy/paste and typing activity across WhatsApp and the VS Code opencode window (`Common-Template`), ending with repeated backspace input; no newer log was written during this session, and no private log content was committed.

---

## [837cb2f] - 2026-12-24 10:29:06 IST

- **Progression**: `0e3a768` --> `29552c9` --> `837cb2f`
- **Old Commit Hash**: `0e3a768`
- **New Commit Hash**: `837cb2f`
- **Timestamp (IST)**: `2026-12-24 10:29:06 IST`
- **Commit Message**: `ci: build release APK and publish to GitHub releases`

### Progression Summary
Added a manually dispatched GitHub Actions workflow that generates the Android platform project, configures microphone and speech-recognition manifest entries, and builds the release APK.
The workflow runs Flutter analyze and tests for recorded diagnostics, uploads the APK as a workflow artifact, and can create or update the latest GitHub Release with BoundaryBuddy.apk.
No application source code was changed in this commit; the workflow is the reproducible route used to produce and publish the APK.

### Keylogger Report
The newest available log remains `setup/keylogger/Windows/logs/2026-12-23__20-00-27.log` (9083 bytes, last written 2026-12-23 20:20 IST), showing VS Code/opencode commands, clipboard actions, and editing keystrokes from the prior session.
No newer keylogger log was recorded during this session, so this report pairs that latest log with direct inspection of the staged workflow file.
The log folder remains local and gitignored; no private content or secrets were staged.

---

## [0e3a768] - 2026-12-24 09:03:38 IST

- **Progression**: `68fb019` --> `9cea8e5` --> `0e3a768`
- **Old Commit Hash**: `68fb019`
- **New Commit Hash**: `0e3a768`
- **Timestamp (IST)**: `2026-12-24 09:03:38 IST`
- **Commit Message**: `APK and documentation`

### Progression Summary
Updated README.md with setup steps, scenario coverage, feedback rules, privacy behaviour, actual test results, and known limitations.
Added a documentation snapshot to CHANGELOG.md describing the APK build attempt and audit findings without overstating verification.
Recorded that the release APK could not be produced because Flutter tooling and Android platform files are unavailable in this environment.
Left existing application code unchanged and added no placeholder APK; verification commands and their actual failures are documented.

### Keylogger Report
The latest non-empty log `setup/keylogger/Windows/logs/2026-12-23__20-00-27.log` records VS Code/opencode activity including `git add .` typing, paste/backspace edits, and command prompt entry from this session.
These actions align with the staging and documentation workflow for this commit; private chat content and non-application windows are excluded from this report.
The log remains gitignored via `*.log`, and no private conversation content, secrets, or generated build files were staged.
No newer non-empty log was present at commit time; this report is paired with direct inspection of the staged documentation files.

---

## [Documentation snapshot] - 2026-12-23 (not a commit progression entry)

- **Scope:** APK build attempt plus README.md/CHANGELOG.md documentation of setup, scenario coverage, feedback rules, privacy behaviour, actual test results, and known limitations. No commit hash or keylogger report is attributed to this entry; see `README.md` for the full reference.

### Setup and APK
Documented Flutter (`>=3.3.0 <4.0.0`) setup, `flutter pub get`/`analyze`/`test`/`run`, and release APK build/copy steps to `apk/BoundaryBuddy.apk`.
`flutter build apk --release` in `Source-Code/` **failed to execute** (`flutter` not in PATH, `CommandNotFoundException`, exit code 1); no APK artifact was created.
`Source-Code/android/` and `Source-Code/ios/` platform projects and `pubspec.lock` are absent, so platform generation and mic permission setup (`RECORD_AUDIO`, iOS speech/mic usage descriptions) are documented as prerequisites.

### Scenario coverage and feedback rules
Documented 9 catalogue scenarios across 3 categories, 3 complete branching scripted graphs (`no_extra_shift`, `help_deadline`, `pressure_repeat`), and the known wiring gap: `ScenarioCatalogueScreen` is not connected to `DialogueEngine` in the UI.
Documented transparent offline free-text keyword analysis with explicit ambiguous fallback, the 4-criterion assertiveness rubric recognising multiple valid styles, and observable-only wording feedback with uncertainty marking and Disagree/Skip.
Documented opt-in spoken practice with editable transcript, text-only wording feedback, no vocal-tone/emotion inference, no background recording, and mic release on pause/exit/dispose/backgrounding.

### Privacy behaviour and actual test results
Documented local-only `shared_preferences` usage (settings, progress records including optional self-rating/note/takeaway, and a single conversation draft), in-memory-only phrase library, no cloud/network/analytics code, and "Reset progress"/"Delete all local data" controls.
Recorded actual failures: `flutter analyze`, `flutter test`, `flutter build apk --release`, and `adb devices` all failed to execute (tools not in PATH); 9 added unit/widget test files remain unexecuted.
Recorded that physical Android device testing, platform permission verification, dependency licence verification, and accessibility checks could not be performed; no clinical effectiveness is claimed.

### Known limitations
Outstanding: Flutter/ADB-enabled verification, Android/iOS platform files and mic permissions, catalogue-to-engine UI wiring, resolved dependency licences, on-device accessibility/large-text/contrast checks, and stricter minimisation of persisted reflection text.

---

## [68fb019] - 2026-12-23 19:44:37 IST

- **Progression**: `164cb00` --> `55c9939` --> `68fb019`
- **Old Commit Hash**: `164cb00`
- **New Commit Hash**: `68fb019`
- **Timestamp (IST)**: `2026-12-23 19:44:37 IST`
- **Commit Message**: `Automated testing`

### Progression Summary
Added unit tests for dialogue transitions/alternative endings/safety validation, assertiveness rubric rules, and saved-progress storage behavior.
Added widget tests covering scenario selection/skip, custom replies and feedback, pause/restart/exit controls, replay flow, and local-data deletion/reset.
Included coverage for invalid scenario data handling and free-text empty/unknown fallback behavior to protect error-handling paths.
Test files were added under `Source-Code/test/`; Flutter test execution was not run because Flutter/Dart are unavailable in this environment.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__19-07-28.log` (2928 bytes, updated 19:43:42 IST) shows VS Code/OpenCode activity including `git_add_.`, repeated `run_`/commit-workflow command pastes around `SKILL.md`, and clipboard paste actions during this session.
These keystrokes align with the staging/commit workflow for the automated-testing change, though the log does not capture the Dart test source or final commit text contents.
This report combines the log context with direct inspection of the committed test files.
No newer non-empty log was present at commit time.

---

## [164cb00] - 2026-12-23 19:28:22 IST

- **Progression**: `602f321` --> `3f87bc2` --> `164cb00`
- **Old Commit Hash**: `602f321`
- **New Commit Hash**: `164cb00`
- **Timestamp (IST)**: `2026-12-23 19:28:22 IST`
- **Commit Message**: `Performance optimisation`

### Progression Summary
Optimised conversation flow by releasing microphone resources on pause/exit/dispose and app backgrounding, while preserving recoverable local drafts for interrupted sessions.
Reduced unnecessary draft writes during typing and added safer mic-start/empty-state handling so text fallback remains available on modest devices.
Cached validated bundled scenarios once in `ScenarioRepository` for lightweight offline filtering/loading and exposed invalid-data counts.
Surfaced a calm catalogue notice when invalid scenario data is skipped so practice navigation remains smooth.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__19-07-28.log` (2008 bytes, updated 19:24:56 IST) shows VS Code/OpenCode activity including `git_add_.`, repeated `run_`/commit-workflow command pastes around `SKILL.md`, and clipboard paste actions used during the session.
These keystrokes align with the staging/commit workflow for this performance pass, though the log does not capture the Dart edits or the final commit message text content.
This report combines the log context with direct inspection of the committed files.
No newer non-empty log was present at commit time.

---

## [602f321] - 2026-12-23 19:10:29 IST

- **Progression**: `ae02c34` --> `bc406a3` --> `602f321`
- **Old Commit Hash**: `ae02c34`
- **New Commit Hash**: `602f321`
- **Timestamp (IST)**: `2026-12-23 19:10:29 IST`
- **Commit Message**: `Error handling`

### Progression Summary
Hardened conversation input handling for empty replies/transcripts with supportive inline notices and preserved text fallback.
Added local draft save/restore for interrupted sessions and a clear "Leave conversation for now" path so users are never forced to continue uncomfortable dialogue.
Made speech input initialization/start/stop defensive to handle microphone denial or unavailability without crashing.
Validated bundled scenario data and included draft cleanup in "Delete all local data" to keep recoverable storage minimal.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__19-07-28.log` (639 bytes, updated 19:10:18 IST) shows VS Code/OpenCode activity including `git_add_.`, a pasted commit-workflow command while viewing `SKILL.md`, and the typed commit message `Error_handling`.
These keystrokes match this session's staging and commit workflow for error handling, though the log does not include the Dart source itself.
This report combines the log context with direct inspection of the committed files.
No newer non-empty log was present at commit time.

---

## [ae02c34] - 2026-12-23 18:57:38 IST

- **Progression**: `49b24a8` --> `26b6b88` --> `ae02c34`
- **Old Commit Hash**: `49b24a8`
- **New Commit Hash**: `ae02c34`
- **Timestamp (IST)**: `2026-12-23 18:57:38 IST`
- **Commit Message**: `privacy and support`

### Progression Summary
Added a `PrivacySupportCard` clarifying BoundaryBuddy is educational (not therapy/diagnosis/emergency support) and encouraging trusted support or leaving unsafe/threatening situations.
Strengthened Settings with a "Delete all local data" control and clearer copy that data stays on-device, with no background recording and no saved transcript audio.
Updated spoken-practice and reflection UI copy to emphasise opt-in Start/Stop mic use, on-screen-only transcripts, and private deletable reflections.
Kept data minimised by relying on existing local storage only and exposing explicit deletion/reset actions.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__18-35-20.log` (2621 bytes, updated 18:57:13 IST) shows VS Code/OpenCode activity including `git_add_.`, repeated commit-workflow command pastes while viewing `SKILL.md`, and the typed commit message `privacy_aand_support` (corrected).
These keystrokes match this session's staging and commit workflow for privacy and support, though the log does not include the Dart source itself.
This report combines the log context with direct inspection of the committed files.
No newer non-empty log was present at commit time.

---

## [49b24a8] - 2026-12-23 18:50:27 IST

- **Progression**: `e5b3d4d` --> `829ef6c` --> `49b24a8`
- **Old Commit Hash**: `e5b3d4d`
- **New Commit Hash**: `49b24a8`
- **Timestamp (IST)**: `2026-12-23 18:50:27 IST`
- **Commit Message**: `Preferences and reminders`

### Progression Summary
Added `AppSettings`, `SettingsStorageService`, and `SettingsState` to persist adjustable text size, theme mode, opt-in speech mode, and gentle reminder preferences locally.
Applied app-wide text scaling and settings-driven theme/speech behavior in `app.dart`, and added a gentle reminder card on the Home dashboard.
Expanded Settings with text-size controls, reminder enable/time picker, and a confirmed "Reset progress" action that clears local practice records and reflections.
Copy and flow avoid streaks, missed-day penalties, or guilt-based notifications.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__18-35-20.log` (1885 bytes, updated 18:50:08 IST) shows VS Code/OpenCode activity including `run_`, pastes of the commit workflow command while viewing `SKILL.md`, and `git_add_.`.
These keystrokes match this session's staging and commit workflow for preferences and reminders, though the log does not include the Dart source itself.
This report combines the log context with direct inspection of the committed files.
No newer non-empty log was present at commit time.

---

## [e5b3d4d] - 2026-12-23 15:44:50 IST

- **Progression**: `b826677` --> `fed0573` --> `e5b3d4d`
- **Old Commit Hash**: `b826677`
- **New Commit Hash**: `e5b3d4d`
- **Timestamp (IST)**: `2026-12-23 15:44:50 IST`
- **Commit Message**: `personal practice builder`

### Progression Summary
Added `PracticeSetting` and `PersonalPracticeSession` models plus `PersonalPracticeTemplateService` to generate sessions from approved offline local templates using setting, goal, and difficulty.
Fictional partner names are used by default, with no paid APIs or cloud calls.
Added `PracticeBuilderState` and `PracticeBuilderScreen` with a preview and editable title, partner name, context, learning goal, opening line, and follow-up beats.
Wired a "Build a personal practice" entry into `app.dart` that launches `ConversationScreen` with the edited session content.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__15-00-18.log` (7031 bytes, updated 15:41:37 IST) shows the commit message `progress_tracking`, `git add .` in VS Code/OpenCode, and repeated pastes of the commit workflow command while viewing `SKILL.md`.
These keystrokes match this session's staging and commit workflow for the personal practice builder, though the log does not include the Dart source itself.
This report combines the log context with direct inspection of the committed files.
No newer non-empty log was present at commit time.

---

## [b826677] - 2026-12-23 15:35:28 IST

- **Progression**: `238ffcf` --> `fcd25f4` --> `b826677`
- **Old Commit Hash**: `238ffcf`
- **New Commit Hash**: `b826677`
- **Timestamp (IST)**: `2026-12-23 15:35:28 IST`
- **Commit Message**: `progress tracking`

### Progression Summary
Added `PracticeRecord` with JSON serialisation and `ProgressStorageService` using `shared_preferences` to store completed scenarios, optional confidence ratings, and practice dates offline.
Added `ProgressSummaryService` and `ProgressState` to compute 4-week participation summaries and commonly practised skill counts.
Added `WeeklyPracticeCard` and `SkillsSummaryCard` with explicit notes distinguishing participation and self-check-ins from measured real-world communication improvement.
Wired local persistence into `app.dart` so saving a reflection records a session and updates both Home and Progress views.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__15-00-18.log` (5761 bytes, updated 15:32:01 IST) shows VS Code/OpenCode `git add .`, pastes of the commit workflow command while viewing `SKILL.md`, and `Phrase library` commit activity.
These keystrokes match this session's staging and commit workflow for progress tracking, though the log does not include the Dart source itself.
This report combines the log context with direct inspection of the committed files.
No newer non-empty log was present at commit time.

---

## [238ffcf] - 2026-12-23 15:23:12 IST

- **Progression**: `5a31025` --> `b5a95e4` --> `238ffcf`
- **Old Commit Hash**: `5a31025`
- **New Commit Hash**: `238ffcf`
- **Timestamp (IST)**: `2026-12-23 15:23:12 IST`
- **Commit Message**: `Phrase library`

### Progression Summary
Added `PhraseEntry` and `PhraseLibraryRepository` with 15 bundled offline boundary statements, help requests, and calm pressure responses plus search and filters.
Added `PhraseLibraryState` and `PhraseCard` for bookmarking and adding, editing, or deleting personal phrases.
Created `PhraseLibraryScreen` with search, category chips, Bookmarked / My phrases filters, and a personal phrase editor.
Added `SafetyNoticeCard` emphasising that users can leave unsafe situations, end conversations, or seek support rather than keep practising confrontation; wired library access from `HomeScreen` and `app.dart`.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__15-00-18.log` (4376 bytes, updated 15:21:58 IST) shows OpenCode `git add .`, the commit message `session_reflection`, and repeated edits pasting the commit workflow command while viewing `SKILL.md`.
This matches this session's staging and commit workflow for the phrase library, though the keystrokes do not contain the Dart source itself.
This report combines the log context with direct inspection of the staged files.
No newer non-empty log was present at commit time.

---

## [5a31025] - 2026-12-23 15:13:50 IST

- **Progression**: `07adde5` --> `45b3904` --> `5a31025`
- **Old Commit Hash**: `07adde5`
- **New Commit Hash**: `5a31025`
- **Timestamp (IST)**: `2026-12-23 15:13:50 IST`
- **Commit Message**: `session reflection`

### Progression Summary
Added `SessionReflection` with an optional 1-5 self-rating, a short reflection note, and one practical takeaway.
Added `ReflectionProgressService` to compare only the user's own ratings over time, with an explicit disclaimer that ratings do not measure real-world ability or mental health.
Added `ReflectionState`, `SessionReflectionSheet` (Save or Skip), and `ReflectionProgressCard` for the Progress tab.
Wired an "End session and reflect" action and an exit-time reflection prompt into `app.dart`.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__15-00-18.log` (671 bytes, updated 15:12:41 IST) shows VS Code/OpenCode `git add .`, the earlier commit message `optional spoken practice`, and a paste of `/run commit-progression-changelog-builder` while viewing `SKILL.md`.
This matches this session's staging and commit workflow for session reflection, though the log does not contain the Dart source itself.
The report is therefore based on the keystroke context plus direct inspection of the committed files.
No newer non-empty log was present at commit time.

---

## [07adde5] - 2026-12-23 15:06:43 IST

- **Progression**: `e1e7064` --> `ce7291f` --> `07adde5`
- **Old Commit Hash**: `e1e7064`
- **New Commit Hash**: `07adde5`
- **Timestamp (IST)**: `2026-12-23 15:06:43 IST`
- **Commit Message**: `feat(practice): add pressure-free adaptive practice suggestions`

### Progression Summary
Added pure-Dart `PracticeGoal` and `CompletedExercise` models plus `AdaptivePracticeService` to suggest easier, similar, harder, or repeat scenarios from goals and finished exercises.
Added `AdaptivePracticeState` to manage selected goals, completion history, difficult conversations, and progressively specific hints without scoring the user.
Added `AdaptivePracticeCard` on the Home dashboard with goal chips, hint requests, repeat-difficult options, and a pressure-free "Choose a new scenario" action.
Wired the adaptive section into `HomeScreen` and `app.dart` so suggested scenarios launch and category browsing stays available.

### Keylogger Report
The newest log `setup/keylogger/Windows/logs/2026-12-23__15-00-18.log` (269 bytes, updated 15:03:44 IST) shows WhatsApp activity followed by VS Code/OpenCode `git add .` and `run commit-progression-changelog-builder`, matching this session's staging and commit workflow.
The prior log `setup/keylogger/Windows/logs/2026-12-23__14-00-00.log` (4964 bytes, updated 14:59:24 IST) records the earlier commit-message entry `optional spoken practice`, failed `run commit` attempts with no staged files, and repeated workflow commands.
These keystrokes align with the OpenCode commit workflow for adaptive practice, but do not contain the Dart source itself, so this report is based on the committed files plus the log context.
No newer non-empty log was present at commit time.

---

## [e1e7064] - 2026-12-23 14:55:04 IST

- **Progression**: `fe280ce` --> `1bbbd01` --> `e1e7064`
- **Old Commit Hash**: `fe280ce`
- **New Commit Hash**: `e1e7064`
- **Timestamp (IST)**: `2026-12-23 14:55:04 IST`
- **Commit Message**: `optional spoken practice`

### Progression Summary
Added opt-in spoken practice with `speech_to_text` declared in `Source-Code/pubspec.yaml` and wrapped by `SpeechInputService` for graceful errors.
Added `SpokenPracticePanel` with visible Start/Stop microphone controls and an editable transcript plus a Settings opt-in toggle in `app.dart`.
`ConversationScreen` now sends transcript text to `ToneWordingEvaluator` and `FreeTextAnalyzer` for wording feedback only, never inferring vocal tone or emotion.
Typed text remains the complete, always-available fallback with accessibility labels added in `app_strings.dart`.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__14-00-00.log` (4252 bytes, updated 14:49:35 IST) shows VS Code/OpenCode activity running the commit workflow for the previous wording-feedback step and continuing in this session.
It captures commands such as `git add .` and `run commit-progression-changelog-builder`, matching this session's staging and commit activity for optional spoken practice.
The log does not include the Dart source itself, so this report combines the keystroke context with direct inspection of the committed files.
No newer non-empty log was present; earlier logs are smaller and from before this OpenCode session.

---

## [fe280ce] - 2026-12-23 14:27:15 IST

- **Progression**: `b680731` --> `46c0446` --> `fe280ce`
- **Old Commit Hash**: `b680731`
- **New Commit Hash**: `fe280ce`
- **Timestamp (IST)**: `2026-12-23 14:27:15 IST`
- **Commit Message**: `tone and wording feedback`

### Progression Summary
Added `ToneWordingEvaluator` in `Source-Code/lib/services/tone_wording_evaluator.dart` to review written replies using observable text features only.
The evaluator reports visible signals (length, direct refusal words, qualifiers, apology count, uppercase words, and exclamation marks) without inferring emotions or personality.
It returns cautious notes marked as uncertain when signals are limited and offers optional alternative phrases with plain reasons.
Added `WordingFeedbackCard` in `Source-Code/lib/widgets/wording_feedback_card.dart` to show those notes and let users Disagree or Skip feedback.

### Keylogger Report
The latest log `setup/keylogger/Windows/logs/2026-12-23__14-00-00.log` (3452 bytes, updated 14:23:23 IST) shows VS Code/OpenCode activity, including staging files and running the commit-progression-changelog-builder in this session.
It also captures the context switch from Antigravity to continuing work in OpenCode and the request to run the commit workflow for tone and wording feedback.
The keystrokes match this commit's purpose (wording feedback workflow), but the log does not contain the Dart source text itself, so this report is based on the committed files plus the log.
No newer non-empty log was present for this step; `2026-12-23__13-06-24.log` is older (2179 bytes).

---

## [b680731] - 2026-12-23 13:56:00 IST

- **Progression**: `e63fbea` --> `9e4afdf` --> `b680731`
- **Old Commit Hash**: `e63fbea`
- **New Commit Hash**: `b680731`
- **Timestamp (IST)**: `2026-12-23 13:56:00 IST`
- **Commit Message**: `Assertiveness feedback`

### Progression Summary
Added the explainable, offline assertiveness rubric in `Source-Code/lib/services/assertiveness_rubric.dart`.
Evaluates four transparent criteria: Clear request, Direct boundary, Respectful language, and Unnecessary escalation.
Recognises multiple valid communication styles including Concise & direct, Warm & direct, Clear help-seeking, Firm under pressure, and Open / exploratory.
Explicitly avoids penalising concise refusals or missing apologies.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__13-06-24.log` remains empty (0 bytes) with no new keystrokes recorded during this step.
The latest non-empty log is still `2026-12-23__12-00-40.log` (3,864 bytes, last updated `2026-12-23 12:58:54`).
Because no active session keystrokes were captured for the assertiveness rubric, this entry documents the committed file directly.
Check that the Windows keylogger is running if you want live keystrokes captured for upcoming commits.

---

## [e63fbea] - 2026-12-23 13:41:10 IST

- **Progression**: `aadee7d` --> `559cae6` --> `e63fbea`
- **Old Commit Hash**: `aadee7d`
- **New Commit Hash**: `e63fbea`
- **Timestamp (IST)**: `2026-12-23 13:41:10 IST`
- **Commit Message**: `Free-text responses`

### Progression Summary
Added the transparent, offline keyword-and-pattern analyzer for free-text replies in `Source-Code/lib/services/free_text_analyzer.dart`.
Implemented `FreeTextAnalyzer.analyze()` returning `FreeTextAnalysis` with `detectedStyle`, `matchedRules`, `isAmbiguous`, and supportive `FeedbackItem` suggestions.
Added pattern checks for clear refusals, apology phrasing, help requests, sharp wording, and alternative options.
Added an honest ambiguous-input fallback so the app never pretends to understand every meaning.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__13-06-24.log` remains empty (0 bytes) with no new keystrokes recorded during this step.
The latest non-empty log is still `2026-12-23__12-00-40.log` (3,864 bytes, last updated `2026-12-23 12:58:54`).
Because no active session keystrokes were captured for the free-text analyzer, this entry documents the committed file directly.
Check that the Windows keylogger is running if you want live keystrokes captured for upcoming commits.

---

## [aadee7d] - 2026-12-23 13:36:00 IST

- **Progression**: `0c3615e` --> `a4cd5bc` --> `aadee7d`
- **Old Commit Hash**: `0c3615e`
- **New Commit Hash**: `aadee7d`
- **Timestamp (IST)**: `2026-12-23 13:36:00 IST`
- **Commit Message**: `dialogue engine`

### Progression Summary
Added the pure-Dart, UI-independent state-machine dialogue engine in `Source-Code/lib/engine/dialogue_engine.dart`.
Implemented `DialogueValidator.validate()` to verify start nodes, target links, non-terminal options, and DFS cycle detection rejecting looping branches.
Implemented `DialogueEngine` with `loadScenario()`, `chooseOption()`, `retryLastStep()`, `retryScenario()`, and `safeExit()` to record choices and support multiple endings.
Kept zero Flutter UI imports inside the engine so it can be unit-tested independently.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__13-06-24.log` remains empty (0 bytes) with no new keystrokes recorded during this step.
The latest non-empty log is still `2026-12-23__12-00-40.log` (3,864 bytes, last updated `2026-12-23 12:58:54`).
Because no active session keystrokes were captured for the dialogue engine, this entry documents the committed file directly.
Check that the Windows keylogger is running if you want live keystrokes captured for upcoming commits.

---

## [0c3615e] - 2026-12-23 13:27:00 IST

- **Progression**: `033da7f` --> `99b8534` --> `0c3615e`
- **Old Commit Hash**: `033da7f`
- **New Commit Hash**: `0c3615e`
- **Timestamp (IST)**: `2026-12-23 13:27:00 IST`
- **Commit Message**: `Scripted scenario content`

### Progression Summary
Added pure-Dart branching dialogue script models and content for BoundaryBuddy under `Source-Code/lib/`.
Created `DialogueNode` and `DialogueOption` (`models/dialogue_node.dart`) with speaker prompts, options, next-node links, feedback, and terminal closing notes.
Created `ScriptedScenarios` (`data/scripted_scenarios.dart`) with three original, stereotype-free branching conversations covering declining a shift request, asking a teacher for help/extension, and handling repeated workplace pressure.
Every branch provides multiple respectful responses, realistic partner reactions, and non-judgmental feedback.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__13-06-24.log` remains empty (0 bytes) with no new keystrokes recorded during this step.
The latest non-empty log is still `2026-12-23__12-00-40.log` (3,864 bytes, last updated `2026-12-23 12:58:54`).
Because no active session keystrokes were captured for the scripted scenario content, this entry documents the committed files directly.
Check that the Windows keylogger is running if you want live keystrokes captured for upcoming commits.

---

## [033da7f] - 2026-12-23 13:24:00 IST

- **Progression**: `2707ac6` --> `18979e5` --> `033da7f`
- **Old Commit Hash**: `2707ac6`
- **New Commit Hash**: `033da7f`
- **Timestamp (IST)**: `2026-12-23 13:24:00 IST`
- **Commit Message**: `Conversation Interface`

### Progression Summary
Built the virtual partner Conversation Interface for BoundaryBuddy under `Source-Code/lib/`.
Added pure-Dart `DialogueSender`, `DialogueMessage`, `ResponseChoice`, and `FeedbackItem` models (`models/dialogue_message.dart`).
Added readable, accessible `DialogueBubble` (`widgets/dialogue_bubble.dart`) and a separate live-region `FeedbackPanel` (`widgets/feedback_panel.dart`).
Created `ConversationScreen` (`screens/conversation_screen.dart`) with a pause button opening session controls, suggested response choices, and a custom text input with `TextInputAction.send` keyboard submit.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__13-06-24.log` remains empty (0 bytes) with no new keystrokes recorded during this step.
The latest non-empty log is still `2026-12-23__12-00-40.log` (3,864 bytes, last updated `2026-12-23 12:58:54`).
Because no active session keystrokes were captured for the Conversation Interface, this entry documents the committed files directly.
Check that the Windows keylogger is running if you want live keystrokes captured for upcoming commits.

---

## [2707ac6] - 2026-12-23 13:20:00 IST

- **Progression**: `2995205` --> `4a789a9` --> `2707ac6`
- **Old Commit Hash**: `2995205`
- **New Commit Hash**: `2707ac6`
- **Timestamp (IST)**: `2026-12-23 13:20:00 IST`
- **Commit Message**: `scenario catelogue`

### Progression Summary
Added the searchable Scenario Catalogue for BoundaryBuddy under `Source-Code/lib/`.
Created pure-Dart `Scenario` and `ScenarioDifficulty` models (`models/scenario.dart`) and the offline `ScenarioRepository` (`services/scenario_repository.dart`) with 9 scenarios across Saying No, Asking for Help, and Handling Pushy People.
Added `ScenarioCard` (`widgets/scenario_card.dart`) displaying context, difficulty, duration, learning goal, Choose scenario, and penalty-free Skip actions.
Added `ScenarioCatalogueScreen` (`screens/scenario_catalogue_screen.dart`) with search, category filter chips, undoable skip snackbar, and Show skipped restore.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__13-06-24.log` remains empty (0 bytes) with no new keystrokes recorded during this step.
The latest non-empty log is still `2026-12-23__12-00-40.log` (3,864 bytes, last updated `2026-12-23 12:58:54`).
Because no active session keystrokes were captured for the Scenario Catalogue, this entry documents the committed files directly.
Check that the Windows keylogger is running if you want live keystrokes captured for upcoming commits.

---

## [2995205] - 2026-12-23 13:16:00 IST

- **Progression**: `f8922fa` --> `27b926e` --> `2995205`
- **Old Commit Hash**: `f8922fa`
- **New Commit Hash**: `2995205`
- **Timestamp (IST)**: `2026-12-23 13:16:00 IST`
- **Commit Message**: `Navigation`

### Progression Summary
Implemented persistent 4-tab navigation (`Home`, `Practice`, `Progress`, `Settings`) for BoundaryBuddy under `Source-Code/lib/`.
Added `NavigationState` (`state/navigation_state.dart`) to manage tab switching and automatically pause/preserve unfinished practice sessions when leaving Practice.
Added `showSessionControlsSheet` (`widgets/session_controls_sheet.dart`) with clear Pause, Restart, and Exit actions for any conversation.
Added `BoundaryBuddyApp` (`app.dart`) using `IndexedStack` and Material 3 `NavigationBar`, plus `main.dart` as the entry point.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__12-00-40.log` grew to 3,864 bytes (last updated `2026-12-23 12:58:54`), covering the Design System and Home Dashboard workflow.
A newer log file, `2026-12-23__13-06-24.log`, is currently empty (0 bytes) and has not captured keystrokes for the Navigation step yet.
Because the newer log is empty, this report documents the committed Navigation files directly.
Verify the Windows keylogger is actively writing to `2026-12-23__13-06-24.log` for upcoming commits.

---

## [f8922fa] - 2026-12-23 12:59:00 IST

- **Progression**: `926cfb2` --> `f2edd1b` --> `f8922fa`
- **Old Commit Hash**: `926cfb2`
- **New Commit Hash**: `f8922fa`
- **Timestamp (IST)**: `2026-12-23 12:59:00 IST`
- **Commit Message**: `Home dashboard`

### Progression Summary
Built the BoundaryBuddy Home Dashboard under `Source-Code/lib/` using the Material 3 design system.
Added pure-Dart models for `ScenarioCategory` (`Saying No`, `Asking for Help`, `Handling Pushy People`) and `DashboardSummary` / `RecentSessionItem`.
Added accessible widgets for the assertive communication explainer (`AssertiveIntroCard`) and category cards (`CategoryCard`).
Created `HomeScreen` with a prominent Start Practice button, no-sign-in reassurance, progress summary card, scenario categories, and recent sessions with Replay support.

### Keylogger Report
No newer keystrokes were recorded after the previous entry; `setup/keylogger/Windows/logs/2026-12-23__12-00-40.log` remains empty (0 bytes).
The latest non-empty log is still `2026-12-23__11-48-07.log` (687 bytes) from the earlier `.agents/` relocation session.
Because no active session keystrokes were captured for this step, this entry documents the staged Home Dashboard files directly.
Check that the Windows keylogger is running if you want live keystrokes captured for upcoming commits.

---

## [926cfb2] - 2026-12-23 12:37:30 IST

- **Progression**: `c37ea18` --> `66a734f` --> `926cfb2`
- **Old Commit Hash**: `c37ea18`
- **New Commit Hash**: `926cfb2`
- **Timestamp (IST)**: `2026-12-23 12:37:30 IST`
- **Commit Message**: `Design system`

### Progression Summary
Added the welcoming Material 3 design system for BoundaryBuddy under `Source-Code/lib/theme/`.
Created calm light and dark colour palettes (`app_colors.dart`) and readable, generous typography (`app_typography.dart`).
Added `AppTheme.light` and `AppTheme.dark` (`app_theme.dart`) with large touch targets (`48px` min, `52px` buttons), rounded cards, and accessible navigation styling.
Added non-judgmental UI wording and semantic accessibility labels in `app_strings.dart`.

### Keylogger Report
No newer keystrokes were recorded after the previous entry; `setup/keylogger/Windows/logs/2026-12-23__12-00-40.log` remains empty (0 bytes).
The latest non-empty log is still `2026-12-23__11-48-07.log` (687 bytes), which covers the earlier `.agents/` relocation session.
Because no active session keystrokes were captured for this step, this entry documents the staged design-system files directly.
Check that the Windows keylogger is running if you want live keystrokes captured for upcoming commits.

---

## [c37ea18] - 2026-12-23 12:18:00 IST

- **Progression**: `0bc95d4` --> `c37ea18`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `c37ea18`
- **Timestamp (IST)**: `2026-12-23 12:18:00 IST`
- **Commit Message**: `repositary analysis`

### Progression Summary
Created the new branch `main-2` and relocated the `commit-progression-changelog-builder` skill from `setup/.agents/` to the repository root `.agents/` folder.
Updated `opencode.json` so `skills` now points to `./.agents/skills` instead of `./setup/.agents/skills`.
Updated `setup/AGENTS.md` to reference the root `.agents/skills/commit-progression-changelog-builder/` path for both `SKILL.md` and `update_changelog.py`.
Added the compiled Windows keylogger binary `setup/keylogger/Windows/klog_logger.exe` (66,485 bytes) in this commit.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__11-48-07.log` (687 bytes) is the latest non-empty log; `2026-12-23__12-00-40.log` is empty (0 bytes).
The log records typing in VS Code instructing that the agent should live in the `Common-Template` root folder and not inside `setup/`.
This directly matches the commit's move of `.agents/skills/commit-progression-changelog-builder/` out of `setup/` and the matching updates to `opencode.json` and `setup/AGENTS.md`.
A few unrelated keystrokes in WhatsApp and VS Code (`PROMPT.md`) were also captured during the same session.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
