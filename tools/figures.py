"""Draw the README figures from the raw results. Stdlib only; output is deterministic.

Usage: python3 tools/figures.py            (writes docs/images/*.svg)

  units.svg      Android Chrome screenshots in turn, with what the page measured
  fontscale.svg  how much sp text grows at each Android font scale
  contrast.svg   WCAG contrast of iOS system colors on white
  roles.svg      what TalkBack and VoiceOver say, one item at a time
"""
from __future__ import annotations

import base64
import csv
import json
import re
from pathlib import Path
from xml.sax.saxutils import escape

from contrast import on, parse, reports

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "images"
FONT = "font-family='-apple-system,Segoe UI,Helvetica,Arial,sans-serif'"
INK, MUTED, GRID, OK, BAD, ACCENT = "#1f2430", "#5b6475", "#e3e6eb", "#1a7f37", "#c2410c", "#1858c4"


def latest(check: str) -> Path:
    return sorted(p for p in (ROOT / "results" / check).iterdir() if p.is_dir())[-1]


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
    reps = reports()
    names = [("blue", "Blue (default tint)"), ("red", "Red"), ("green", "Green"), ("orange", "Orange"),
             ("gray", "Gray"), ("secondary-label", "Secondary label"), ("placeholder-text", "Placeholder text")]
    rows = []
    for key, label in names:
        light = on(reps["ios-light"]["colors"][key], "rgb(255, 255, 255)")
        ic = on(reps["ios-light-ic"]["colors"][key], "rgb(255, 255, 255)")
        rows.append((label, parse(reps["ios-light"]["colors"][key]), light, ic))
    w, left, top, bar_h, gap, scale = 640, 170, 70, 22, 14, 52  # 52 px per contrast unit, up to 8:1
    h = top + len(rows) * (bar_h + gap) + 46
    out = [text(20, 30, "iOS system colors on white: WCAG contrast", 17, weight="bold"),
           text(20, 52, "Bar = default, ◆ = Increase Contrast on. Text needs 4.5, large text and icons 3.", 13, MUTED)]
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
        out.append(text(left + max(light, ic) * scale + 14, y + 16, f"{light:.2f}", 13,
                        OK if light >= 4.5 else BAD, "bold"))
    return svg(w, h, "".join(out), "Bar chart of WCAG contrast of iOS system colors on white")


# ---------- font scale ----------

def fontscale_svg() -> str:
    runs = jsonl(latest("fontscale") / "android-fontscale.jsonl")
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

def units_svg() -> str:
    rows = {r["setting"]: r for r in csv.DictReader(open(ROOT / "results/units/2026-12-06/units-summary.csv"))}
    frames = [
        ("android-default.png", "Display size default, font scale 1.0", "Default"),
        ("android-font200.png", "Display size default, font scale 2.0", "Font size 2.0"),
        ("android-displaymax.png", "Display size largest, font scale 1.0", "Largest Display size"),
    ]
    w, h, pw, ph = 600, 380, 144, 320
    dur = 3 * len(frames)
    out = [f"<style>.f{{opacity:0;animation:show {dur}s infinite}}"
           f"@keyframes show{{0%{{opacity:0}}3%{{opacity:1}}{100 / len(frames):.1f}%{{opacity:1}}"
           f"{100 / len(frames) + 3:.1f}%{{opacity:0}}100%{{opacity:0}}}}"
           "@media (prefers-reduced-motion: reduce){.f{animation:none}.f0{opacity:1}}</style>",
           text(20, 30, "Android Chrome: what changes the size of a CSS pixel?", 17, weight="bold")]
    for i, (png, key, name) in enumerate(frames):
        r = rows[key]
        data = base64.b64encode((OUT / png).read_bytes()).decode()
        g = [f"<g class='f f{i}' style='animation-delay:{3 * i}s'>",
             f"<rect x='28' y='46' width='{pw + 8}' height='{ph + 8}' rx='14' fill='{INK}'/>",
             f"<image x='32' y='50' width='{pw}' height='{ph}' href='data:image/png;base64,{data}'/>",
             text(210, 90, name, 22, ACCENT, "bold"),
             text(210, 130, f"Viewport: {r['css_inner_width']} CSS px wide", 16),
             text(210, 158, f"Screen: {r['os_width_dp']} dp wide", 16),
             text(210, 186, f"So 1 CSS px = {r['css_px_per_dp']} dp", 16, OK, "bold"),
             text(210, 226, f"16px text renders at {r['text_16px_computed']} px", 16),
             text(210, 254, "(font size doesn't reach web text)" if "2.0" in key else "", 14, MUTED),
             "</g>"]
        out.append("".join(g))
    for i, (_, _, name) in enumerate(frames):
        out.append(f"<circle cx='{220 + 18 * i}' cy='340' r='5' fill='{GRID}'/>")
        out.append(f"<circle class='f f{i}' style='animation-delay:{3 * i}s' cx='{220 + 18 * i}' cy='340' r='5' fill='{ACCENT}'/>")
    out.append(text(210, 366, f"Chrome {list(rows.values())[0]['browser'].split()[-1]}, API 37 emulator", 12, MUTED))
    return svg(w, h, "".join(out), "Animation: Android Chrome viewport at default, font size 2.0 and largest Display size")


