# 📐 Units check: CSS px vs dp and points

**Question:** the web measures in CSS pixels. Android uses dp and iOS uses points. How do they line up? And when someone changes Display size, Font size or Dynamic Type, what happens to a web page?

<p align="center"><img src="../../docs/images/units.svg" width="640" alt="Android Chrome at default, Font size 2.0 and largest Display size. The page is 411, 411 and 320 CSS px wide and the screen 411, 411 and 320 dp wide. 16px text stays 16 px, and a long paragraph keeps its height at Font size 2.0."></p>

## Run it

Needs a running Android emulator or a booted iOS Simulator. See [what you need](../../README.md#-what-you-need).

```bash
checks/units/android.sh results/units/$(date -u +%F)        # Chrome, 5 settings
checks/units/ios.sh     results/units/$(date -u +%F)        # Safari, 4 Dynamic Type sizes
python3 checks/units/summarize.py results/units/$(date -u +%F)
```

Each script opens [`page.html`](page.html) in the browser at every setting. The page measures itself (viewport, `devicePixelRatio`, font sizes, the height of a short line and of a long paragraph) and reports back. The script adds what the OS says and a screenshot. It prints `done <setting>` for each one.

> [!TIP]
> On a new emulator, open Chrome once by hand first. Its welcome screen blocks the page.

## Result

**Android**, Chrome 145 on an Android 17 emulator ([2026-12-18 run](../../results/units/2026-12-18/units-summary.csv)):

| Setting | Screen | Page | 1 CSS px = | `16px` text | Long `16px` paragraph |
|---|---|---|---|---|---|
| Default | 411 dp | 411 CSS px | 1 dp | 16 px | 168 px high |
| Font size 1.3 | 411 dp | 411 CSS px | 1 dp | 16 px | 168 px high |
| Font size 2.0 | 411 dp | 411 CSS px | 1 dp | **16 px** | **168 px high** |
| Largest Display size | **320 dp** | **320 CSS px** | 1 dp | 16 px | 224 px high (narrower page) |

**iOS**, Safari on an iPhone 17 Simulator, iOS 27.2 (same run):

| Dynamic Type | Page | `16px` text | Long `16px` paragraph | Text in the system font |
|---|---|---|---|---|
| xS | 402 CSS px | 16 px | 180 px high | 14 px |
| L (default) | 402 CSS px | 16 px | 180 px high | 17 px |
| xxxL | 402 CSS px | 16 px | 180 px high | 23 px |
| AX5 (largest) | 402 CSS px | 16 px | 180 px high | **53 px** |

| iOS xxxL | iOS AX5 |
|---|---|
| <img src="../../results/units/2026-12-18/ios-extra-extra-extra-large.png" width="160" alt="iOS Safari at Dynamic Type xxxL: system body text is 23 px"> | <img src="../../results/units/2026-12-18/ios-accessibility-extra-extra-extra-large.png" width="160" alt="iOS Safari at Dynamic Type AX5: system body text is 53 px"> |

- **1 dp = 1 CSS px** in Android Chrome, at every setting. The page sets its width to the device width and wasn't zoomed.
- **1 pt = 1 CSS px** in iOS Safari. A real iPhone 16e gave a 390 CSS px page, and Apple lists its screen as 390 pt wide ([data](../../results/units/2026-12-17/iphone-web-reports.jsonl)).
- **Display size changes the page width**, down to 320 CSS px.
- **Android's Font size did not reach web text in Chrome 145.** A short line and a long paragraph both stay the same size at 2.0. The page doesn't use `<meta name="text-scale">`, a newer way for a page to ask for the system text size.
- **Dynamic Type reached only text that uses Apple's text styles** (`font: -apple-system-body`). Text sized in px stays the same, short or long.

## Limits

- Chrome was a fresh install with its default settings. Chrome's own text scaling and zoom settings weren't changed.
- The first run (2026-12-06) used an earlier version of the scripts and an iPhone 18 Pro Simulator. It gave the same Android numbers and the same iOS text sizes; it has no long-paragraph measurement. Its quirks are in [NOTES.md](../../results/units/2026-12-06/NOTES.md).
- The real iPhone's model and iOS version were noted by hand. Its result file holds only what Safari reports.
- One emulator, one Simulator, one real iPhone. Sizes are logical units, not millimetres.
- The Simulator can't report points without an app, so 1 pt = 1 CSS px there rests on 1206 px ÷ 3 = 402.
- Not covered: other browsers, tablets.
- Real iPhone: serve on the Mac's Wi-Fi address (`BIND=<mac-ip> python3 lib/serve.py <file>.jsonl`), set the text size by hand and open `http://<mac-ip>:8791/units/page.html?label=<name>` in Safari.
