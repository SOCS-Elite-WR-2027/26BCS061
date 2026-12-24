# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [bc37531] - 2026-12-24 15:44:35 IST

- **Progression**: `344f684` --> `fdbc5a4` --> `bc37531`
- **Old Commit Hash**: `344f684`
- **New Commit Hash**: `bc37531`
- **Timestamp (IST)**: `2026-12-24 15:44:35 IST`
- **Commit Message**: `Add helpful wording feedback and Add optional speech and flexible practice`

### Progression Summary
Updated `Source-Code/lib/models/feedback_report.dart` with `isUnderstandable`, `isDirect`, `isRespectful`, `maySoundHarsh`, `isUncertain`, and `whySuggestion` fields.
Expanded `Source-Code/lib/services/feedback_service.dart` to accept short refusals without apologies, explain suggestions, mark uncertain feedback, and never guess feelings or personality.
Added `Source-Code/lib/services/practice_recommender.dart` to suggest easier or harder practice based on completed exercises and self-check confidence.
Updated `Source-Code/lib/screens/conversation_screen.dart` with **Hint**, **Skip**, **Disagree**, `(Uncertain)` indicator, `Why:` explanation, and a visible optional microphone button.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__14-54-27.log` remains the latest log file in `setup/keylogger/Windows/logs/`.
It only contains the earlier short session starting at `2026-12-24T14:54:27` across VS Code (`PROMPT.md`, the log file) and Chrome WhatsApp.
No newer `.log` file was created while adding wording feedback and flexible practice controls.
This commit records the feedback and optional-speech milestone following `344f684`.

---

## [344f684] - 2026-12-24 15:40:07 IST

- **Progression**: `ccfe3f1` --> `2182f32` --> `344f684`
- **Old Commit Hash**: `ccfe3f1`
- **New Commit Hash**: `344f684`
- **Timestamp (IST)**: `2026-12-24 15:40:07 IST`
- **Commit Message**: `Make the conversation flow work and Allow users to write their own replies`

### Progression Summary
Upgraded `Source-Code/lib/services/conversation_engine.dart` to validate `startNodeId` and graph links (`validateGraph()`), guard against endless loops (`_visitedNodeIds` and `maxSteps = 12`), and support `safeExit()` and `replay()`.
Added `Source-Code/lib/services/reply_analyser.dart` using transparent offline keyword and pattern rules to classify custom replies (`respectful`, `hesitant`, `blunt`).
Explicitly flagged unclear, blank, or vague replies (`isClear: false`) with helpful suggestions instead of pretending to understand them.
Updated `Source-Code/lib/screens/conversation_screen.dart` to connect `ReplyAnalyser` to the custom reply box.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__14-54-27.log` remains the latest log file in `setup/keylogger/Windows/logs/`.
It only contains the earlier short session starting at `2026-12-24T14:54:27` across VS Code (`PROMPT.md`, the log file) and Chrome WhatsApp.
No newer `.log` file was created while implementing the conversation engine and custom reply analyser.
This commit records the engine and free-text reply milestone following `ccfe3f1`.

---

## [ccfe3f1] - 2026-12-24 15:38:13 IST

- **Progression**: `f0450e6` --> `48c8110` --> `ccfe3f1`
- **Old Commit Hash**: `f0450e6`
- **New Commit Hash**: `ccfe3f1`
- **Timestamp (IST)**: `2026-12-24 15:38:13 IST`
- **Commit Message**: `Write the practice conversations`

