# Implementation Plan — BoundaryBuddy

## Goal
- **App name:** BoundaryBuddy
- **Statement:** A simple, offline-first mobile app where users can practise saying no, asking for help, and responding to social or workplace pressure in a safe, supportive space.
- **Outcome:** When users open the app, they can pick a realistic scenario, practise responding using guided choices or free text, receive respectful and encouraging feedback (never judgemental), and track their growing confidence over time.

## Screens & Bottom Navigation

### Bottom Navigation Items (4 tabs)
1. **Home** (`home_screen.dart`) — Daily practice suggestion, quick category shortcuts, and a supportive confidence summary.
2. **Practice** (`practice_hub_screen.dart`) — Browse and filter scenarios by category: *Saying No*, *Asking for Help*, and *Responding to Pressure*.
3. **Journal** (`journal_screen.dart`) — Saved reflections, past practice attempts, and personal boundary scripts.
4. **Progress** (`progress_screen.dart`) — Gentle streak/milestone overview, completed scenarios count, and confidence trend (no harsh scoring).

### Secondary / Modal Screens
- **Scenario Detail & Practice Screen** (`scenario_practice_screen.dart`) — Displays the situation, multiple response styles (passive, respectful/assertive, firm, or custom free-text), and lets the user submit a reply.
- **Feedback Screen** (`feedback_screen.dart`) — Supportive, non-judgemental feedback highlighting strengths, a gentle suggestion, and a sample respectful phrasing, with an option to save to Journal.
- **Settings Sheet / Screen** (`settings_screen.dart`) — Theme toggle (system/light/dark), optional daily reminder note, and clear-local-data control.

## Data Model & Local Persistence (Offline-First)

- **No login required.** All data stays locally on the device using `shared_preferences` (JSON-serialized lists/maps) for simplicity and reliability across Android and Web.
- **Core models (`lib/models/`):**
  - `Scenario` — `id`, `title`, `category` (`sayingNo`, `askingForHelp`, `pressure`), `difficulty` (`easy`, `medium`, `stretch`), `situation`, `options` (`List<ResponseOption>`), `samplePhrasing`.
  - `ResponseOption` — `id`, `label`, `style` (`respectful`, `hesitant`, `blunt`), `feedbackTitle`, `strengthNote`, `gentleTip`.
  - `PracticeEntry` — `id`, `scenarioId`, `category`, `userResponse`, `style`, `confidenceRating` (1–5 self-check), `createdAt`.
  - `SavedScript` — `id`, `title`, `category`, `text`, `createdAt`.
- **Storage service (`lib/services/local_storage_service.dart`):** Loads/saves `PracticeEntry` list, `SavedScript` list, and theme preference.
- **Seed data (`lib/data/seed_scenarios.dart`):** Curated offline pack of 12+ realistic, everyday scenarios across the three categories.

## Theme & Folder Structure

- **Theme:** Material 3 with calm, reassuring teal/sage primary seed color (`#2A7B76`), soft neutral surfaces, rounded cards, clear typography, and full **Light + Dark** support (`ColorScheme.fromSeed`).
- **Folder structure (`Source-Code/lib/`):**
  ```
  lib/
  ├── main.dart
  ├── app.dart
  ├── theme/
  │   └── app_theme.dart
  ├── models/
  │   ├── scenario.dart
  │   ├── practice_entry.dart
  │   └── saved_script.dart
  ├── data/
  │   └── seed_scenarios.dart
  ├── services/
  │   ├── local_storage_service.dart
  │   └── feedback_engine.dart
  ├── state/
  │   └── app_state.dart
  ├── screens/
  │   ├── home_screen.dart
  │   ├── practice_hub_screen.dart
  │   ├── scenario_practice_screen.dart
  │   ├── feedback_screen.dart
  │   ├── journal_screen.dart
  │   ├── progress_screen.dart
  │   └── settings_screen.dart
  └── widgets/
      ├── category_card.dart
      ├── scenario_tile.dart
      ├── confidence_selector.dart
      └── empty_state.dart
  ```

## Milestones (M1 – M6)

| Milestone | What It Delivers | Screenshot |
|---|---|---|
| **M1** | App shell, Material 3 light/dark theme, bottom navigation (4 tabs), Home screen with daily prompt & category cards | `assets/screenshots/01-home.png` |
| **M2** | Scenario models, seed data (12+ scenarios across 3 categories), Practice Hub with category filtering | `assets/screenshots/02-practice-hub.png` |
| **M3** | Scenario Practice screen with guided response options and custom free-text input | `assets/screenshots/03-scenario-practice.png` |
| **M4** | Supportive Feedback engine & Feedback screen (strengths, gentle tip, sample phrasing, self-check confidence rating) | `assets/screenshots/04-feedback.png` |
| **M5** | Local persistence (`shared_preferences`), Journal screen (past attempts + personal boundary scripts CRUD) | `assets/screenshots/05-journal.png` |
| **M6** | Progress screen (gentle milestones & confidence summary), Settings (light/dark toggle, reset data), polish & tests | `assets/screenshots/06-progress.png` |

## Verification at Each Milestone
- Run `flutter analyze` inside `Source-Code/` → 0 errors.
- Run `flutter test` inside `Source-Code/` → all unit and widget tests pass.
- Capture a real screenshot to `assets/screenshots/NN-short-name.png`.
- Commit via `commit-progression-changelog-builder` (2 commits: change + `docs(changelog)`).

## Risks & Open Questions
- **Environment tooling:** `flutter`, `adb`, and `python` are currently not found on `PATH` in this environment. Flutter SDK needs to be installed/added to `PATH` before running `flutter create`, `flutter analyze`, `flutter test`, or release builds.
- **No external backend:** Free-text feedback uses a deterministic, rule-based, supportive feedback engine offline (`feedback_engine.dart`) so the app works reliably with zero internet or API keys.
- **Tone & safety:** Feedback must always stay encouraging and non-judgemental (avoid red "wrong" badges or harsh scores).
