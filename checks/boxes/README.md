# 🟥 Boxes check: is 44 pt or 44 dp the same size as 44 CSS px?

**Question:** on the same phone, does a box sized in points (iOS) or dp (Android) in a native app come out the same physical size as a box sized in CSS px on a web page?

The [units check](../units/) answers this by asking the browser. This check draws real boxes on real phones and counts their pixels in the phone's own screenshot.

## Run it

Needs a real phone. See [what you need](../../README.md#-what-you-need).

```bash
# iPhone: paired with this Mac, same Wi-Fi, an Apple team to sign the app
IOS_DEVICE=<iPhone name or UDID> TEAM=<team ID> checks/boxes/ios.sh results/boxes/$(date -u +%F)
# Android phone: USB debugging on, unlocked and awake while it runs
ANDROID_SERIAL=<serial> checks/boxes/android.sh results/boxes/$(date -u +%F)

python3 checks/boxes/summarize.py results/boxes/$(date -u +%F)
```

Each script installs a small test app ([iOS](ios-app/), [Android](android-app/)). The app draws 24, 44 and 48 pt or dp squares natively, and below them the same sizes in CSS px in a web view ([`page.html`](page.html)). Then the script opens the same page in Safari or Chrome. It saves what each one reports and a screenshot of each, then removes the app. No phone settings are changed.

`summarize.py` finds the squares in the screenshots by colour, counts their pixels and turns them into mm from the phone's published pixel density.

To test iPhone Display Zoom, turn it on by hand first and add `SETTING=larger-text`; the files are tagged with it.

Both scripts name their files by setting, not by platform, so give each phone its own run folder.

## Result

Native, web view and browser gave the same size in every row.

**iPhone 16e**, iOS 27.2.1 ([2026-12-19 run](../../results/boxes/2026-12-19/boxes.md)): 1 pt = 1 CSS px = 3 pixels.

| Size | Display Zoom: Default | Display Zoom: Larger Text |
|---|---|---|
| 24 pt / 24 CSS px | 72 px, 3.98 mm | 72 px, 4.85 mm |
| 44 pt / 44 CSS px | 132 px, 7.29 mm | 132 px, 8.88 mm |
| 48 pt / 48 CSS px | 144 px, 7.95 mm | 144 px, 9.69 mm |

**Pixel 10 Pro XL**, Android 17, Chrome 159 ([2026-12-20 run](../../results/boxes/2026-12-20/boxes.md)): 1 dp = 1 CSS px = 2.4375 pixels.

| Size | Native dp | WebView and Chrome, CSS px |
|---|---|---|
| 24 | 59 × 59 px, 3.84 mm | 59 × 58 px, 3.84 mm |
| 44 | 107 px, 6.96 mm | 107 px, 6.96 mm |
| 48 | 117 px, 7.61 mm | 117 px, 7.61 mm |

| iPhone app: native (top), web view (bottom) | Pixel app: native (top), web view (bottom) | Pixel Chrome |
|---|---|---|
| <img src="../../results/boxes/2026-12-19/default-app.png" width="180" alt="Test app on iPhone 16e: red, blue and green squares drawn natively at 24, 44 and 48 pt, and below them the same squares in a web view at 24, 44 and 48 CSS px. Both rows are the same size."> | <img src="../../results/boxes/2026-12-20/default-app.png" width="180" alt="Test app on Pixel 10 Pro XL: red, blue and green squares drawn natively at 24, 44 and 48 dp, and below them the same squares in a WebView at 24, 44 and 48 CSS px. Both rows are the same size."> | <img src="../../results/boxes/2026-12-20/default-chrome.png" width="180" alt="Chrome on Pixel 10 Pro XL showing the same red, blue and green squares at 24, 44 and 48 CSS px, the same size as in the app."> |

- **A box in pt or dp and a box in CSS px are the same size** on both phones, natively, in a web view and in the browser.
- **The Pixel's scale is not a whole number** (2.4375), so 24 dp is 58.5 pixels and has to be rounded. The app rounds to 59; Chrome drew 59 wide and 58 high. That's under 0.1 mm.
- **Both phones can draw a smaller frame and stretch it to the panel.** iPhone does it with Display Zoom; the Pixel does it at its default "High" resolution (1080 px drawn, 1344 px panel). It changes the mm, not the match.
- **The same number is not the same mm on every phone.** 44 is 7.3 mm on the iPhone, 8.9 mm zoomed and 7.0 mm on the Pixel.

## Limits

- One iPhone and one Android phone. Other phones, tablets and Android's Display size setting aren't covered.
- mm comes from the published pixel density (iPhone 16e 460 PPI, Pixel 10 Pro XL 486 PPI), not a ruler.
- Safari draws the page colours slightly softer than the app (it saves a 16-bit wide-colour screenshot). That doesn't change the size.
