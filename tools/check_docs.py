"""Check the Markdown docs against the repo.

Usage: python3 tools/check_docs.py

Fails if a link or <img> points at a file that doesn't exist, or if screen-reader speech
quoted in a doc (anything in “curly quotes”) isn't in the roles or cases results word for word.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LINK = re.compile(r"\]\(([^)\s]+)\)|<img[^>]+src=\"([^\"]+)\"")
SPEECH = re.compile(r"“([^”]+)”")


def docs() -> list[Path]:
    skip = {".git", "build", "node_modules", "results"}
    return [md for md in ROOT.rglob("*.md") if not skip & set(md.parts)]


def heard() -> str:
    """Everything the screen readers said in the roles walks the docs quote (2026-12-26 and later), as one text."""
    runs = [p for p in (ROOT / "results/roles").iterdir() if p.name >= "2026-12-26" and (p / "talkback.md").exists()]
    said = []
    apple = sorted((ROOT / "results/roles").glob("*/apple-*-voiceover.json"))  # walks of Apple's own apps, any run
    for f in {*(f for run in runs for reader in ("talkback", "voiceover") for f in run.glob(f"*-{reader}.json")), *apple}:
        walk = json.loads(f.read_text())
        if "steps" in walk:  # a walk; the state check's files are added below
            for stop in [walk["launch"], walk.get("top", [])] + [s["said"] for s in walk["steps"]]:
                said += stop
    # ... and in the runs that tick the checkbox (checks/roles/<platform>.sh <run-folder> <app> state).
    said += [f.read_text() for f in sorted((ROOT / "results/roles").glob("*/*-state-*"))]
    # ... and in the runs of the 15 test cases.
    said += [f.read_text() for name in ("*/android-talkback*.json", "*/*-voiceover.tsv") for f in sorted((ROOT / "results/cases").glob(name))]
    return "\n".join(said).replace("\n", " ")


def main() -> int:
    bad, speech = [], heard()
    for md in docs():
        text = md.read_text()
        for m in LINK.finditer(text):
            target = (m.group(1) or m.group(2)).split("#")[0]
            if target and not re.match(r"[a-z]+:", target) and not (md.parent / target).exists():
                bad.append(f"{md.relative_to(ROOT)}: missing file {target}")
        for quote in SPEECH.findall(text):
            if quote.replace("\n", " ") not in speech:
                bad.append(f"{md.relative_to(ROOT)}: not in the results: “{quote}”")
    print("\n".join(bad) or "docs ok")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
