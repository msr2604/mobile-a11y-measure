"""WCAG contrast of the iOS system colors in a contrast run.

Usage: python3 tools/contrast.py [results/contrast/<run>/ios-web-reports.jsonl]
       (default: the newest run)

Translucent colors (rgba) are blended onto the background first, as they appear on screen.
Prints one Markdown table: each color in each mode, on that mode's background.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def parse(css: str, bg: tuple = (255, 255, 255)) -> tuple:
    """CSS rgb()/rgba() -> opaque (r, g, b), blended onto bg."""
    v = [float(x) for x in re.findall(r"[\d.]+", css)]
    a = v[3] if len(v) == 4 else 1.0
    return tuple(v[i] * a + bg[i] * (1 - a) for i in range(3))


def luminance(rgb: tuple) -> float:
    def ch(c: float) -> float:
        c /= 255
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = (ch(c) for c in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def ratio(fg: tuple, bg: tuple) -> float:
    hi, lo = sorted((luminance(fg), luminance(bg)), reverse=True)
    return (hi + 0.05) / (lo + 0.05)


def on(color: str, background: str) -> float:
    """Contrast of a CSS color drawn on a CSS background color."""
    bg = parse(background)
    return ratio(parse(color, bg), bg)


def reports(path: Path | None = None) -> dict:
    if path is None:
        run = sorted(p for p in (ROOT / "results/contrast").iterdir() if p.is_dir())[-1]
        path = run / "ios-web-reports.jsonl"
    rows = [json.loads(line) for line in path.read_text().splitlines() if line.strip()]
    return {r["label"]: r for r in rows}  # last report per label wins


def main() -> None:
    reps = reports(Path(sys.argv[1]) if len(sys.argv) > 1 else None)
    modes = [m for m in ("ios-light", "ios-light-ic", "ios-dark", "ios-dark-ic") if m in reps]
    print("| Color | " + " | ".join(modes) + " |")
    print("|---|" + "---|" * len(modes))
    for name in reps[modes[0]]["colors"]:
        if name.endswith("background") or reps[modes[0]]["colors"][name] == "unsupported":
            continue
        cells = [f"{on(reps[m]['colors'][name], reps[m]['colors']['background']):.2f}" for m in modes]
        print(f"| {name} | " + " | ".join(cells) + " |")
    cells = [f"{on(reps[m]['placeholderColor'], reps[m]['colors']['background']):.2f}" for m in modes]
    print("| Safari ::placeholder | " + " | ".join(cells) + " |")


if __name__ == "__main__":
    main()
