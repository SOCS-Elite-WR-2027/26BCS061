# Development Plan — BoundaryBuddy (Flutter & Dart)

## Approach
Build the **basic text-based practice flow first** (end-to-end: pick a scenario → walk through a branching conversation → get supportive feedback → replay), then layer in persistence, polish, and progress tracking.

## Core Modules (Flutter & Dart)

### 1. Scenario Selection
- **Files:** `lib/models/scenario.dart`, `lib/data/seed_scenarios.dart`, `lib/screens/practice_hub_screen.dart`, `lib/widgets/scenario_tile.dart`
- **Features:**
  - Three categories: *Saying No*, *Asking for Help*, and *Responding to Pressure*.
  - Filter chips at the top of the Practice Hub to switch categories or view all.
  - Each scenario card shows title, short prompt, difficulty (`Easy`, `Medium`, `Stretch`), and a subtle completed check if already practised.

### 2. Branching Conversations (Text-Based Flow First)
- **Files:** `lib/models/conversation_node.dart`, `lib/screens/scenario_practice_screen.dart`
- **Data structure:**
  - Each `Scenario` holds a `startNodeId` and a `Map<String, ConversationNode>`.
  - Each `ConversationNode` contains:
    - `id`: node identifier
    - `promptText`: what the other person says
    - `choices`: `List<ConversationChoice>` (each has `label`, `style`, `nextNodeId`, and optional `feedbackTip`)
    - `isEnd`: `true` when the conversation finishes and transitions to feedback
  - Optional free-text input at key nodes so users can write their own reply and map it to supportive guidance.

### 3. Supportive Feedback
- **Files:** `lib/services/feedback_engine.dart`, `lib/screens/feedback_screen.dart`
- **Features:**
  - Rule-based offline engine summarizing the choices made across the branch.
  - Always encouraging and non-judgemental:
    - **What went well** (strength note)
    - **Gentle idea for next time** (tip)
    - **Example respectful phrasing** (sample line)
  - Optional 1–5 **confidence self-check** (`lib/widgets/confidence_selector.dart`).

### 4. Replay
- **Files:** `lib/screens/feedback_screen.dart`, `lib/screens/scenario_practice_screen.dart`
- **Features:**
  - **Try again** button on the Feedback screen resets the current scenario back to `startNodeId`.
  - Users can explore different branches of the same scenario without losing their previous saved attempt.
  - Previous attempts appear in the Journal so users can compare how their replies evolved.

### 5. Progress Tracking (Offline-First)
- **Files:** `lib/models/practice_entry.dart`, `lib/services/local_storage_service.dart`, `lib/state/app_state.dart`, `lib/screens/progress_screen.dart`, `lib/screens/journal_screen.dart`
- **Persistence:** `shared_preferences` storing JSON-encoded `PracticeEntry` records and `SavedScript` notes locally.
- **Display:**
  - Total scenarios completed and category breakdown.
  - Recent confidence self-check trend (simple visual indicator, no harsh scores).
  - Gentle milestones (e.g., *First Practice*, *All 3 Categories Tried*, *5 Replays Completed*).

## Build Order (Simple Increments)

| Phase | Focus | Deliverable |
|---|---|---|
| **1. Skeleton & Theme** | `main.dart`, `app.dart`, `app_theme.dart` | Material 3 light/dark shell with 4-tab bottom nav (`Home`, `Practice`, `Journal`, `Progress`) |
| **2. Text-Based Flow First** | `scenario.dart`, `conversation_node.dart`, `seed_scenarios.dart`, `practice_hub_screen.dart`, `scenario_practice_screen.dart` | Working scenario list + clickable branching text conversation end-to-end |
| **3. Feedback & Replay** | `feedback_engine.dart`, `feedback_screen.dart`, `confidence_selector.dart` | Supportive summary screen after any branch + one-tap **Replay** |
| **4. Persistence & Journal** | `practice_entry.dart`, `local_storage_service.dart`, `app_state.dart`, `journal_screen.dart` | Save attempts and custom scripts locally with `shared_preferences` |
| **5. Progress & Settings** | `progress_screen.dart`, `settings_screen.dart` | Gentle progress summary, milestones, light/dark toggle, reset data |
| **6. Testing & Polish** | `test/` unit & widget tests | Verify branching navigation, feedback output, replay reset, and storage serialization |

## Verification Strategy
- Unit tests for `ConversationNode` traversal, `feedback_engine.dart`, and JSON serialization in `local_storage_service.dart`.
- Widget tests for scenario filtering, stepping through a branching conversation, and tapping **Replay**.
- Run `flutter analyze` (0 errors) and `flutter test` inside `Source-Code/` once the Flutter SDK is available on `PATH`.
