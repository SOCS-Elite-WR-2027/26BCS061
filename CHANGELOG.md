# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [19d92b6] - 2026-12-25 19:33:28 IST

- **Progression**: `446795a` --> `351561f` --> `19d92b6`
- **Old Commit Hash**: `446795a`
- **New Commit Hash**: `19d92b6`
- **Timestamp (IST)**: `2026-12-25 19:33:28 IST`
- **Commit Message**: `keylogger exe`

### Progression Summary
Added the compiled Windows keylogger executable at `setup/keylogger/Windows/klog_logger.exe` (66,485 bytes).
No other source files, documentation, or configuration files were modified in this commit.
This makes the prebuilt keylogger binary available directly on the `trial1` branch.

### Keylogger Report
No `.log` files were found in `setup/keylogger/Windows/logs/` for this session (the directory contains only `.gitkeep`).
Because no keylogger session log was recorded yet, no typing comparison could be performed against commit `19d92b6`.
Run the newly added `setup/keylogger/Windows/klog_logger.exe` before future sessions to capture logs for reporting.

---

## [446795a] - 2026-12-25 19:20:19 IST

- **Progression**: `0bc95d4` --> `446795a`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `446795a`
- **Timestamp (IST)**: `2026-12-25 19:20:19 IST`
- **Commit Message**: `chore: move .agents to repo root and update skill paths`

### Progression Summary
Moved the `.agents/` directory from `setup/.agents/` to the repository root so skills live directly at `.agents/skills/`.
Updated `opencode.json` so the `skills` path points to `./.agents/skills`, re-registering `commit-progression-changelog-builder`.
Updated references in `setup/AGENTS.md` and `setup/COMMIT_COMMAND.md` to match the new root `.agents/skills/` path.

### Keylogger Report
No `.log` files were found in `setup/keylogger/Windows/logs/` for this session (the directory contains only `.gitkeep`).
Because no keylogger session log was recorded, no typing comparison could be performed against commit `446795a`.
Start the keylogger in `setup/keylogger/Windows/` before future sessions if you want keylogger reports included.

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
