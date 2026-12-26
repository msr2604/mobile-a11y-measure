"""Build talkback.md, voiceover.md and state.md for one run folder of the roles check.

Usage: python3 checks/roles/summarize.py results/roles/<run>

talkback.md and voiceover.md: reads every <app>-talkback.json and <app>-voiceover.json in the
folder and writes one table per screen reader: a row per control, a column per app, and in each
cell exactly what the screen reader said. Every app uses the same labels, so a stop is matched
to its control by the label in the speech. Usage hints ("Double-tap to toggle") are left out;
the JSON has them.

state.md: reads the files of the checkbox state check (<app>-nodes-before.jsonl,
<app>-state-talkback.json, <app>-state-voiceover.tsv) and writes what each app exposes for the
checkbox and what is said when it is ticked and unticked.

Writes only the tables it has files for. Exits with an error if the folder has none.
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


CHECKBOX = "Email updates"  # the control the state check ticks


def android_exposed(nodes: pathlib.Path) -> str:
    """What the checkbox exposes on Android. Its name can sit on a child, as in Compose."""
    rows = [json.loads(line) for line in nodes.read_text().splitlines() if line.startswith("{")]
    for i, node in enumerate(rows):
        if CHECKBOX in (node["text"], node["description"]):
            box = node if node["checkable"] else rows[i - 1]
            if not box["checkable"]:
                sys.exit(f"{nodes}: no checkable control named {CHECKBOX}")
            state = f', state "{box["stateDescription"]}"' if box["stateDescription"] else ""
            return f"checked = {str(box['checked']).lower()}{state}"
    sys.exit(f"{nodes}: {CHECKBOX} not found")


def state_table(run: pathlib.Path) -> str:
    said = lambda lines: f"“{lines[0]}”" if lines else "nothing"
    out = []
    android = [(title, run / f"{app}-nodes-before.jsonl", run / f"{app}-state-talkback.json") for app, title in APPS["talkback"]]
    android = [(title, nodes, json.loads(walk.read_text())) for title, nodes, walk in android if walk.exists()]
    if android:
        meta = android[0][2].get("meta", {})
        where = f"TalkBack {meta['version']}, {meta['os']}, {meta['device']}" if meta else "TalkBack"
        out += [f"**Android** ({where}). The checkbox starts unticked and is double-tapped twice.", "",
                "| App | Exposed before | Said on arrival | Said when ticked | Said when unticked |", "|---|---|---|---|---|"]
        out += [f"| {title} | {android_exposed(nodes)} | {said(w['arrive'])} | {said(w['doubleTap1'])} | {said(w['doubleTap2'])} |"
                for title, nodes, w in android]
    ios = [(title, run / f"{app}-state-voiceover.tsv") for app, title in APPS["voiceover"]]
    ios = [(title, [line.split("\t")[1:] for line in tsv.read_text().splitlines()]) for title, tsv in ios if tsv.exists()]
    if ios:
        device = run / "ios-device.json"
        where = "VoiceOver, {os}, {device} ({kind})".format(**json.loads(device.read_text())) if device.exists() else "VoiceOver"
        out += ([""] if out else []) + [
            f"**iOS** ({where}). The checkbox is tapped with VoiceOver off, then read with VoiceOver on, so speech at the moment of change isn't tested.", "",
            "| App | Exposed before | Exposed when ticked | Read when ticked | Read when unticked |", "|---|---|---|---|---|"]
        for title, lines in ios:
            got = {step: text for step, text in lines if CHECKBOX in text}
            value = lambda step: re.search(r"value=(.*) selected=", got[f"expose {step}"])[1] or "no value"
            speech = lambda step: "“" + HINT.sub("", got[f"speech {step}"]) + "”"
            out.append(f"| {title} | {value('start')} | {value('tick1')} | {speech('tick1')} | {speech('tick2')} |")
    return "\n".join(["# Ticking a checkbox: what each app exposes and what is said", ""] + out) + "\n" if out else ""


def main(run: pathlib.Path) -> None:
    wrote = False
    for name, text in [(reader, table(run, reader)) for reader in APPS] + [("state", state_table(run))]:
        if text:
            (run / f"{name}.md").write_text(text)
            print(f"wrote {run / f'{name}.md'}")
            wrote = True
    if not wrote:
        sys.exit(f"nothing to summarize in {run}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(pathlib.Path(sys.argv[1]))
