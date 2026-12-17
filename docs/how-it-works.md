# How the checks work

## One run, step by step

```mermaid
sequenceDiagram
    participant S as checks/X/*.sh
    participant D as Emulator / Simulator
    participant P as Test page or app
    participant R as results/X/date
    S->>D: wait for boot, install app
    loop each setting
        S->>D: set it (wm density, font_scale, content_size…)
        S->>D: read it back, stop if it didn't apply
        S->>P: open fresh
        P-->>R: JSON report (via serve.py or logcat)
        S->>R: screenshot + what the OS says
    end
    S->>D: reset settings (EXIT trap, also on failure)
```

## Kinds of check

| Kind | Checks | Measures with | Reads results from |
|---|---|---|---|
| 🌐 Web page | units, contrast | `page.html` in Chrome / Safari | `tools/serve.py` → `*.jsonl` |
| 🤖 Android app | fontscale, reflow, roles | tiny Java app, built by `lib/build-apk.sh` | logcat JSON line |
| 🗣️ Screen reader | roles | TalkBack via [talkover](https://github.com/msr2604/mweb-talkover), VoiceOver via an Xcode UI test | speech → `*.json` |

## Shared helpers

| File | Gives you |
|---|---|
| `lib/common.sh` | `die`, `json_row k v…` (one JSON line), `wait_for_report`, `lines` |
| `lib/android.sh` | `adb` / `dev` (honour `ADB`, `ANDROID_SERIAL`), `wait_boot`, `launch_and_read PKG TAG`, `max_density` |
| `lib/ios.sh` | `sim_lookup NAME-or-UDID` → `UDID TYPE RUNTIME`, fails loudly |
| `lib/build-apk.sh` | `lib/build-apk.sh <check-folder> <name>`: aapt2 + javac + d8, stable debug key |
| `lib/talkover.mjs` | `talkback()`, `launch()`, `adb()` on the same emulator |
| `tools/serve.py` | serves `checks/`, appends each POST to a `.jsonl` |
| `tools/contrast.py` | WCAG ratios from a contrast run (rgba blended first) |
| `tools/figures.py` | redraws `docs/images/*.svg` from `results/` |

## Rules every check follows

- **Run:** `checks/<check>/<platform>.sh <run-folder> [options]`; usage errors exit 2, failed measurements exit 1, messages go to stderr.
- **Device:** `ANDROID_SERIAL` for Android; simulator name or UDID as an argument for iOS.
- **Verify, then measure:** every setting is read back before anything is recorded.
- **Reset:** an `EXIT` trap puts every setting back.
- **Data:** one JSON object per line (`.jsonl`), plus PNGs. Raw logs keep retries; summaries pick the last good report.
- **Docs:** the check README says Question, how to run, Result, Scope, in under 60 lines.

CI re-checks all of this: shellcheck, `node --check`, Python 3.9 and 3.13, every result file parses, summaries/contrast/figures rebuild unchanged, every relative link resolves.
