"""Build units-summary.csv for one run folder of the units check.

Usage: python3 checks/units/summarize.py results/units/<run>

Reads web-reports.jsonl (what the page measured) and android-native.jsonl /
ios-native.jsonl (what the OS reports), and writes <run>/units-summary.csv with
one row per setting. When a page reported more than once for a label, the last
report with a real viewport (innerWidth > 0) is used.
long_text_height is the rendered height of a long 16px paragraph, in CSS px.
"""
import csv
import json
import pathlib
import sys

# Human names for the labels the scripts use.
SETTINGS = {
    "default": "Display size default, font scale 1.0",
    "font130": "Display size default, font scale 1.3",
    "font200": "Display size default, font scale 2.0",
    "displaymax": "Display size largest, font scale 1.0",
    "displaymax-f200": "Display size largest, font scale 2.0",
    "ios-extra-small": "Dynamic Type xS",
    "ios-large": "Dynamic Type L (default)",
    "ios-extra-extra-extra-large": "Dynamic Type xxxL",
    "ios-accessibility-extra-extra-extra-large": "Dynamic Type AX5 (largest)",
}
COLUMNS = [
    "platform", "setting", "device", "os", "browser",
    "screen_px_width", "os_density", "os_width_dp",
    "css_device_pixel_ratio", "css_screen_width", "css_inner_width",
    "css_px_per_dp", "text_16px_computed", "long_text_height", "apple_system_body_px",
]


def read_jsonl(path: pathlib.Path) -> list[dict]:
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text().splitlines() if line.strip()]


def main(run: pathlib.Path) -> None:
    web = {}
    for r in read_jsonl(run / "web-reports.jsonl"):
        if r.get("innerWidth", 0) > 0:
            web[r.get("label", "")] = r  # last valid report wins

    rows = []
    for n in read_jsonl(run / "android-native.jsonl"):
        w = web.get(n["label"])
        if not w:
            continue
        density = n["densityDpi"] / 160
        width_dp = n["widthPx"] / density
        rows.append({
            "platform": "Android",
            "setting": SETTINGS.get(n["label"], n["label"]),
            "device": f'{n["model"]} (emulator)',
            "os": f'API {n["sdk"]}',
            "browser": f'Chrome {n["chrome"]}',
            "screen_px_width": n["widthPx"],
            "os_density": round(density, 4),
            "os_width_dp": round(width_dp, 1),
            "css_device_pixel_ratio": w["devicePixelRatio"],
            "css_screen_width": w["screenWidth"],
            "css_inner_width": w["innerWidth"],
            "css_px_per_dp": round(w["devicePixelRatio"] / density, 3),
            "text_16px_computed": w["text16ComputedPx"],
            "long_text_height": w["longTextHeight"],
            "apple_system_body_px": "",
        })
    for n in read_jsonl(run / "ios-native.jsonl"):
        w = web.get(n["label"])
        if not w:
            continue
        rows.append({
            "platform": "iOS",
            "setting": SETTINGS.get(n["label"], n["label"]),
            "device": f'{n["deviceType"]} (simulator)',
            "os": n["runtime"],
            "browser": "Safari",
            "screen_px_width": n["widthPx"],
            "os_density": "",   # not readable without an app; see checks/units/README.md
            "os_width_dp": "",
            "css_device_pixel_ratio": w["devicePixelRatio"],
            "css_screen_width": w["screenWidth"],
            "css_inner_width": w["innerWidth"],
            "css_px_per_dp": "",
            "text_16px_computed": w["text16ComputedPx"],
            "long_text_height": w["longTextHeight"],
            "apple_system_body_px": w["appleSystemBodyPx"],
        })

    out = run / "units-summary.csv"
    with out.open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=COLUMNS)
        writer.writeheader()
        writer.writerows(rows)
    print(f"{len(rows)} rows -> {out}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(pathlib.Path(sys.argv[1]))
