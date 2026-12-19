# 🟥 Boxes check: is 44 pt the same size as 44 CSS px?

**Question:** on the same phone, does a box sized in points in a native app come out the same physical size as a box sized in CSS px on a web page?

The [units check](../units/) shows that 1 CSS px = 1 pt in Safari, by asking the browser. This check draws real boxes and counts their pixels in the phone's own screenshot.

## Run it

Needs a real iPhone paired with this Mac, on the same Wi-Fi, and an Apple team to sign the test app. See [what you need](../../README.md#-what-you-need).

```bash
IOS_DEVICE=<iPhone name or UDID> TEAM=<team ID> checks/boxes/ios.sh results/boxes/$(date -u +%F)
python3 checks/boxes/summarize.py results/boxes/$(date -u +%F)
```

The script builds and installs [the test app](ios-app/), which draws 24, 44 and 48 pt squares natively and the same sizes in CSS px in a `WKWebView` ([`page.html`](page.html)). Then it opens the same page in Safari, served from the Mac. It saves what each one reports and a screenshot of each, then removes the app. `summarize.py` finds the squares in the screenshots by colour and counts their pixels.

To test Display Zoom, turn it on by hand first and add `SETTING=larger-text`; the files are tagged with it.

## Result

iPhone 16e, iOS 27.2.1 ([2026-12-19 run](../../results/boxes/2026-12-19/boxes.md)). Native, WKWebView and Safari gave the same size in every row:

| Size | Display Zoom: Default | Display Zoom: Larger Text |
|---|---|---|
| 24 pt / 24 CSS px | 72 px, 3.98 mm | 72 px drawn, 4.85 mm |
| 44 pt / 44 CSS px | 132 px, 7.29 mm | 132 px drawn, 8.88 mm |
| 48 pt / 48 CSS px | 144 px, 7.95 mm | 144 px drawn, 9.69 mm |

With Larger Text the screen is 320 pt wide. The phone draws a 960 px frame and stretches it to the 1170 px panel, so every pt and every CSS px grows by the same 22%.

| App, default: native (top), WKWebView (bottom) | Safari, default |
|---|---|
| <img src="../../results/boxes/2026-12-19/default-app.png" width="200" alt="Test app on iPhone 16e: a row of red, blue and green squares drawn natively at 24, 44 and 48 pt, and below it the same row drawn in a web view at 24, 44 and 48 CSS px. Both rows are the same size."> | <img src="../../results/boxes/2026-12-19/default-safari.png" width="200" alt="Safari on iPhone 16e showing the same red, blue and green squares at 24, 44 and 48 CSS px, the same size as in the app."> |

- **A box in pt and a box in CSS px are the same size, to the pixel**, natively, in a web view and in Safari.
- **Display Zoom keeps them equal.** It makes both 22% bigger on the glass: 1 pt = 1 CSS px = 0.166 mm by default, 0.202 mm zoomed.
- So a 24 CSS px target is about 4 mm here (4.9 mm zoomed), and 44 is about 7.3 mm (8.9 mm zoomed).

## Limits

- One phone. Other iPhones (other pixel densities and sizes) aren't covered yet.
- mm comes from Apple's published 460 pixels per inch for the iPhone 16e, not a ruler.
- Android isn't covered: it needs a real phone, and on an emulator mm means nothing.
- Safari draws the page colours slightly softer than the app (it saves a 16-bit wide-colour screenshot). That doesn't change the size.