### Progression Summary
Expanded `Source-Code/lib/data/seed_dialogues.dart` (+282 / -63 lines) with original, stereotype-free branching dialogues.
Added tailored conversations for declining an extra task, asking a teacher for help, clarifying instructions with a colleague, and responding to repeated pressure.
Included respectful reply variations, hesitant alternatives with gentle tips, and realistic responses from the virtual partner.
Kept a clean fallback branching dialogue for the remaining scenarios in `seed_scenarios.dart`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__14-54-27.log` remains the latest log file in `setup/keylogger/Windows/logs/`.
It only contains the earlier short session starting at `2026-12-24T14:54:27` across VS Code (`PROMPT.md`, the log file) and Chrome WhatsApp.
No newer `.log` file was created while writing the branching practice conversations.
This commit records the practice-content milestone following `f0450e6`.

---

## [f0450e6] - 2026-12-24 15:36:37 IST

- **Progression**: `389e9e7` --> `790bec3` --> `f0450e6`
- **Old Commit Hash**: `389e9e7`
- **New Commit Hash**: `f0450e6`
- **Timestamp (IST)**: `2026-12-24 15:36:37 IST`
- **Commit Message**: `Build the conversation screen`

### Progression Summary
Added `Source-Code/lib/data/seed_dialogues.dart` to generate a branching dialogue (`start` → `pushback` → `end`) for each scenario.
Built `Source-Code/lib/screens/conversation_screen.dart` with chat bubbles, ready-made reply choices, and a keyboard-accessible custom reply box (`TextInputAction.send`).
Added a pause menu bottom sheet (Resume, Restart scenario, Leave), a separate supportive feedback area, a confidence self-check slider, and Replay/Done controls.
Updated `Source-Code/lib/app.dart` to open `ConversationScreen` on scenario selection and save completed sessions to `AppState`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__14-54-27.log` remains the latest log file in `setup/keylogger/Windows/logs/`.
It only contains the earlier short session starting at `2026-12-24T14:54:27` across VS Code (`PROMPT.md`, the log file) and Chrome WhatsApp.
No newer `.log` file was created while building the conversation screen.
This commit records the chat-style conversation milestone following `389e9e7`.

---

## [389e9e7] - 2026-12-24 15:33:57 IST

- **Progression**: `1f95844` --> `e9d70ce` --> `389e9e7`
- **Old Commit Hash**: `1f95844`
- **New Commit Hash**: `389e9e7`
- **Timestamp (IST)**: `2026-12-24 15:33:57 IST`
- **Commit Message**: `.Set up navigation and Add the scenario list`

### Progression Summary
Updated `Source-Code/lib/app.dart` to connect the 4-tab `NavigationBar` (`Home`, `Practice`, `Progress`, `Settings`) and pass selected categories into `PracticeHubScreen`.
Added `learningGoal` to `Scenario` and created `Source-Code/lib/data/seed_scenarios.dart` with 9 offline scenarios across *Saying No*, *Asking for Help*, and *Responding to Pressure*.
Added `Source-Code/lib/widgets/scenario_tile.dart` and `Source-Code/lib/screens/practice_hub_screen.dart` with search, category filter chips, and zero-penalty skip/undo support.
Added `Source-Code/lib/screens/settings_screen.dart` with dark theme, gentle tips, and optional speech input toggles.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__14-54-27.log` remains the latest log file in `setup/keylogger/Windows/logs/`.
It only contains the earlier short session starting at `2026-12-24T14:54:27` across VS Code (`PROMPT.md`, the log file) and Chrome WhatsApp.
No newer `.log` file was created while building navigation, settings, and the searchable scenario list.
This commit records the navigation and scenario-list milestone following `1f95844`.

---

## [1f95844] - 2026-12-24 15:31:39 IST

- **Progression**: `4bed5df` --> `8ecfcee` --> `1f95844`
- **Old Commit Hash**: `4bed5df`
- **New Commit Hash**: `1f95844`
- **Timestamp (IST)**: `2026-12-24 15:31:39 IST`
- **Commit Message**: `Create the app design and Build the home screen`

### Progression Summary
Added `Source-Code/lib/theme/app_theme.dart` with a calm teal/sage Material 3 light and dark theme, rounded cards, and easy-to-tap button sizes.
Added `Source-Code/lib/widgets/category_card.dart` with accessible `Semantics` labels for the three scenario categories.
Built `Source-Code/lib/screens/home_screen.dart` with **Start Practice**, a short explanation of assertive communication, categories, progress snapshot, and recent sessions (no sign-in needed).
Wired `Source-Code/lib/app.dart` and `Source-Code/lib/main.dart` with a 4-tab `NavigationBar` (`Home`, `Practice`, `Journal`, `Progress`).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__14-54-27.log` remains the latest log file in `setup/keylogger/Windows/logs/`.
It only contains the earlier short session starting at `2026-12-24T14:54:27` across VS Code (`PROMPT.md`, the log file) and Chrome WhatsApp.
No newer `.log` file was created while building the Material 3 theme and Home screen.
This commit records the app design and Home screen milestone following `4bed5df`.

---

## [4bed5df] - 2026-12-24 15:29:16 IST

- **Progression**: `42d7aed` --> `7704813` --> `4bed5df`
- **Old Commit Hash**: `42d7aed`
- **New Commit Hash**: `4bed5df`
- **Timestamp (IST)**: `2026-12-24 15:29:16 IST`
- **Commit Message**: `Check the setup and organise the code`

