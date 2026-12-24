# Keylogger (`setup/keylogger/`)

Windows-only keyboard-hook logger used by the repository commit workflow to supply the
**Keylogger Report** section of `CHANGELOG.md`. It is local-only: logs stay in
`setup/keylogger/Windows/logs/` and are gitignored (`*.log`; `.gitkeep` keeps the folder).

## Files

| Path | Purpose |
|---|---|
| `Windows/klog_main.cpp` | C++ source for the low-level Windows keyboard hook. |
| `Windows/build.ps1` | Compiles `klog_main.cpp` to `klog.exe` with MSVC (`cl.exe`), locating Visual Studio Build Tools via `vswhere.exe` when `cl.exe` is not on PATH. Prints clear guidance and exits 1 if no C++ toolchain is installed. |
| `Windows/run.ps1` | Starts `klog.exe` with its working directory set to `Windows/` so the relative `logs/` path resolves correctly. Supports `-Hidden` to hide the console window and refuses to start a duplicate instance. |
| `Windows/check.ps1` | Read-only status report: `BUILT`, `RUNNING`, `LOGGING`, plus the newest log file, bytes, and age. `-Start` launches the logger if it is not running. |
| `Windows/logs/` | Session logs named `YYYY-MM-DD__HH-MM-SS.log`. The newest `.log` supplies the changelog Keylogger Report. |
| `Windows/klog_logger.exe` | Legacy prebuilt binary carried in the template; the current scripts build and launch `klog.exe` instead. |

Generated `klog.exe`, `*.obj`, `*.pdb`, and `*.log` files are gitignored.

## Usage

```powershell
cd setup\keylogger\Windows
.\build.ps1      # compile klog.exe (needs "Desktop development with C++" workload)
.\run.ps1        # start logging in the background
.\check.ps1      # confirm BUILT / RUNNING / LOGGING
```

If Visual Studio Build Tools are not installed, `build.ps1` reports that plainly and the
Keylogger Report should state that no new log was recorded instead of fabricating content.
On non-Windows systems the keylogger is unsupported and the commit agent should say so.

## How the commit workflow uses it

The commit skill (`.agents/skills/commit-progression-changelog-builder/SKILL.md`) scans
`setup/keylogger/Windows/logs/` for the most recently modified `.log`, reconstructs the
keystrokes/context, and writes a 3–4 line report into the new `CHANGELOG.md` entry. Logs can
contain sensitive typed text: keep them local, never commit them, and avoid capturing
passwords or private messages while the logger is running.
