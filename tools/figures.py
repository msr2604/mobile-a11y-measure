"""Draw the figures in docs/images/ from the newest run of each check. Stdlib only; same input, same output.

Usage: python3 tools/figures.py            writes docs/images/*.svg
       python3 tools/figures.py --thumbs   first remakes the small screenshots units.svg embeds
                                           (docs/images/android-*.png, from the newest units run; needs macOS sips)

  units.svg      Android Chrome at three settings, with what the page measured
  fontscale.svg  how much sp text grows at each Android font scale
  contrast.svg   WCAG contrast of iOS system colors on white
  roles.svg      what TalkBack says for the same control in four toolkits
"""
from __future__ import annotations

import base64
import csv
import importlib.util
import json
import re
import subprocess
import sys
import textwrap
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent.parent


def load(check: str):
    """Import checks/<check>/summarize.py, so figures and summaries share one reading of the data."""
    spec = importlib.util.spec_from_file_location(f"{check}_summarize", ROOT / "checks" / check / "summarize.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


contrast, roles = load("contrast"), load("roles")
OUT = ROOT / "docs" / "images"
FONT = "font-family='-apple-system,Segoe UI,Helvetica,Arial,sans-serif'"
INK, MUTED, GRID, OK, BAD, ACCENT = "#1f2430", "#5b6475", "#e3e6eb", "#1a7f37", "#c2410c", "#1858c4"
THUMBS = ["default", "font200", "displaymax"]  # units screenshots shown in units.svg


def newest(check: str, file: str) -> Path:
    """The newest dated run folder of a check that has this file."""
    runs = sorted(p for p in (ROOT / "results" / check).iterdir()
                  if re.fullmatch(r"\d{4}-\d\d-\d\d", p.name) and (p / file).exists())
    return runs[-1]


def jsonl(path: Path) -> list:
    return [json.loads(l) for l in path.read_text().splitlines() if l.strip()]


def svg(w: int, h: int, body: str, title: str) -> str:
    return (f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 {w} {h}' width='{w}' height='{h}' "
            f"role='img' aria-label='{escape(title)}' {FONT}><title>{escape(title)}</title>"
            f"<rect width='{w}' height='{h}' rx='12' fill='#ffffff'/>{body}</svg>\n")


def text(x, y, s, size=14, fill=INK, weight="normal", anchor="start") -> str:
    return (f"<text x='{x}' y='{y}' font-size='{size}' fill='{fill}' font-weight='{weight}' "
            f"text-anchor='{anchor}'>{escape(str(s))}</text>")


# ---------- contrast ----------

def contrast_svg() -> str:
    reps = contrast.reports(newest("contrast", "web-reports.jsonl"))
    names = [("blue", "Blue (default tint)"), ("red", "Red"), ("green", "Green"), ("orange", "Orange"),
             ("gray", "Gray"), ("secondary-label", "Secondary label"), ("placeholder-text", "Placeholder text")]
    rows = []
    for key, label in names:
        light = contrast.on(reps["ios-light"]["colors"][key], "rgb(255, 255, 255)")
        ic = contrast.on(reps["ios-light-ic"]["colors"][key], "rgb(255, 255, 255)")
        rows.append((label, contrast.parse(reps["ios-light"]["colors"][key]), light, ic))
    w, left, top, bar_h, gap, scale = 680, 170, 92, 22, 14, 46  # 46 px per contrast unit
    h = top + len(rows) * (bar_h + gap) + 46
    out = [text(20, 30, "iOS system colors on white: WCAG contrast", 17, weight="bold"),
           text(20, 52, "Bar = default. ◆ = with Increase Contrast on. Text needs 4.5; large text and icons need 3.", 13, MUTED),
           text(w - 150, top - 14, "Default", 12, MUTED, anchor="end"),
           text(w - 20, top - 14, "Increase Contrast", 12, MUTED, anchor="end")]
    for t, lab in ((3, "3"), (4.5, "4.5")):
        x = left + t * scale
        out.append(f"<line x1='{x}' y1='{top - 6}' x2='{x}' y2='{h - 36}' stroke='{MUTED}' stroke-dasharray='4 4'/>")
        out.append(text(x, h - 18, lab, 12, MUTED, anchor="middle"))
    for i, (label, rgb, light, ic) in enumerate(rows):
        y = top + i * (bar_h + gap)
        color = "#%02x%02x%02x" % tuple(round(c) for c in rgb)
        out.append(text(left - 10, y + 16, label, 13, anchor="end"))
        out.append(f"<rect x='{left}' y='{y}' width='{light * scale:.1f}' height='{bar_h}' rx='4' fill='{color}'/>")
        out.append(f"<path d='M{left + ic * scale:.1f} {y + 3} l8 8 -8 8 -8 -8z' fill='{INK}'/>")
        for x, v in ((w - 150, light), (w - 20, ic)):
            out.append(text(x, y + 16, f"{v:.2f}", 13, OK if v >= 4.5 else BAD, "bold", "end"))
    return svg(w, h, "".join(out), "Bar chart of WCAG contrast of iOS system colors on white, default and with Increase Contrast")


# ---------- font scale ----------

def fontscale_svg() -> str:
    runs = jsonl(newest("fontscale", "android-fontscale.jsonl") / "android-fontscale.jsonl")
    scales = [r["fontScale"] for r in runs]
    series = {}
    for r in runs:
        for s in r["sizes"]:
            series.setdefault(s["sp"], []).append(100 * s["dp"] / s["sp"])
    pick = {12.0: "#1858c4", 16.0: "#1a7f37", 28.0: "#b45309", 57.0: "#9333ea"}
    w, h, l, r_, t, b = 640, 340, 60, 110, 60, 50
    x = lambda v: l + (v - scales[0]) / (scales[-1] - scales[0]) * (w - l - r_)
    y = lambda v: h - b - (v - 80) / (200 - 80) * (h - t - b)
    out = [text(20, 30, "Android font size: how much sp text really grows", 17, weight="bold"),
           text(20, 50, "Above 1.0, big text grows less than small text (non-linear since Android 14).", 13, MUTED)]
    for v in (100, 150, 200):
        out.append(f"<line x1='{l}' y1='{y(v)}' x2='{w - r_}' y2='{y(v)}' stroke='{GRID}'/>")
        out.append(text(l - 8, y(v) + 4, f"{v}%", 12, MUTED, anchor="end"))
    for s in scales:
        out.append(text(x(s), h - b + 20, f"{s:g}", 12, MUTED, anchor="middle"))
    out.append(text((l + w - r_) / 2, h - 10, "Font size setting (font scale)", 12, MUTED, anchor="middle"))
    for sp, color in pick.items():
        pts = " ".join(f"{x(s):.1f},{y(v):.1f}" for s, v in zip(scales, series[sp]))
        out.append(f"<polyline points='{pts}' fill='none' stroke='{color}' stroke-width='3' stroke-linejoin='round'/>")
        out.append(text(w - r_ + 8, y(series[sp][-1]) + 5, f"{sp:g} sp: {series[sp][-1]:.0f}%", 13, color, "bold"))
    return svg(w, h, "".join(out), "Line chart of text growth per Android font scale")


# ---------- units ----------

def thumbs() -> None:
    """Remake the small screenshots units.svg embeds, from the newest units run (macOS only)."""
    run = newest("units", "android-native.jsonl")
    for name in THUMBS:
        subprocess.run(["sips", "-Z", "640", str(run / f"android-{name}.png"), "--out", str(OUT / f"android-{name}.png")],
                       check=True, capture_output=True)
        print("wrote", f"docs/images/android-{name}.png")


def units_svg() -> str:
    run = newest("units", "android-native.jsonl")
    rows = {r["setting"]: r for r in csv.DictReader(open(run / "units-summary.csv"))}
    frames = [("default", "Display size default, font scale 1.0", "Default"),
              ("font200", "Display size default, font scale 2.0", "Font size 2.0"),
              ("displaymax", "Display size largest, font scale 1.0", "Largest Display size")]
    base = rows[frames[0][1]]
    w, h, pw, ph, col = 720, 490, 126, 280, 236
    out = [text(20, 30, "Android Chrome: which setting changes the web page?", 17, weight="bold"),
           text(20, 52, f"{base['browser']}, {base['os']} emulator. 1 CSS px = 1 dp at every setting.", 13, MUTED)]
    for i, (name, key, title) in enumerate(frames):
        r, x = rows[key], 20 + i * col
        data = base64.b64encode((OUT / f"android-{name}.png").read_bytes()).decode()
        notes = [f"Page width: {r['css_inner_width']} CSS px", f"Screen width: {float(r['os_width_dp']):.0f} dp",
                 f"16px text: {float(r['text_16px_computed']):g} px"]
        if i == 1 and r.get("long_text_height"):  # same page width as the default, so heights compare
            grew = float(r["long_text_height"]) / float(base["long_text_height"])
            notes.append("Long text: same height" if abs(grew - 1) < 0.02 else f"Long text: {grew:.2f}× taller")
        out += [f"<rect x='{x + 44}' y='70' width='{pw + 8}' height='{ph + 8}' rx='12' fill='{INK}'/>",
                f"<image x='{x + 48}' y='74' width='{pw}' height='{ph}' href='data:image/png;base64,{data}'/>",
                text(x + 111, 386, title, 15, ACCENT, "bold", "middle")]
        out += [text(x + 111, 408 + 20 * n, note, 13, anchor="middle") for n, note in enumerate(notes)]
    return svg(w, h, "".join(out), "Android Chrome at default, font size 2.0 and largest Display size")


# ---------- roles ----------

def roles_by_version() -> dict[str, list]:
    """TalkBack version ("17.0") -> [(toolkit, what was said per control)], from the newest run on each version."""
    out = {}
    for run in sorted((ROOT / "results/roles").iterdir()):
        files = [(title, run / f"{app}-talkback.json") for app, title in roles.APPS["talkback"]]
        if re.fullmatch(r"\d{4}-\d\d-\d\d", run.name) and all(f.exists() for _, f in files):
            walks = [(title, json.loads(f.read_text())) for title, f in files]
            if "meta" in walks[0][1]:
                version = ".".join(walks[0][1]["meta"]["version"].split(".")[:2])
                out[version] = [(title, roles.spoken(w)) for title, w in walks]
    return out


def roles_svg() -> str:
    versions = roles_by_version()
    controls = [("Checkbox, unchecked", "Unchecked checkbox"), ("Radio, not selected", "Unselected radio button")]
    rows = [(control, title, version) for control, title in controls for version in versions]
    w, left, col, row_h, top = 760, 150, 150, 80, 96
    h = top + len(rows) * row_h + 14
    out = [text(20, 30, "The same control in four Android toolkits, on each TalkBack version", 17, weight="bold"),
           text(20, 52, "Every app exposes the state on both versions. Orange = TalkBack doesn't say it on arrival.", 13, MUTED)]
    for i, (title, _) in enumerate(next(iter(versions.values()))):
        out.append(text(left + i * col, top - 14, title, 13, ACCENT, "bold"))
    for r, (control, title, version) in enumerate(rows):
        y = top + r * row_h
        out.append(f"<line x1='20' y1='{y}' x2='{w - 20}' y2='{y}' stroke='{GRID}'/>")
        out.append(text(20, y + 24, f"TalkBack {version}", 13, weight="bold"))
        for n, line in enumerate(textwrap.wrap(title, 16)):
            out.append(text(20, y + 42 + n * 15, line, 12, MUTED))
        for i, (_, said) in enumerate(versions[version]):
            speech = " / ".join(said[control]).replace("\n", " ")
            ok = re.search(r"\bnot (checked|selected)\b", speech.lower())
            lines = textwrap.wrap(f"“{speech}”", 22)[:3]
            for n, line in enumerate(lines):
                out.append(text(left + i * col, y + 24 + n * 17, line, 12.5, INK if ok else BAD))
            if not ok:
                out.append(text(left + i * col, y + row_h - 10, "state not spoken", 11.5, BAD, "bold"))
    return svg(w, h, "".join(out), "What TalkBack 17.0 and 17.2 say for an unchecked checkbox and an unselected radio button "
                                   "in Android Views, Jetpack Compose, Flutter and React Native")


def main() -> None:
    if "--thumbs" in sys.argv:
        thumbs()
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in (("contrast", contrast_svg), ("fontscale", fontscale_svg), ("units", units_svg), ("roles", roles_svg)):
        (OUT / f"{name}.svg").write_text(fn())
        print("wrote", f"docs/images/{name}.svg")


if __name__ == "__main__":
    main()
