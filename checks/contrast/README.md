# Contrast check: iOS system colors

**Question:** do the iOS default colors pass WCAG contrast on white?

<p align="center"><img src="../../docs/images/contrast.svg" width="600" alt="Bar chart: on white, blue 3.52, red 3.57, gray 3.26, secondary label 3.44, placeholder 1.73; with Increase Contrast most reach about 4.5"></p>

`page.html` reads the colors through WebKit's `-apple-system-*` CSS keywords in Safari and posts them to `tools/serve.py`. Run it once per mode, with labels `ios-light`, `ios-dark`, `ios-light-ic`, `ios-dark-ic` (ic = Increase Contrast):

```bash
python3 tools/serve.py results/contrast/<date>/ios-web-reports.jsonl 8791
xcrun simctl ui <sim> appearance light          # or dark
xcrun simctl ui <sim> increase_contrast enabled # or disabled
xcrun simctl openurl <sim> "http://localhost:8791/contrast/page.html?label=ios-light-ic"
python3 tools/contrast.py > results/contrast/<date>/ios-contrast.md
```

`tools/contrast.py` blends translucent colors (`rgba`) onto the background before computing the ratio.

## Result (iOS 27.2 Simulator, iPhone 18 Pro, 2026-12-07)

- On white: **blue 3.52, red 3.57, gray 3.26, secondaryLabel 3.44, placeholderText 1.73** (text needs 4.5).
- With Increase Contrast, most colors reach about 4.5; placeholder text is 4.46, blue 3.85 on the grouped background (#EBEBF0).
- Safari's real form `::placeholder` is rgb(169, 169, 169) in every mode: 2.35 on white.
- Every color in all four modes: [`ios-contrast.md`](../../results/contrast/2026-12-07/ios-contrast.md).

**Scope:** WebKit's colors, checked by eye against Apple's HIG tables (they matched); native `UIColor` wasn't read. No CSS keyword for mint, cyan, link, control-accent.
