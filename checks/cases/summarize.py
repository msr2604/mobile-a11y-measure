"""Build cases.md for one run of the test cases, and check that every planted fault is really there.

Usage: python3 checks/cases/summarize.py results/cases/<run>

Speech, exposed properties and scan results come from the raw files. How each control was built
("built" in cases.json: correct, planted fault or open case) is by design. What a tester could tell
by listening alone ("listen") is one person's judgement; the speech is printed beside it.
Exits with an error if a control doesn't expose what its case says it should.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
IOS_HINT = re.compile(r"\s*(Double tap to .*|Swipe up or down .*)$")
# Every checkbox in the app has the same name, so this warning is about the test screen, not the case.
SCREEN_ONLY = {"DuplicateSpeakableTextCheck"}


def rows(path: Path) -> list[dict]:
    return [json.loads(line) for line in path.read_text().splitlines() if line.strip()]


def load(run: Path) -> dict[int, dict]:
    talkback = json.loads((run / "android-talkback.json").read_text())["cases"]
    out = {n: {"android": {"said": talkback[str(n)]["arrive"][0], "change": talkback[str(n)].get("doubleTap"),
                           "adjust": talkback[str(n)].get("adjust"),
                           # 8192 is Android's CONTENT_CHANGE_TYPE_CHECKED
                           "checked event": any("changes=8192" in e for e in talkback[str(n)].get("events", [])),
                           "back": (talkback[str(n)].get("back") or [None])[0], "scan": []},
               "ios": {"scan": []}} for n in range(1, 16)}
    for when in ("before", "after"):
        for node in rows(run / f"android-nodes-{when}.jsonl"):
            m = re.search(r"/case(\d+)$", node["id"] or "")
            if m:
                out[int(m[1])]["android"][when] = node
    for s in rows(run / "android-sliders.jsonl"):
        out[int(s["id"][4:])]["android"].update(moved=s["before"] != s["after"], accepted=s["accepted"])
    for s in rows(run / "android-scan.jsonl"):
        if s.get("id") and s["check"] not in SCREEN_ONLY:
            out[int(s["id"].rsplit("case", 1)[1])]["android"]["scan"].append(s["type"].lower())
    exposed = rows(run / "ios-exposed.jsonl")
    for e in exposed:
        c = out[int(e["id"][4:])]["ios"]
        if e["when"] == "increase":
            c["moved"] = e["value"] != c["before"]["value"]
        else:
            c["before" if e["when"] == "start" else "after"] = e
    now = None
    for line in (run / "ios-voiceover.tsv").read_text().splitlines()[1:]:
        when, said = line.split("\t")
        m = re.search(r"\bCase (\d+)$", said)
        if m:
            now = int(m[1])
        elif now and "End of list" not in said:
            out[now]["ios"]["said" if when == "before" else "back"] = IOS_HINT.sub("", said)
    for line in (run / "ios-audit.tsv").read_text().splitlines():
        f = line.split("\t")
        if len(f) == 3 and f[1].startswith("case"):
            out[int(f[1][4:])]["ios"]["scan"].append("error")
    return out


def check(d: dict[int, dict]) -> None:
    """The planted fault, and nothing else, is what each control exposes."""
    a = {n: d[n]["android"] for n in d}
    i = {n: d[n]["ios"] for n in d}
    name = lambda x: x["description"] or x["text"]
    kind = lambda x: x["class"].rsplit(".", 1)[1]
    state = lambda x: (x["checkable"], x["checked"])
    want = {
        "1 named": name(a[1]["before"]) == i[1]["before"]["label"] == "Delete",
        "2 no name": not name(a[2]["before"]) and not i[2]["before"]["label"],
        "3 hint, no name": not name(a[3]["before"]) and a[3]["before"]["actionLabels"] and not i[3]["before"]["label"] and i[3]["before"]["hint"],
        "4 name stays": name(a[4]["after"]) == i[4]["after"]["label"] == "Mute",
        "5, 6 no role": all(kind(a[n]["before"]) == "TextView" and a[n]["before"]["clickable"] and i[n]["before"]["traits"] == ["staticText"] for n in (5, 6)),
        "7 state changes": i[7]["before"]["value"] == "0" and i[7]["after"]["value"] == "1" and state(a[7]["before"]) == (True, False) and state(a[7]["after"]) == (True, True),
        "8, 9 no state": all(not a[n][w]["checkable"] and not a[n][w]["stateDescription"] and not i[n][w]["value"] and "selected" not in i[n][w]["traits"] for n in (8, 9) for w in ("before", "after")),
        "10 state stuck": state(a[10]["after"]) == (True, False) and i[10]["after"]["value"] == "0",
        "11, 12 state right": all(state(a[n]["after"]) == (True, True) and i[n]["after"]["value"] == "1" for n in (11, 12)),
        "11 sends the event, 12 doesn't": a[11]["checked event"] and not a[12]["checked event"],
        "13 moves": a[13]["moved"] and i[13]["moved"],
        "14 no value, but moves": a[14]["accepted"] and a[14]["before"]["range"] is None and not a[14]["before"]["stateDescription"] and not i[14]["before"]["value"],
        "15 value, doesn't move": a[15]["before"]["range"] == 60 and i[15]["before"]["value"] == "60%" and not a[15]["moved"] and not i[15]["moved"],
    }
    bad = [k for k, ok in want.items() if not ok]
    if bad:
        sys.exit("not as planted: " + "; ".join(bad))


def main(run: Path) -> None:
    cases = json.loads((HERE / "cases.json").read_text())
    d = load(run)
    check(d)
    meta = json.loads((run / "android-talkback.json").read_text())["meta"]
    ios = re.sub(r"(?<=\d)-(?=\d)", ".", (run / "ios-voiceover.tsv").read_text().splitlines()[0].split("\t")[1]).replace("-", " ")
    q = lambda s: f"“{s}”" if s else "nothing"
    scan = lambda s: "error" if "error" in s else "warning" if s else "no result"
    out = ["# Fifteen sample controls, checked three ways", "",
           f"Android: {meta.get('device', 'emulator')}, {meta['os']}, TalkBack {meta['version']}. iOS: {ios}.", "",
           "| Case | Control | Built as | TalkBack says | VoiceOver says | By listening (Android / iOS) | Google's checks | Apple's audit |", "|---|---|---|---|---|---|---|---|"]
    for c in cases:
        x, y = d[c["n"]]["android"], d[c["n"]]["ios"]
        out.append(f"| {c['n']} | {c['control']} | {c['built']} | {q(x['said'])} | {q(y['said'])} | {c['listen']['android']} / {c['listen']['ios']} | {scan(x['scan'])} | {scan(y['scan'])} |")
    out += ["", "## When the control is used", "", "On Android the control was double-tapped with TalkBack on. On iOS it was tapped with VoiceOver off, then read, so speech at the moment of change wasn't tested there.", "",
            "| Case | TalkBack, at the change | TalkBack, coming back | VoiceOver, read afterwards |", "|---|---|---|---|"]
    out += [f"| {n} | {q(' / '.join(d[n]['android']['change']))} | {q(d[n]['android']['back'])} | {q(d[n]['ios']['back'])} |" for n in d if d[n]["android"]["change"] is not None]
    yes = lambda v: "yes" if v else "no"
    out += ["", "For the sliders, TalkBack's own adjust gesture (swipe up) was used. On iOS the same action was called in code, so there is no speech to report.", "",
            "| Case | TalkBack, after the adjust gesture | Exposed value changed on Android | Exposed value changed on iOS |", "|---|---|---|---|"]
    out += [f"| {n} | {q(' / '.join(d[n]['android']['adjust']))} | {yes(d[n]['android']['moved'])} | {yes(d[n]['ios']['moved'])} |" for n in d if d[n]["android"]["adjust"] is not None]
    faults = [c for c in cases if c["built"] == "planted fault"]
    count = lambda f: sum(1 for c in faults if f(c))
    out += ["", f"## Totals for the {len(faults)} planted faults", "", "| Method | Android | iOS |", "|---|---|---|"]
    for label, v in (("Listening: heard on arrival", "caught"), ("Listening: heard only after using the control", "after use"), ("Listening: not heard", "missed"), ("Listening: not tested", "not tested")):
        out.append(f"| {label} | {count(lambda c: c['listen']['android'] == v)} | {count(lambda c: c['listen']['ios'] == v)} |")
    for label, v in (("Automated: error", "error"), ("Automated: warning only", "warning"), ("Automated: no result", "no result")):
        out.append(f"| {label} | {count(lambda c: scan(d[c['n']]['android']['scan']) == v)} | {count(lambda c: scan(d[c['n']]['ios']['scan']) == v)} |")
    out += ["", "\"By listening\" is one person's judgement of what a careful tester could tell from the speech, usage hints aside. The speech is next to it so you can judge for yourself. The automated checks ran once, before any control was used.", ""]
    (run / "cases.md").write_text("\n".join(out))
    print(f"wrote {run / 'cases.md'}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(Path(sys.argv[1]))
