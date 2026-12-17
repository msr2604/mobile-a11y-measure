# Units check: CSS px vs dp and points

**Question:** how big is one CSS pixel compared with Android's dp and iOS's points? What happens to web text and viewport width when the user changes Display size, Font size or Dynamic Type?

<p align="center"><img src="../../docs/images/units.svg" width="560" alt="Android Chrome at default, font size 2.0 and largest Display size: 1 CSS px is 1 dp every time; only Display size shrinks the viewport to 320 px"></p>

| File | What it does |
|---|---|
| `page.html` | Measures `devicePixelRatio`, viewport, a 100 px box and font sizes; posts them to `tools/serve.py` |
| `android.sh` | Chrome at 5 settings (font scale 1.0 / 1.3 / 2.0 × Display size default / largest): screenshot + OS density and size |
| `ios.sh` | Safari at 4 Dynamic Type sizes (xS, L, xxxL, AX5): screenshot + device type and size |
| `summarize.py` | Joins page and OS logs into `units-summary.csv` |

```bash
python3 tools/serve.py results/units/<date>/web-reports.jsonl 8791   # keep running
checks/units/android.sh results/units/<date> 8791                    # and/or:
checks/units/ios.sh "iPhone 18 Pro" results/units/<date> 8791
python3 checks/units/summarize.py results/units/<date>
```

Real iPhone on the same Wi-Fi: serve on the Mac's LAN address, set Larger Text by hand, then open the page for each size.

```bash
BIND=<mac-lan-ip> python3 tools/serve.py results/units/<date>/iphone-web-reports.jsonl 8791
xcrun devicectl device process launch --device <UDID> \
  --payload-url "http://<mac-lan-ip>:8791/units/page.html?label=iphone-xS" com.apple.mobilesafari
```

## Result ([`units-summary.csv`](../../results/units/2026-12-06/units-summary.csv))

| Setting | Viewport (CSS px) | 1 CSS px = | `16px` text | System-font body |
|---|---|---|---|---|
| Android default | 411 | 1.0 dp | 16 | n/a |
| Android font scale 2.0 | 411 | 1.0 dp | **16** | n/a |
| Android largest Display size | **320** | 1.0 dp | 16 | n/a |
| iOS Dynamic Type xS / L / xxxL / AX5 | 402 | 1 pt (inferred) | 16 | 14 / 17 / 23 / **53** |
| Real iPhone 16e, same four sizes ([data](../../results/units/2026-12-17/iphone-web-reports.jsonl)) | 390 | **1 pt** (390 = Apple's 390 pt spec) | 16 | 14 / 17 / 23 / **53** |

| iOS xxxL | iOS AX5 |
|---|---|
| <img src="../../docs/images/ios-extra-extra-extra-large.png" width="160" alt="iOS Safari at Dynamic Type xxxL: system body text 23 px"> | <img src="../../docs/images/ios-accessibility-extra-extra-extra-large.png" width="160" alt="iOS Safari at Dynamic Type AX5: system body text 53 px"> |

- **Android:** `css_px_per_dp` = `devicePixelRatio` ÷ OS density. Largest Display size is set with `wm density` to the step Settings offers (smallest width 320 dp).
- **iOS:** the Simulator can't report points without an app. `devicePixelRatio` 3 and 402 = 1206 px ÷ 3 on an @3x screen mean 1 CSS px = 1 pt.
- **Real iPhone 16e (iOS 27.2.1):** same body sizes as the Simulator. Its 390 CSS px viewport equals Apple's 390 × 844 pt screen, which confirms 1 CSS px = 1 pt. At AX5 the visible height drops from 699 to 637 px because Safari's toolbar grows.
- How the 2026-12-06 data was made, and its quirks: [NOTES.md](../../results/units/2026-12-06/NOTES.md).

**Scope:** one emulator, one Simulator, one real iPhone 16e; logical units, not millimetres. Not covered: Chrome's own Text scaling, iOS Display Zoom, other screen sizes, tablets.
