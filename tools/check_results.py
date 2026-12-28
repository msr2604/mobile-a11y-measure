"""Check that result folders keep the contract in results/README.md.

Usage: python3 tools/check_results.py

Every run folder: file names are lower case, and each *.json and *.jsonl file parses.
Run folders dated 2026-12-26 or later also say what they ran on: android-device.json,
ios-device.json (Simulator) or iphone-device.json (a real iPhone), with at least platform, device,
kind, os and date. A folder needs at least one, and one for each platform its file names show.
Earlier runs are kept as they were.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CONTRACT_SINCE = "2026-12-26"
NAME = re.compile(r"[a-z0-9][a-z0-9.+-]*")
DEVICE_KEYS = {"platform", "device", "kind", "os", "date"}
# Which platform a result file belongs to, from its name. The first pattern that matches wins,
# so iphone-voiceover.tsv belongs to the iPhone and not to the Simulator.
PLATFORM = [(re.compile(r"^android-|-talkback\.json$|-nodes-(before|after)\.jsonl$|-events\.txt$"), "android"),
            (re.compile(r"^iphone-|-iphone\.json$"), "iphone"),
            (re.compile(r"^ios-|-voiceover\.(json|tsv)$"), "ios")]


def platform_of(name: str) -> str | None:
    return next((plat for pattern, plat in PLATFORM if pattern.search(name)), None)


def problems(run: Path) -> list[str]:
    bad = []
    for f in sorted(p for p in run.iterdir() if p.is_file()):
        if not NAME.fullmatch(f.name) and f.name != "NOTES.md":
            bad.append(f"{f}: file names are lower case letters, digits, dots and dashes")
        try:
            if f.suffix == ".json":
                json.loads(f.read_text())
            elif f.suffix == ".jsonl":
                [json.loads(line) for line in f.read_text().splitlines() if line.strip()]
        except ValueError as e:
            bad.append(f"{f}: not valid JSON ({e})")
    if run.name >= CONTRACT_SINCE:
        names = [p.name for p in run.iterdir()]
        platforms = sorted({plat for plat in map(platform_of, names) if plat})
        devices = sorted(run.glob("*-device.json"))
        if not any(d.name in {"android-device.json", "ios-device.json", "iphone-device.json"} for d in devices):
            bad.append(f"{run}: no android-device.json, ios-device.json or iphone-device.json")
        for platform in platforms:
            if not (run / f"{platform}-device.json").exists():
                bad.append(f"{run}: has {platform} results but no {platform}-device.json")
        for device in (d for d in devices if d.name.split("-")[0] in {"android", "ios", "iphone"}):
            try:
                missing = DEVICE_KEYS - json.loads(device.read_text()).keys()
            except (ValueError, AttributeError):
                missing = DEVICE_KEYS
            if missing:
                bad.append(f"{device}: missing {', '.join(sorted(missing))}")
    return bad


def main() -> int:
    runs = sorted(p for p in (ROOT / "results").glob("*/20*") if p.is_dir())
    bad = [line.replace(f"{ROOT}/", "") for run in runs for line in problems(run)]
    print("\n".join(bad) if bad else f"results ok ({len(runs)} run folders)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
