# Font-scale check: how big does sp text really get?

**Question:** at each Android *Font size* step, what size in dp does sp text get?

<p align="center"><img src="../../docs/images/fontscale.svg" width="600" alt="Line chart: at font scale 2.0, 12 sp text grows to 200% but 57 sp text only to 109%"></p>

| File | What it does |
|---|---|
| `android-app/` | One screen of text at 12–57 sp; logs `TextView.getTextSize()` in dp (after font scaling, not a measured glyph height) |
| `build.sh` | Builds `build/fontscale.apk` (no Gradle) |
| `android.sh` | Opens the app at each step 0.85 → 2.0, saves `<run>/android-fontscale.jsonl`, resets font scale |

```bash
checks/fontscale/build.sh
checks/fontscale/android.sh results/fontscale/<date>
```

**Result:** since Android 14, scales above 1.0 are non-linear: big text grows less than small text. The values match the AOSP tables (`FontScaleConverterFactory`). Raw: [`results/fontscale/`](../../results/fontscale/).

**Scope:** Android emulator, Views (`TextView`) only. Jetpack Compose has used the same tables since Compose UI 1.6.0 but wasn't run here. iOS Dynamic Type sizes are published by Apple and aren't measured here.
