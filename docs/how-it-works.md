# How the checks work

Every check has one script per platform. It installs a small test page or app, changes a setting or walks the screen with the screen reader, saves what was reported, and puts display settings back to defaults. The diagram shows a check that changes settings.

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
    S->>D: reset settings to defaults, remove the test app
```

## One way to run every check

```bash
checks/<check>/<platform>.sh <run-folder>          # units, fontscale, reflow, contrast, cases, boxes
checks/roles/<platform>.sh <run-folder> <app>      # roles: one app per run; add "state" to tick the checkbox
checks/roles/ios-system.sh <run-folder> <name> <bundle-id> ["Label|Label"]   # roles: an app already on the Simulator
python3 checks/<check>/summarize.py <run-folder>   # make the summary table from the raw files
```

- `<run-folder>` is where results go. Use a new dated folder, like `results/units/2026-12-18`.
- **Android:** the script uses the one connected device. With more than one, set `ANDROID_SERIAL=emulator-5554`.
- **iOS:** the script uses the one booted Simulator. With more than one, set `IOS_DEVICE="iPhone 17"` (a name or UDID).
- Run a script with no arguments to see its usage (exit code 2). A failed measurement stops the run with a message (exit code 1).
- The boxes check needs a real phone, so it always wants `ANDROID_SERIAL` or `IOS_DEVICE`.

## What each script promises

| Promise | How |
|---|---|
| **Checks the setting took** | After changing a setting, the script reads it back. If it didn't stick, it stops. |
| **Cleans up the device** | An `EXIT` trap puts display settings back to **defaults** and removes the test app, even when the run fails. It does not remember your own settings: if you use large text or dark mode, set them again. |
| **Shows which runs worked** | The device file (next row) is written last, so a folder with no device file is a failed run: delete it and run again. Some scripts save files along the way, so always use a new folder. The roles check puts several apps in one folder: if one app fails, run that app again. |
| **Says what it ran on** | Device, OS, and browser or screen-reader version are saved next to the results, in `android-device.json`, `ios-device.json` or `iphone-device.json`, once the run has worked. |
| **Fails instead of guessing** | A screen-reader walk that stops before the last control is an error, not a shorter result. |

## Where things are

```text
lib/       shared helpers: no check reaches into another check
checks/    one folder per check: README, scripts, test page or app, summarize.py
results/   what the scripts saved: results/<check>/<date>/
tools/     work on saved results only: figures, doc and result checks
docs/      this page, the name, role, state and value pages, related work, and the images
```

| Path | What it is |
|---|---|
| `lib/common.sh` | `die`, `usage`, `json_row`, `save_device`, `start_server`, `wait_for_report` |
| `lib/android.sh` | `adb`, `dev`, `wait_boot`, `wake`, `is_emulator`, `install_app`, `launch_and_read`, `save_android_device`, `pkg_version`, `nodes`, `require_talkover`, `reset_display` |
| `lib/ios.sh` | `ios_device`, `sim_lookup`, `phone_lookup`, `save_ios_device`, `ios_uninstall`, `xcode_test` |
| `lib/talkback.mjs` | The one place that talks to [mweb-talkover](https://github.com/msr2604/mweb-talkover). `openTalkBack` walks by gestures on an emulator; `openTalkBackByFocus` walks without gestures on any device |
| `lib/android-nodes/` | Reads what every control on screen exposes, from outside the app |
| `lib/build-apk.sh` | Builds a check's `android-app/` with plain SDK tools (no Gradle) |
| `lib/serve.py` | Serves the test pages and saves what they report |
| `checks/<check>/summarize.py` | Turns a run's raw files into the table the README quotes. Reads files only; no device |
| `tools/test.sh` | Everything CI checks, in one command |
| `tools/rebuild.sh` | Makes every summary and figure again, and fails if one changes |
| `tools/figures.py` | Draws `docs/images/*.svg` from the newest results |
| `tools/check_results.py` | Checks that result folders keep [the rules](../results/README.md) |
| `tools/check_docs.py` | Checks that links work and that quoted speech matches the results |

## Kinds of check

| Kind | Checks | How it measures | Raw result |
|---|---|---|---|
| Web page | units, contrast | `page.html` in Chrome or Safari reports to `lib/serve.py` | `web-reports.jsonl` |
| Small app | fontscale, reflow | the app reports the sizes it measured, one JSON line each | `android-*.jsonl`, `ios-textsizes.jsonl` |
| Screenshot of a real phone | boxes | an app draws boxes natively and in a web view; the script counts their pixels in a screenshot | `<setting>-*.json`, `<setting>-*.png` |
| Screen reader | roles, cases | TalkBack through [mweb-talkover](https://github.com/msr2604/mweb-talkover), by gestures on an emulator or by moving the focus through the accessibility API on a phone; VoiceOver through an Xcode UI test | `<app>-talkback.json`, `<app>-voiceover.json`, `android-talkback-focus.json`; also what the app exposes (`*-nodes-*.jsonl`, `*-events.txt`) |

## Add a check

1. Make `checks/<name>/` with a test page (`page.html`) or app (`android-app/`).
2. Copy the closest script, for example `checks/fontscale/android.sh` (app) or `checks/contrast/ios.sh` (page). Keep the promises above.
3. Run it into `results/<name>/<date>/`.
4. Write `checks/<name>/README.md`: the question, how to run, the result, the limits. Keep it short.
5. Run the same checks CI runs. They need no phone or emulator:

```bash
tools/test.sh
```

It lints the scripts, checks the result folders, makes every summary and figure again from the raw data and fails if one changes, and checks the docs.
