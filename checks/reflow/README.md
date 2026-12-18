# Reflow check

**Question:** at the largest Display size, does an Android app get the 320 CSS px width and 256 CSS px height that WCAG 1.4.10 uses? (1 dp = 1 CSS px, see [units](../units/).)

The test app is edge-to-edge (targetSdk 36). It logs one `RFCHECK` JSON line: screen and window size, system bar and cutout insets, usable width and height in dp.

```bash
checks/reflow/build.sh
checks/reflow/android.sh results/reflow/<date>
```

The script works out the largest Display size density itself (smallest width 320 dp), rotates with `adb emu rotate` (emulator only), and resets density and rotation on exit.

## Result (API 37 emulator, 1080 × 2400 px, 420 dpi, gesture nav)

| Display size | Portrait (dp) | Landscape (dp) |
|---|---|---|
| Default | 411.4 × 890.3 | 914.3 × 387.4 |
| Largest (540 dpi) | **320** × 687.1 | 711.1 × **296.0** |

| Largest, portrait | Largest, landscape |
|---|---|
| <img src="../../results/reflow/2026-12-07/android-reflow-largest-portrait.png" width="160" alt="Reflow app at largest Display size in portrait"> | <img src="../../results/reflow/2026-12-07/android-reflow-largest-landscape.png" width="320" alt="Reflow app at largest Display size in landscape"> |

- "Usable" means inside the system bars. The only inset is the 24 dp status bar (no bottom bar with gesture navigation). An app's own toolbar takes space from this.
## Result (real iPhone 16e, iOS 27.2.1, Safari)

| Display Zoom | Screen (pt) | Portrait (CSS px) | Landscape (CSS px) |
|---|---|---|---|
| Standard | 390 × 844 | 390 × 699 | 750 × 280 |
| Larger Text | 320 × 693 | **320** × 502 | 615 × **256** |

- Larger Text Display Zoom gives Safari exactly WCAG's 320 px width in portrait and 256 px height in landscape, with Safari's own bars on screen.
- Landscape is narrower than the screen because Safari keeps the notch sides out of the page.
- Data: [`iphone-zoom-reports.jsonl`](../../results/reflow/2026-12-17/iphone-zoom-reports.jsonl). Display Zoom and rotation were changed by hand; each reading is `units/page.html` opened with `devicectl` (see [units](../units/)).

- iOS baseline (`ios-web-reports.jsonl`): Safari viewport 402 × 714 CSS px on an iPhone 18 Pro Simulator at default Display Zoom. It was taken by opening `units/page.html?label=ios-zoom-default` by hand with `tools/serve.py` running.

**Scope:** one emulator, one iPhone, default text size; Safari's page, not a native app.