### Progression Summary
Checked the local environment (Git and agent skill ready; JDK 9 present; Flutter, Android SDK, and Gradle missing on `PATH`).
Added pure Dart models in `Source-Code/lib/models/` for scenarios, dialogue nodes, response options, feedback reports, practice sessions, and user preferences.
Added UI-independent services in `Source-Code/lib/services/` (`conversation_engine.dart`, `feedback_service.dart`, `storage_service.dart`, `speech_service.dart`) and state in `lib/state/app_state.dart`.
Created placeholder folders for `screens/`, `widgets/`, `theme/`, and `data/` using BSD-3-Clause offline-first choices with zero paid APIs.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__14-54-27.log` remains the latest log file in `setup/keylogger/Windows/logs/`.
It only contains the earlier short session starting at `2026-12-24T14:54:27` across VS Code (`PROMPT.md`, the log file) and Chrome WhatsApp.
No newer `.log` file was created during the setup check and code organisation step.
This commit records the organised `Source-Code/lib/` scaffold following `42d7aed`.

---

## [42d7aed] - 2026-12-24 15:24:36 IST

- **Progression**: `bffc8a2` --> `bd9561f` --> `42d7aed`
- **Old Commit Hash**: `bffc8a2`
- **New Commit Hash**: `42d7aed`
- **Timestamp (IST)**: `2026-12-24 15:24:36 IST`
- **Commit Message**: `. Make a development plan`

### Progression Summary
Added `DEVELOPMENT_PLAN.md` detailing the Flutter & Dart build plan for **BoundaryBuddy**.
Covered scenario selection, branching conversations (`ConversationNode` graph), supportive offline feedback, replay, and local progress tracking (`shared_preferences`).
Structured six incremental build phases that deliver the basic text-based practice flow first before adding persistence, progress views, and tests.
No application code was added in this commit.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__14-54-27.log` remains the latest log file in `setup/keylogger/Windows/logs/`.
It only contains the earlier short session starting at `2026-12-24T14:54:27` across VS Code (`PROMPT.md`, the log file) and Chrome WhatsApp.
No newer `.log` file was created while authoring `DEVELOPMENT_PLAN.md`.
This commit records the development-plan step following `bffc8a2`.

---

## [bffc8a2] - 2026-12-24 15:15:47 IST

- **Progression**: `7836740` --> `1b7cf70` --> `bffc8a2`
- **Old Commit Hash**: `7836740`
- **New Commit Hash**: `bffc8a2`
- **Timestamp (IST)**: `2026-12-24 15:15:47 IST`
- **Commit Message**: `Define the app clearly`

### Progression Summary
Added `IMPLEMENTATION_PLAN.md` defining **BoundaryBuddy** as a simple, offline-first app for practising saying no, asking for help, and responding to pressure.
Documented the 4-tab bottom navigation (Home, Practice, Journal, Progress), secondary screens, local JSON persistence (`shared_preferences`), and Material 3 light/dark theme.
Planned six small, commit-ready milestones (M1–M6) with screenshot targets and `flutter analyze`/`flutter test` verification.
No application code has been written yet; awaiting approval before moving to Step 3.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__14-54-27.log` remains the latest log file in `setup/keylogger/Windows/logs/`.
It contains only the earlier short session starting at `2026-12-24T14:54:27` across VS Code (`PROMPT.md`, the log file) and Chrome WhatsApp.
No newer `.log` file was generated during the drafting of `IMPLEMENTATION_PLAN.md`.
The log confirms the keylogger session captured prior activity, while this commit reflects the app-planning step.

---

## [7836740] - 2026-12-24 15:12:52 IST

- **Progression**: `284228b` --> `7836740`
- **Old Commit Hash**: `284228b`
- **New Commit Hash**: `7836740`
- **Timestamp (IST)**: `2026-12-24 15:12:52 IST`
- **Commit Message**: `understand the project`

### Progression Summary
Added the compiled Windows keylogger binary `setup/keylogger/Windows/klog_logger.exe` (66,485 bytes) to the repository on branch `24dec26-cslab`.
No source code, configuration, or documentation files were modified in this commit.
This checkpoint follows `284228b`, which moved the `.agents/` folder to the repository root.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__14-54-27.log` captures a brief session starting at `2026-12-24T14:54:27` in VS Code (`PROMPT.md` and the log file itself).
It records minimal test keystrokes (`s`, `swwswsws`) while viewing the repository files.
It also shows a brief switch to Google Chrome (WhatsApp) with typed characters followed by backspaces.
The log confirms the Windows keylogger is active and writing entries, though it contains no code edits matching the binary.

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
