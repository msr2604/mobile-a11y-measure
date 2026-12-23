# How the checks work

Every check is one script. It changes a setting, opens a small test page or app, saves what it measured, and puts the setting back.

```mermaid
sequenceDiagram
    accTitle: One run of a check
    accDescr: The script sets a setting, reads it back, opens the test page or app, saves the report and a screenshot, then resets the device.
    participant S as checks/units/android.sh
    participant D as Emulator or Simulator
    participant P as Test page or app
    participant R as results/units/2026-12-18/
    S->>D: wait for boot, install the test app
    loop each setting
        S->>D: set it (font size, Display size, Dynamic Type…)
        S->>D: read it back, stop if it didn't apply
        S->>P: open fresh
        P-->>R: report what it measured
        S->>R: screenshot + what the OS says
    end
    S->>D: put settings back, remove the test app
```

## One way to run every check

```bash
checks/<check>/<platform>.sh <run-folder>          # units, fontscale, reflow, contrast, cases
checks/roles/<platform>.sh <run-folder> <app>      # roles: one app per run; add "state" to tick the checkbox
```

- `<run-folder>` is where results go. Use a new dated folder, like `results/units/2026-12-18`.
- **Android:** the script uses the one connected device. With more than one, set `ANDROID_SERIAL=emulator-5554`.
- **iOS:** the script uses the one booted Simulator. With more than one, set `IOS_DEVICE="iPhone 17"` (a name or UDID).
- Run a script with no arguments to see its usage (exit code 2). A failed measurement stops the run with a message (exit code 1).

## What each script promises

| Promise | How |
|---|---|
| 🔍 **Checks the setting took** | After changing a setting, the script reads it back. If it didn't stick, it stops. |
| 🧹 **Leaves the device as it found it** | An `EXIT` trap resets settings and removes the test app, even when the run fails. |
| 💾 **Never damages saved results** | A result file is written under a temporary name and renamed only when the whole run worked. |
| 🧾 **Says what it ran on** | Device, OS build, browser or screen-reader version and tool versions are saved inside the result file. |

## Where things are

| Path | What it is |
|---|---|
| `checks/<check>/` | One folder per check: a README, the scripts, and the test page or app |
| `checks/<check>/summarize.py` | Turns a run's raw files into the table the README quotes |
| `results/<check>/<date>/` | Raw results of one run: JSON lines, screenshots, summary. Folder names are UTC dates |
| `lib/common.sh` | `die`, `usage`, `json_row`, `start_server`, `wait_for_report` |
| `lib/android.sh` | `adb`, `dev`, `wait_boot`, `install_app`, `launch_and_read`, `max_density`, `reset_display` |
| `lib/ios.sh` | `ios_device`, `sim_lookup`, `phone_lookup` |
| `lib/build-apk.sh` | Builds a check's `android-app/` with plain SDK tools (no Gradle) |
| `tools/serve.py` | Serves the test pages and saves what they report |
| `tools/figures.py` | Draws `docs/images/*.svg` from the newest results |
| `tools/check_docs.py` | Checks that links work and that quoted speech matches the results |

## Three kinds of check

| Kind | Checks | How it measures | Raw result |
|---|---|---|---|
| 🌐 Web page | units, contrast | `page.html` in Chrome or Safari reports to `tools/serve.py` | `web-reports.jsonl` |
| 🤖 Small Android app | fontscale, reflow | the app logs one JSON line to logcat | `android-*.jsonl` |
| 🗣️ Screen reader | roles | TalkBack through [mweb-talkover](https://github.com/msr2604/mweb-talkover); VoiceOver through an Xcode UI test | `<app>-talkback.json`, `<app>-voiceover.json`; with `state`, also what the app exposes (`<app>-nodes-*.jsonl`, `<app>-events.txt`) |

## Add a check

1. Make `checks/<name>/` with a test page (`page.html`) or app (`android-app/`).
2. Copy the closest script, for example `checks/fontscale/android.sh` (app) or `checks/contrast/ios.sh` (page). Keep the four promises above.
3. Run it into `results/<name>/<date>/`.
4. Write `checks/<name>/README.md`: the question, how to run, the result, the limits. Keep it under 60 lines.
5. Run the same checks CI runs:

```bash
git ls-files '*.sh' | xargs shellcheck -x
python3 tools/figures.py && python3 tools/check_docs.py
```

CI also re-makes every summary and figure from the raw data and fails if any of them changes.