# ---------- roles ----------

STATE = re.compile(r"\b(selected|checked|on|off)\b", re.I)
ROLE = re.compile(r"(Radio button|Check box|Switch button|Switch)\b")


def roles_svg() -> str:
    tb = json.loads((ROOT / "results/roles/2026-12-10/android-talkback.json").read_text())
    vo = json.loads((ROOT / "results/roles/2026-12-17/ios-voiceover.json").read_text())
    android = [s["said"][0] for s in tb["steps"] if s["said"]]
    ios, seen = [], set()
    for s in vo["steps"]:
        said = re.split(r"(?<=[a-z%])\s+(?=(Double tap|Swipe up))", s["said"])[0].strip()
        if s["step"] != "start" and said not in seen:
            ios.append(said)
            seen.add(said)
    ios = [x for x in ios if x != "End of list"]
    android = [x for x in android if x != "End of list"]
    n = max(len(android), len(ios))
    line_h, top, w = 24, 96, 760
    h = top + n * line_h + 40
    dur = n * 0.8 + 3
    out = [f"<style>.l{{opacity:.08;animation:say {dur:.1f}s infinite}}"
           f"@keyframes say{{0%{{opacity:.08}}2%{{opacity:1}}90%{{opacity:1}}100%{{opacity:.08}}}}"
           "@media (prefers-reduced-motion: reduce){.l{animation:none;opacity:1}}</style>",
           text(20, 30, "What the screen reader says, one swipe at a time", 17, weight="bold"),
           text(20, 52, "Orange = a role is spoken but no state.", 13, BAD),
           text(20, 82, f"TalkBack {tb['talkback'].split('.')[0]} (Android {tb['android']} emulator)", 14, ACCENT, "bold"),
           text(w / 2 + 10, 82, f"VoiceOver ({vo['meta']['os'].replace('-', ' ', 1).replace('-', '.')} Simulator)", 14, ACCENT, "bold")]
    for col, lines in ((20, android), (w / 2 + 10, ios)):
        for i, s in enumerate(lines):
            warn = ROLE.search(s) and not STATE.search(s)
            label = (s[:44] + "…") if len(s) > 45 else s
            out.append(f"<g class='l' style='animation-delay:{i * 0.8:.1f}s'>"
                       + text(col, top + i * line_h, f"{i + 1:>2}. “{label}”", 13, BAD if warn else INK) + "</g>")
    return svg(w, h, "".join(out), "Animation: TalkBack and VoiceOver speech for each control, revealed in turn")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in (("contrast", contrast_svg), ("fontscale", fontscale_svg), ("units", units_svg), ("roles", roles_svg)):
        (OUT / f"{name}.svg").write_text(fn())
        print("wrote", f"docs/images/{name}.svg")


if __name__ == "__main__":
    main()
