"""Build talkback.md and voiceover.md for one run folder of the roles check.

Usage: python3 checks/roles/summarize.py results/roles/<run>

Reads every <app>-talkback.json and <app>-voiceover.json in the folder and writes one
table per screen reader: a row per control, a column per app, and in each cell exactly what
the screen reader said. Every app uses the same labels, so a stop is matched to its control
by the label in the speech. Usage hints ("Double-tap to toggle") are left out; the JSON has them.
"""
import json
import pathlib
import re
import sys

# VoiceOver puts its usage hint in the same utterance; the tables leave it out.
HINT = re.compile(r"\s*\.?\s*(Double tap to .*|Swipe up or down with one finger.*)$")

# Control -> words that identify it in the speech (the labels on the test screen).
ITEMS = [
    ("Heading", ["Roles check"]),
    ("Button", ["Continue"]),
    ("Checkbox, unchecked", ["Email updates"]),
    ("Radio, not selected", ["Small"]),
    ("Radio, selected", ["Medium"]),
    ("Switch, on", ["Wi-Fi"]),
    ("Toggle button, off", ["Bold"]),
    ("Toggle button, on", ["Italic"]),
    ("Dropdown", ["Colour"]),
    ("Link inside text", ["Read the", "privacy policy"]),
    ("Link on its own", ["Terms of use"]),
    ("Button marked selected", ["Standard shipping"]),
    ("Custom radio, selected", ["Express shipping"]),
    ("Custom radio, not selected", ["Pickup"]),
    ("Tabs", ["Home", "Search"]),
    ("Slider at 60%", ["Brightness", "Slider", "adjustable"]),
    ("Password toggle, on", ["Show password"]),
    ("Switch, off", ["Bluetooth"]),
    ("Custom checkbox, toggle trait + selected", ["Text updates"]),
    ("Custom checkbox, button + value", ["Newsletter"]),
]
APPS = {  # file prefix -> column title, in column order
    "talkback": [("views", "Android Views"), ("compose", "Jetpack Compose"), ("flutter", "Flutter"), ("rn", "React Native")],
    "voiceover": [("uikit", "UIKit"), ("swiftui", "SwiftUI"), ("flutter", "Flutter"), ("rn", "React Native")],
}


def spoken(walk: dict) -> dict:
    """control -> list of what was said at each stop on it, in order."""
    out = {name: [] for name, _ in ITEMS}
    for said in (s["said"] for s in walk["steps"]):
        first = HINT.sub("", said[0]) if said else ""
        for name, words in ITEMS:
            if any(w.lower() in first.lower() for w in words):
                if first not in out[name]:
                    out[name].append(first)
                break
    # The heading comes first, so it may be read only on the way back to the top or as the app opens.
    name, words = ITEMS[0]
    if not out[name]:
        out[name] = [s for s in walk["top"] + walk["launch"][::-1] if any(w in s for w in words)][:1]
    return out


def table(run: pathlib.Path, reader: str) -> str:
    walks = [(title, json.loads(p.read_text())) for app, title in APPS[reader]
             if (p := run / f"{app}-{reader}.json").exists()]
    if not walks:
        return ""
    cols = [(title, spoken(w)) for title, w in walks]
    meta = walks[0][1]["meta"]
    pretty = lambda v: re.sub(r"(?<=\d)-(?=\d)", ".", v).replace("-", " ")  # "iOS-27-2" -> "iOS 27.2"
    heads = [w["meta"]["toolkit"] if w["meta"]["toolkit"].startswith(t) else t for t, w in walks]
    lines = [f"{meta['screenReader']} {meta.get('version', '')}".strip() + f", {pretty(meta['os'])}, {pretty(meta['device'])}.",
             "", "| Control | " + " | ".join(heads) + " |", "|---|" + "---|" * len(cols)]
    for name, _ in ITEMS:
        cells = [" / ".join(f"“{s}”" for s in col[name]).replace("\n", " ") or "–" for _, col in cols]
        if any(c != "–" for c in cells):
            lines.append(f"| {name} | " + " | ".join(cells) + " |")
    extra = run / f"flutter-linkurl-{reader}.json"
    if extra.exists():
        said = spoken(json.loads(extra.read_text()))["Link on its own"]
        lines += ["", "Flutter, when the link on its own is given a `linkUrl`: " + " / ".join(f"“{s}”" for s in said) + "."]
    return "\n".join(lines) + "\n"


def main(run: pathlib.Path) -> None:
    for reader in APPS:
        text = table(run, reader)
        if text:
            (run / f"{reader}.md").write_text(text)
            print(f"wrote {run / f'{reader}.md'}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(pathlib.Path(sys.argv[1]))
