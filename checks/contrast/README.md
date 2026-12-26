# 🎨 Contrast check: iOS system colors

**Question:** do the colors iOS gives apps by default have enough contrast for text on white?

<p align="center"><img src="../../docs/images/contrast.svg" width="620" alt="Bar chart of contrast on white: blue 3.52, red 3.57, green 2.22, orange 2.31, gray 3.26, secondary label 3.44, placeholder text 1.73. With Increase Contrast on, all but placeholder text reach 4.5."></p>

## Run it

Needs a booted iOS Simulator. See [what you need](../../README.md#-what-you-need).

```bash
checks/contrast/ios.sh results/contrast/$(date -u +%F)
python3 checks/contrast/summarize.py results/contrast/$(date -u +%F)
```

The script opens [`page.html`](page.html) in Safari in four modes: light and dark, each with and without Increase Contrast. The page reads the system colors through WebKit's `-apple-system-*` CSS keywords and reports them. `summarize.py` turns them into WCAG contrast ratios, blending see-through colors onto the background first. The script prints `done ios-light` and so on.

## Result

iPhone 17 Simulator, iOS 27.2. Normal-size text needs 4.5 to 1; large text needs 3 to 1.

| On white | Default | Increase Contrast |
|---|---|---|
| Blue (the default tint) | **3.52** | 4.57 |
| Red | **3.57** | 4.56 |
| Gray | **3.26** | 5.23 |
| Secondary label | **3.44** | 5.97 |
| Placeholder text | **1.73** | 4.46 |

- By default, none of these five pass for normal-size text. With Increase Contrast on, all but placeholder text do.
- Some system colors do pass by default. Indigo is 5.09 on white.
- Safari's own form placeholder is rgb(169, 169, 169) in every mode: 2.35 on white.
- Every color in all four modes: [`contrast.md`](../../results/contrast/2026-12-18/contrast.md). The 2026-12-07 run gave the same numbers.

## Limits

- One Simulator, one iOS version. Apple changes these colors between versions.
- The colors are the values WebKit reports for its system color keywords, not pixels sampled from a screenshot. Native `UIColor` wasn't read; by eye they matched Apple's published tables.
- WebKit has no keyword for mint, cyan, link or control accent.
