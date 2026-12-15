# Contrast check (iOS system colors)

`page.html` reads the iOS system colors through WebKit's `-apple-system-*` CSS
keywords and sends them to `tools/serve.py`. Load it in Safari on an iOS Simulator.

```bash
python3 tools/serve.py results/contrast/<date>/ios-web-reports.jsonl 8791
xcrun simctl ui <sim> appearance light|dark
xcrun simctl ui <sim> increase_contrast enabled|disabled
xcrun simctl openurl <sim> "http://localhost:8791/contrast/page.html?label=ios-light"
```

Translucent label colors (secondary, tertiary, placeholder) come back as `rgba()`.
Blend them onto the background before computing WCAG contrast.

## Result (iOS 27.2 Simulator, iPhone 18 Pro, 2026-12-07)

- These are WebKit's `-apple-system-*` colors, read in Safari. They were compared by eye
  with the Apple HIG color tables (no reference file is committed) and matched in all four
  modes. Native `UIColor` values were not read.
- No CSS keyword: mint, cyan, link, control-accent.
- WCAG contrast in light mode on white:

| Color | Contrast |
|---|---|
| Blue | 3.52 |
| Red | 3.57 |
| Gray | 3.26 |
| secondaryLabel | 3.44 |
| placeholderText | 1.73 |

- Safari's real form `::placeholder` is a different color: rgb(169, 169, 169) in every mode,
  2.35 on white (`placeholderColor` in the raw data).
- With Increase Contrast on, placeholder text is 4.46 on white, and blue drops to
  3.85 on the grouped background (#EBEBF0).
