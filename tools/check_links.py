"""Fail if a Markdown file links or points an <img> at a repo file that doesn't exist.

Usage: python3 tools/check_links.py
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LINK = re.compile(r"\]\(([^)\s]+)\)|<img[^>]+src=\"([^\"]+)\"")


def main() -> int:
    bad = []
    for md in ROOT.rglob("*.md"):
        if any(part in (".git", "build", "node_modules") for part in md.parts):
            continue
        for m in LINK.finditer(md.read_text()):
            target = (m.group(1) or m.group(2)).split("#")[0]
            if not target or re.match(r"[a-z]+:", target):
                continue  # in-page anchor or external URL
            if not (md.parent / target).exists():
                bad.append(f"{md.relative_to(ROOT)}: {target}")
    print("\n".join(bad) or "all links ok")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
