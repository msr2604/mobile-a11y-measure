# 🔠 Font-scale check: how big does text really get?

**Question:** when someone raises the text size setting, how big does an app's text become? On Android that is *Font size* and text set in sp. On iPhone it is *Larger Text* and the built-in text styles.

<p align="center"><img src="../../docs/images/fontscale.svg" width="600" alt="Line chart: at font scale 2.0, 12 sp text grows to 200% of its size but 57 sp text only to 109%"></p>

## Run it

Needs a running Android emulator or a booted iOS Simulator. See [what you need](../../README.md#-what-you-need).

```bash
checks/fontscale/android.sh results/fontscale/$(date -u +%F)
checks/fontscale/ios.sh     results/fontscale/$(date -u +%F)
```

The Android script builds a small app with text at 12 to 57 sp, opens it at each of the seven Font size steps, and saves the size Android gives each line. The iOS script asks iOS for the size of each text style at all 12 settings; it changes no setting. One line is printed per Android step:

```text
2.0 -> {"fontScale":2.0,"density":2.625,"sdk":37,"sizes":[{"sp":12.0,"dp":24.0}, …
```

## Result: Android

Small text doubles. Big text barely grows. ([raw data](../../results/fontscale/2026-12-18/android-fontscale.jsonl))

| Font size setting | 12 sp | 16 sp | 28 sp | 57 sp |
|---|---|---|---|---|
| 1.0 (default) | 12 dp | 16 dp | 28 dp | 57 dp |
| 1.3 | 15.6 dp | 20.2 dp | 28.8 dp | 57 dp |
| 2.0 (largest) | **24 dp** | **28 dp** | 37.3 dp | **61.9 dp** |

At the largest setting, 12 sp text doubled, 16 sp reached 175% and 57 sp 109%. Android has scaled large text less since version 14 ([Android 14: non-linear font scaling](https://developer.android.com/about/versions/14/features#non-linear-font-scaling)). W3C's guidance for software expects this: it notes that text which is already large may not grow to 200% ([WCAG2ICT, 1.4.4](https://www.w3.org/TR/wcag2ict-22/)).

## Result: iPhone ([raw data](../../results/fontscale/2026-12-23/ios-textsizes.jsonl))

The size of iOS's built-in text styles, in pt:

| Text style | Default | Slider at the end, Larger Accessibility Sizes off | Slider at the end, Larger Accessibility Sizes on |
|---|---|---|---|
| Caption 2 | 11 | 17 (155%) | 40 (364%) |
| Body | 17 | **23 (135%)** | **53 (312%)** |
| Title 1 | 28 | 34 (121%) | 58 (207%) |
| Large title | 34 | 40 (118%) | 60 (176%) |

Dragging the slider to the end doesn't give the largest text. The switch above it has to be on too. Apple publishes these sizes in its [typography guidelines](https://developer.apple.com/design/human-interface-guidelines/typography); the ones measured here match.

<p align="center"><img src="../../results/fontscale/2026-12-23/ios-slider-end-switch-off.png" width="200" alt="iPhone Larger Text screen, slider at the end and the switch off: the text is slightly larger than normal"> &nbsp; <img src="../../results/fontscale/2026-12-23/ios-slider-end-switch-on.png" width="200" alt="The same screen with the switch on and the slider at the end: the text is more than twice as large"></p>

## Limits

- iPhone: one iOS 27.2 Simulator. The sizes are the ones iOS gives an app that uses its text styles. The two screenshots were taken by hand.
- One Android 17 emulator, the old Views toolkit (`TextView`). Compose uses the same scaling since Compose UI 1.6 but wasn't run here.
- The number is the font size Android sets (`TextView.getTextSize()`), not the measured height of the letters.
- The run on 2026-12-07 gave exactly the same values.
