# mobile-a11y-measure

Repeatable measurements of how Android and iOS units relate to web units, for applying WCAG 2.2 to mobile apps.

## Check 1: CSS px vs dp / pt

A test page (`web/units.html`) reports `devicePixelRatio`, viewport width and font sizes to a local server. Scripts open it in the platform browser under different system settings, and record the native density and width next to it.

### Run

```bash
python3 scripts/serve.py 8791                 # terminal 1
scripts/android-units.sh 8791                 # Android emulator running
scripts/ios-units.sh <simulator name> 8791    # iOS Simulator
```

Output: `results/web-reports.jsonl` (page side), `results/android-native.jsonl` (native side), screenshots, and `results/units-summary.csv`.

### Results (2026-12-06)

| Platform | Setting | Native | CSS | Ratio |
|---|---|---|---|---|
| Android 37 emulator, Chrome 145 | default | density 2.625, 411.4 dp wide | DPR 2.625, 411 px wide | 1 CSS px = 1 dp |
| same | Display size max (density 3.375) | 320 dp wide | DPR 3.375, 320 px wide | 1 CSS px = 1 dp |
| iOS 27.2 simulator (iPhone 18 Pro), Safari | any Dynamic Type | 3x, 402 pt wide (1206 px) | DPR 3, 402 px wide | 1 CSS px = 1 pt |

- In both browsers `devicePixelRatio` equals the native scale factor, so 1 CSS px = 1 dp (Android) and 1 CSS px = 1 pt (iOS) on the same device.
- Android's largest Display size gives exactly 320 dp = 320 CSS px wide on this 1080 px screen (WCAG 1.4.10 reflow width). Android caps Display size so the smallest width stays ≥ 320 dp, so this should hold on other phones. Not yet checked on other screen sizes.
- Android font scale (1.3, 2.0) did not change page text in Chrome (16 px stayed 16 px, same rendered height). Chrome's own text-scaling setting was left at its default and not checked.
- iOS Safari: `16px` text ignores Dynamic Type; `font: -apple-system-body` follows it (14 / 17 / 23 / 53 px at xS / L / xxxL / AX5).

### Limits

- Emulator and simulator only. Physical size (mm) isn't measured: these are logical units.
- One Android screen size and one iPhone model.
- iOS Display Zoom can't be set from `simctl`, so it isn't covered.
- The iOS script is timing-sensitive: Safari sometimes isn't ready after a restart, so a step can miss its report or screenshot. `web-reports.jsonl` is the raw log, retries included (the L value comes from a single re-run labelled `ios-large-solo`); `units-summary.csv` holds the checked values.
