"""Build boxes.md for one run folder of the boxes check.

Usage: python3 checks/boxes/summarize.py results/boxes/<run>

For each setting it reads what the app and Safari reported (<setting>-*.json) and counts the
boxes' real pixels in the two screenshots, then turns pixels into millimetres from the phone's
published pixel density. Plain Python, no image libraries.
"""
from __future__ import annotations

import json
import struct
import sys
import zlib
from pathlib import Path

# Pixels per inch of the panel, from each phone's published tech specs (Apple, Google).
PPI = {"iPhone-16e": 460, "Pixel-10-Pro-XL": 486}
COLORS = ("red", "blue", "green")   # the 24, 44 and 48 boxes, in both the app and page.html
SIZES = (24, 44, 48)


def read_png(path: Path) -> tuple[int, int, bytes]:
    """8- or 16-bit RGB/RGBA PNG -> (width, height, 8-bit RGBA bytes). 16-bit keeps the high byte."""
    data = path.read_bytes()
    pos, idat = 8, b""
    while pos < len(data):
        n, kind = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        if kind == b"IHDR":
            w, h, depth, ctype, _, _, interlace = struct.unpack(">IIBBBBB", body)
            if depth not in (8, 16) or ctype not in (2, 6) or interlace:
                sys.exit(f"{path}: only 8/16-bit RGB/RGBA, non-interlaced PNGs are supported")
        elif kind == b"IDAT":
            idat += body
        pos += 12 + n
    channels = 4 if ctype == 6 else 3
    bpp = channels * depth // 8
    raw, stride = zlib.decompress(idat), w * bpp
    out, prev = bytearray(), bytearray(stride)
    for y in range(h):
        f, row = raw[y * (stride + 1)], bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        if f == 1:
            for i in range(bpp, stride):
                row[i] = (row[i] + row[i - bpp]) & 255
        elif f == 2:
            row = bytearray((a + b) & 255 for a, b in zip(row, prev))
        elif f == 3:
            for i in range(stride):
                row[i] = (row[i] + ((row[i - bpp] if i >= bpp else 0) + prev[i]) // 2) & 255
        elif f == 4:
            for i in range(stride):
                a = row[i - bpp] if i >= bpp else 0
                b, c = prev[i], (prev[i - bpp] if i >= bpp else 0)
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                row[i] = (row[i] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        prev = row
        if depth == 16:
            row = row[0::2]   # high byte of each channel
        if channels == 3:
            row = bytearray(b"".join(bytes(row[i:i + 3]) + b"\xff" for i in range(0, len(row), 3)))
        out += row
    return w, h, bytes(out)


def color_of(r: int, g: int, b: int) -> str | None:
    """Which box colour a pixel is. Safari renders the page colours a little softer, so allow some range."""
    if r > 150 and g < 90 and b < 90:
        return "red"
    if b > 150 and r < 90 and g < 120:
        return "blue"
    if g > 120 and r < 120 and b < 90:
        return "green"
    return None


def boxes(path: Path) -> tuple[int, list[dict]]:
    """Screenshot width, and every solid box in it: colour and size in screenshot pixels,
    top to bottom, left to right."""
    w, h, px = read_png(path)
    seen: dict[tuple[int, int], str] = {}
    for y in range(h):
        base = y * w * 4
        for x in range(w):
            i = base + x * 4
            c = color_of(px[i], px[i + 1], px[i + 2])
            if c:
                seen[(x, y)] = c
    found = []
    while seen:
        start, c = next(iter(seen.items()))
        stack, xs, ys = [start], [], []
        del seen[start]
        while stack:
            x, y = stack.pop()
            xs.append(x)
            ys.append(y)
            for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if seen.get(n) == c:
                    del seen[n]
                    stack.append(n)
        bw, bh = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
        # Keep solid squares only: skips stray pixels and the green battery in the status bar.
        if bw >= 40 and abs(bw - bh) <= 2 and len(xs) >= 0.95 * bw * bh:
            found.append({"color": c, "x": min(xs), "y": min(ys), "w": bw, "h": bh})
    return w, sorted(found, key=lambda b: (b["y"] // 50, b["x"]))


def rows(found: list[dict]) -> list[list[dict]]:
    """Group boxes into rows of red, blue, green."""
    out, cur = [], []
    for b in found:
        cur.append(b)
        if b["color"] == "green":
            out.append(cur)
            cur = []
    if any(len(r) != 3 or [b["color"] for b in r] != list(COLORS) for r in out):
        sys.exit(f"unexpected boxes in screenshot: {found}")
    return out


def main(run: Path) -> None:
    lines = ["# Boxes", "", "Same box drawn natively (pt or dp) and on a web page (CSS px), on one phone.",
             "Pixels are counted in the phone's own screenshot; mm = pixels x stretch / PPI x 25.4.", ""]
    for dev_file in sorted(run.glob("*-device.json")):
        setting = dev_file.name[: -len("-device.json")]
        dev = json.loads(dev_file.read_text())
        load = lambda name: json.loads((run / f"{setting}-{name}.json").read_text())
        ios = "runtime" in dev
        web_view, browser = ("wkwebview", "safari") if ios else ("webview", "chrome")
        unit = "pt" if ios else "dp"
        native, view, page = load("native"), load(web_view), load(browser)
        app_w, app_found = boxes(run / f"{setting}-app.png")
        page_w, page_found = boxes(run / f"{setting}-{browser}.png")
        app_rows, page_rows = rows(app_found), rows(page_found)
        if len(app_rows) != 2 or len(page_rows) != 1:
            sys.exit(f"{setting}: expected 2 rows in the app and 1 in the browser")
        if app_w != page_w:
            sys.exit(f"{setting}: app and browser screenshots differ in width")
        ppi = PPI[dev["model"]]
        # The phone may draw a smaller frame (the screenshot) and stretch it to the panel
        # (iPhone Display Zoom, Pixel's "High" resolution), so one screenshot pixel covers
        # panel/screenshot panel pixels.
        panel = native["nativeBoundsPx"][0] if ios else dev["panelPx"]
        stretch = panel / app_w
        mm = lambda p: f"{p * stretch / ppi * 25.4:.2f}"
        if ios:
            screen = (f"Screen {native['boundsPt'][0]:g} x {native['boundsPt'][1]:g} pt, scale "
                      f"{native['scale']:g} (native {native['nativeScale']:g})")
            title = f"{dev['model']}, {dev['runtime']}"
        else:
            screen = f"Screen {native['widthDp']:.1f} dp wide, density {native['density']:g}"
            title = f"{dev['model']}, Android SDK {dev['sdk']}, Chrome {dev['chrome']}"
        lines += [f"## {title}, setting: {setting}", "",
                  f"{screen}; page {page['innerWidth']} CSS px wide, devicePixelRatio "
                  f"{page['devicePixelRatio']:g}; {ppi} PPI. Screenshot {app_w} px wide, panel {panel:g} px, "
                  f"so 1 screenshot px = {stretch:g} panel px.", "",
                  f"| Size | Native {unit}: px (mm) | {'WKWebView' if ios else 'WebView'} CSS px: px (mm) "
                  f"| {browser.title()} CSS px: px (mm) |",
                  "|---|---|---|---|"]
        for i, size in enumerate(SIZES):
            assert native["boxes"][i][unit] == size and view["boxes"][i]["css"] == size
            cells = [f"{b['w']} x {b['h']} ({mm(b['w'])} mm)"
                     for b in (app_rows[0][i], app_rows[1][i], page_rows[0][i])]
            lines.append(f"| {size} | " + " | ".join(cells) + " |")
        lines.append("")
    (run / "boxes.md").write_text("\n".join(lines))
    print(f"wrote {run / 'boxes.md'}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(Path(sys.argv[1]))
