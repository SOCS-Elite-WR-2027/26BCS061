# Project template and scaffolding (`setup/`)

This folder holds the reusable project scaffolding, the Windows keylogger, and the commit
workflow instructions used by BoundaryBuddy. The application source lives in
`Source-Code/`.

## Folder contract

| Folder | Purpose |
|---|---|
| `Source-Code/` | The Flutter application. All `flutter` commands run from inside this folder. |
| `apk/` | Release APK instructions and the local generated copy `BoundaryBuddy.apk`. The published asset lives on the latest GitHub Release. |
| `assets/` | Screenshot guidelines and `assets/screenshots/` (currently only `.gitkeep`; no screenshots committed yet). |
| `setup/` | Template scaffolding: `AGENTS.md`, `COMMIT_COMMAND.md`, the keylogger, and this README. |
| `.agents/` | Root copy of the `commit-progression-changelog-builder` skill (`SKILL.md` + `scripts/update_changelog.py`). |
| `.github/workflows/` | `build-apk.yml`: CI that builds and publishes the release APK. |

## Agent and commit workflow

The repository root `opencode.json` wires the commit workflow:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "skills": ["./.agents/skills"],
  "instructions": ["setup/AGENTS.md"],
  "commands": {
    "commit": {
      "description": "Commit staged files with the progression CHANGELOG workflow and push to origin",
      "template": "{file:setup/COMMIT_COMMAND.md}"
    }
  }
}
```

Per checkpoint, two commits are created and pushed to `origin`:

1. **Primary commit** with the user's chosen message containing the staged changes.
2. **Changelog commit** `docs(changelog): record progression for <short-hash>` that prepends a
   Progression Summary and Keylogger Report to `CHANGELOG.md`.

The skill lives at `.agents/skills/commit-progression-changelog-builder/SKILL.md`. Its
helper script (run from the repository root with Python) is:

```powershell
python .agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py `
  --changelog CHANGELOG.md --from-git `
  --keylog-dir setup/keylogger/Windows/logs `
  --summary "<3-4 line summary>" `
  --keylog-comparison "<3-4 line keylogger report>" `
  --auto-commit --auto-push
```

The helper requires Python; when Python is unavailable, update `CHANGELOG.md` manually in
the same format and create the second commit separately.

## The Windows keylogger

`setup/keylogger/Windows/klog_main.cpp` is a low-level Windows keyboard hook. The scripts in
`setup/keylogger/Windows/` build and manage it:

```powershell
cd setup\keylogger\Windows
.\build.ps1     # compiles klog.exe with MSVC cl.exe (Visual Studio Build Tools, C++ workload)
.\run.ps1       # starts klog.exe in the background with the correct working directory
.\check.ps1     # read-only status: BUILT / RUNNING / LOGGING + newest log file
```

Logs are written to `setup/keylogger/Windows/logs/YYYY-MM-DD__HH-MM-SS.log`. The commit agent
reads the newest `.log` for the Keylogger Report. `*.log` is gitignored while `logs/.gitkeep`
keeps the directory present. The generated `klog.exe`/object files are also gitignored. If
`cl.exe` is unavailable, `build.ps1` says so plainly and no log is produced for that
session; do not invent keylogger content.

## Other notes

- `PROMPT.md` at the repository root contains the original five-step build prompt used to
  scaffold projects from this template.
- Never commit secrets, `android/local.properties`, build output (`build/`, `.dart_tool/`),
  or session logs.
- `opencode.json` at the repository root is the single root configuration; do not duplicate
  the skill into `setup/.agents/`.
