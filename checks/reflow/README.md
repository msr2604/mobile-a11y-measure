# ↔️ Reflow check: how small can the screen get?

**Question:** WCAG's reflow rule (1.4.10) is tested at 320 CSS px wide for content that scrolls up and down, and at 256 CSS px high for content that scrolls sideways. Can a phone really end up that small? (1 dp = 1 CSS px, see [units](../units/).)

<p align="center"><img src="../../results/reflow/2026-12-18/android-reflow-largest-portrait.png" width="150" alt="Test app at the largest Display size in portrait: the usable space is 320 by 663 dp"> &nbsp; <img src="../../results/reflow/2026-12-18/android-reflow-largest-landscape.png" width="330" alt="Test app at the largest Display size in landscape: the usable space is 711 by 272 dp"></p>

## Run it

Needs a running Android emulator. See [what you need](../../README.md#-what-you-need).

```bash
checks/reflow/android.sh results/reflow/$(date -u +%F)
```

It builds a small app that outlines the space it gets inside the system bars. The script opens it at the default and the largest Display size, upright and sideways, and saves a screenshot each time. One line is printed per setting:

```text
largest landscape -> {"orientation":"landscape","densityDpi":540, … "usableWidthDp":711.1,"usableHeightDp":272.0,"sdk":37}
```

## Result: Android ([raw data](../../results/reflow/2026-12-18/android-reflow.jsonl))

Android 17 emulator, 1080 × 2400 px, gesture navigation. Usable space in dp:

| Display size | Portrait | Landscape |
|---|---|---|
| Default | 411 × 866 | 914 × 363 |
| Largest | **320** × 663 | 711 × **272** |

At the largest Display size the screen is exactly 320 dp wide. Sideways, an app gets 272 dp of height: the 320 dp screen minus a 24 dp status bar and a 24 dp gesture bar.

## Result: iPhone ([raw data](../../results/reflow/2026-12-17/iphone-zoom-reports.jsonl))

Real iPhone 16e, iOS 27.2.1, Safari. Page size in CSS px:

| Display Zoom | Portrait | Landscape |
|---|---|---|
| Standard | 390 × 699 | 750 × 280 |
| Larger Text | **320** × 502 | 615 × **256** |

With Display Zoom set to Larger Text, Safari gives a page exactly 320 px wide upright and 256 px high sideways.

## Limits

- One emulator and one iPhone. Other phones have other Display size steps and screen sizes.
- The iPhone's model and iOS version were noted by hand. Its result file holds only what Safari reports.
- This is not WCAG's 400% zoom test. It shows that the 320 and 256 px sizes do happen on phones at the largest display settings.
- Android: space inside the system bars. An app's own toolbar takes more. An earlier run (2026-12-07) reported no bottom bar and so 296 dp sideways.
- iPhone: Safari's page with Safari's bars showing, not a native app. Display Zoom and rotation were set by hand, and each reading is the [units](../units/) page. At Larger Text, Safari's default body text was 19 px instead of 17.
- The script turns the screen with `adb emu rotate`, which only works on an emulator.
