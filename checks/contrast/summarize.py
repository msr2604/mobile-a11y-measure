"""Build contrast.md for one run folder of the contrast check.

Usage: python3 checks/contrast/summarize.py results/contrast/<run>

Reads web-reports.jsonl and writes <run>/contrast.md: the WCAG contrast of each iOS system
color in each mode, on that mode's background. Translucent colors (rgba) are blended onto
the background first, as they appear on screen.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

def parse(css: str, bg: tuple = (255, 255, 255)) -> tuple:
    """CSS rgb()/rgba() -> opaque (r, g, b), blended onto bg."""
    v = [float(x) for x in re.findall(r"[\d.]+", css)]
    a = v[3] if len(v) == 4 else 1.0
    return tuple(v[i] * a + bg[i] * (1 - a) for i in range(3))


def luminance(rgb: tuple) -> float:
    def ch(c: float) -> float:
        c /= 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = (ch(c) for c in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def ratio(fg: tuple, bg: tuple) -> float:
    hi, lo = sorted((luminance(fg), luminance(bg)), reverse=True)
    return (hi + 0.05) / (lo + 0.05)


def on(color: str, background: str) -> float:
    """Contrast of a CSS color drawn on a CSS background color."""
    bg = parse(background)
    return ratio(parse(color, bg), bg)


def reports(run: Path) -> dict:
    """label -> last report with that label."""
    rows = [json.loads(line) for line in (run / "web-reports.jsonl").read_text().splitlines() if line.strip()]
    return {r["label"]: r for r in rows}


def main(run: Path) -> None:
    reps = reports(run)
    modes = [m for m in ("ios-light", "ios-light-ic", "ios-dark", "ios-dark-ic") if m in reps]
    out = ["| Color | " + " | ".join(modes) + " |", "|---|" + "---|" * len(modes)]
    for name in reps[modes[0]]["colors"]:
        if name.endswith("background") or reps[modes[0]]["colors"][name] == "unsupported":
            continue
        cells = [f"{on(reps[m]['colors'][name], reps[m]['colors']['background']):.2f}" for m in modes]
        out.append(f"| {name} | " + " | ".join(cells) + " |")
    cells = [f"{on(reps[m]['placeholderColor'], reps[m]['colors']['background']):.2f}" for m in modes]
    out.append("| Safari ::placeholder | " + " | ".join(cells) + " |")
    (run / "contrast.md").write_text("\n".join(out) + "\n")
    print(f"{len(out) - 2} rows -> {run / 'contrast.md'}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(Path(sys.argv[1]))
