# 🔠 Font-scale check: how big does sp text really get?

**Question:** when someone raises Android's *Font size* setting, how big does text set in sp become?

<p align="center"><img src="../../docs/images/fontscale.svg" width="600" alt="Line chart: at font scale 2.0, 12 sp text grows to 200% of its size but 57 sp text only to 109%"></p>

## Run it

Needs a running Android emulator. See [what you need](../../README.md#-what-you-need).

```bash
checks/fontscale/android.sh results/fontscale/$(date -u +%F)
```

It builds a small app with text at 12 to 57 sp, opens it at each of the seven Font size steps, and saves the size Android gives each line. One line is printed per step:

```text
2.0 -> {"fontScale":2.0,"density":2.625,"sdk":37,"sizes":[{"sp":12.0,"dp":24.0}, …
```

## Result

Small text doubles. Big text barely grows. ([raw data](../../results/fontscale/2026-12-18/android-fontscale.jsonl))

| Font size setting | 12 sp | 16 sp | 28 sp | 57 sp |
|---|---|---|---|---|
| 1.0 (default) | 12 dp | 16 dp | 28 dp | 57 dp |
| 1.3 | 15.6 dp | 20.2 dp | 28.8 dp | 57 dp |
| 2.0 (largest) | **24 dp** | **28 dp** | 37.3 dp | **61.9 dp** |

So "200% font size" is only true for the smallest text. Android has scaled this way since version 14.

## Limits

- One Android 17 emulator, the old Views toolkit (`TextView`). Compose uses the same scaling since Compose UI 1.6 but wasn't run here.
- The number is the font size Android sets (`TextView.getTextSize()`), not the measured height of the letters.
- The run on 2026-12-07 gave exactly the same values.
