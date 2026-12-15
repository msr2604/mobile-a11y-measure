# Font-scale check: how big does sp text really get?

**Question:** at each Android *Font size* step, what size (in dp) does text set in sp actually render at?

| File | What it does |
|---|---|
| `android-app/` | One-screen app. Shows text at 12, 14, 16, 22, 28, 36 and 57 sp and logs the size Android gives each one in dp (`TextView.getTextSize()`, after font scaling; not a measured glyph height). |
| `build.sh` | Builds the APK with plain SDK tools (no Gradle). Output: `build/fontscale.apk`. |
| `android.sh` | Installs the app, opens it at each Settings step (0.85 to 2.0) and saves the log lines to `<run>/android-fontscale.jsonl`. Resets font scale when done. |

```bash
checks/fontscale/build.sh
```

```bash
checks/fontscale/android.sh results/fontscale/<run>
```

**Reading the numbers:** `dp` = `TextView.getTextSize()` ÷ display density. Since Android 14, font scales above 1.0 are non-linear, so large text grows less than small text.

**Scope:** Android emulator, Views (`TextView`) only. The logged values match the AOSP lookup tables (`FontScaleConverterFactory`). Jetpack Compose has used the same tables since Compose UI 1.6.0 (release notes 1.6.0-alpha06); Compose was not run here. iOS Dynamic Type sizes are published by Apple and aren't measured here.
