# Reflow check (Android)

Logs the space an app gets at the default and largest Display size, in portrait and landscape.
Used for WCAG 1.4.10 Reflow (320 CSS px width / 256 CSS px height); 1 dp = 1 CSS px.

The test app is edge-to-edge (targetSdk 36). It logs one `RFCHECK` JSON line with the screen
size, window size, system bar and cutout insets, and the usable width and height in dp.

```bash
checks/reflow/build.sh                         # aapt2 + javac + d8, no Gradle
checks/reflow/android.sh results/reflow/<date> 540
```

- The second argument is the largest Display size density. On a 1080 px wide, 420 dpi screen
  that is 540 dpi (320 dp wide).
- Rotation uses `adb emu rotate`, so the script runs on the emulator only.
- On exit, the script resets the density and rotation.

## Result (API 37 emulator, 1080 × 2400 px, 420 dpi, gesture nav)

| Display size | Orientation | Usable width × height (dp) |
|---|---|---|
| Default | Portrait | 411.4 × 890.3 |
| Largest (540 dpi) | Portrait | 320 × 687.1 |
| Default | Landscape | 914.3 × 387.4 |
| Largest (540 dpi) | Landscape | 711.1 × 296.0 |

The only system inset reported is the 24 dp status bar (`barsDp` bottom is 0 with gesture navigation). "Usable" means inside the system bars; an app's own toolbar, if it draws one, takes space from this.
`ios-web-reports.jsonl` holds the iOS Safari baseline: a 402 × 714 CSS px viewport on an
iPhone 18 Pro simulator at default Display Zoom.
