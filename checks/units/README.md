# Units check: CSS px vs dp and points

**Question:** on a phone, how big is one CSS pixel compared with Android's dp and iOS's points? What happens to web text and viewport width when the user changes Display size, font size or Dynamic Type?

## Files

| File | What it does |
|---|---|
| `page.html` | Test page. Measures `devicePixelRatio`, viewport width, a 100 px box and font sizes, then sends them to the local server. |
| `android.sh` | Opens the page in Chrome under 5 settings (font scale 1.0 / 1.3 / 2.0, Display size default / largest). Saves screenshots and the OS density and screen size. |
| `ios.sh` | Opens the page in Safari at 4 Dynamic Type sizes (xS, L, xxxL, AX5). Saves screenshots, the device type and the screen size. |

Shared helpers are in [`tools/`](../../tools/).

## Steps

You need the Android SDK with an emulator that has Chrome, and/or Xcode with an iOS Simulator. Python 3 with no extra packages.

1. Start the Android emulator and/or boot an iOS Simulator.
2. Start the server. It writes reports to the run folder:

   ```bash
   python3 tools/serve.py results/units/<run>/web-reports.jsonl 8791
   ```

3. Run one or both scripts:

   ```bash
   checks/units/android.sh results/units/<run> 8791
   ```

   ```bash
   checks/units/ios.sh "<simulator name>" results/units/<run> 8791
   ```

4. Build the table:

   ```bash
   python3 tools/summarize.py results/units/<run>
   ```

Both scripts put the settings back to default when they finish, even if they fail. With more than one Android device connected, set `ANDROID_SERIAL` first.

## How to read the numbers

- **Android:** `css_px_per_dp` = `devicePixelRatio` ÷ OS density. `1.0` means 1 CSS px = 1 dp.
- **Android "largest Display size":** the script sets the same density the Settings screen offers as its largest step. That step keeps the narrowest screen edge at 320 dp. It's applied with `adb shell wm density`, not by tapping through Settings.
- **iOS:** the simulator can't report its point size without an app. The check shows `devicePixelRatio` 3 and a CSS width of 402 = 1206 screen px ÷ 3. Apple draws this iPhone at @3x, so 1 CSS px = 1 point. Confirming the scale from inside a native app is a planned next step.

## Notes and known issues

- **Duplicate reports.** The raw log `web-reports.jsonl` keeps everything, including retries. The summary uses the last report per setting that has a real viewport.
- **First run (2026-12-06):**
  - It used fixed waits. On iOS a few pages loaded late, so two screenshots (xS, L) were blank and were not kept.
  - The L value comes from one manual re-run, labelled `ios-large-solo` in the log.
  - `ios-native.jsonl` for that run was written afterwards from the simulator's device info and screenshot size.
- **Since the first run,** the scripts:
  - wait for a *new* report from the page before taking the screenshot, and retry once;
  - check that the setting really applied (`settings get`, `wm density`, `simctl ui content_size`) before measuring;
  - start a fresh native log each run, so reruns don't add duplicate rows.
- **The committed 2026-12-06 data came from the older script** (its `android-native.jsonl` has extra `density` and `widthDp` fields). The newer version hasn't been rerun on devices yet.
- **Stale reads:** the first iOS AX5 report shows body 17 px, sent before Dynamic Type applied; the summary uses the last report (53 px).
- **Not covered:** Chrome's own "Text scaling" setting, iOS Display Zoom (can't be set from `simctl`), other screen sizes, tablets.
- **Scope:** emulator and simulator only. Logical units (CSS px, dp, pt), not physical millimetres. These are measurements, not conformance advice.
