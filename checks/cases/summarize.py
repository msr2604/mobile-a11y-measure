"""Build cases.md for one run of the test cases, and check that every planted fault is really there.

Usage: python3 checks/cases/summarize.py [--check] results/cases/<run>

A run on an emulator and a Simulator gets cases.md. Any other run (real phones, TalkBack walked by
focus, one platform only) gets speech.md: what was said, without the listening judgement, which was
made for the emulator and Simulator pair. With --check it only checks the planted faults and writes nothing.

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
CHANGING = {4, 7, 8, 9, 10, 11, 12}  # the cases the scripts press or tick (CHANGING in android.sh)


def rows(path: Path) -> list[dict]:
    return [json.loads(line) for line in path.read_text().splitlines() if line.strip()]


def first(run: Path, *names: str) -> Path | None:
    """The first of these files that the run has: a walk by gesture or by focus, a Simulator or an iPhone."""
    return next((run / name for name in names if (run / name).exists()), None)


def load(run: Path) -> dict[int, dict]:
    """What each case said and exposed, per platform. A platform the run doesn't cover stays empty."""
    out = {n: {"android": {}, "ios": {}} for n in range(1, 16)}
    walk = first(run, "android-talkback.json", "android-talkback-focus.json")
    if walk:
        load_android(run, walk, out)
    if first(run, "ios-exposed.jsonl", "iphone-exposed.jsonl"):
        load_ios(run, out)
    return out


def load_android(run: Path, walk: Path, out: dict[int, dict]) -> None:
    talkback = json.loads(walk.read_text())["cases"]
    for n in out:
        c = talkback[str(n)]
        # A walk by gesture saves "doubleTap" and "adjust"; a walk by focus saves "activate" and "afterIncrease".
        out[n]["android"] = {"said": c["arrive"][0], "change": c.get("doubleTap", c.get("activate")),
                             "adjust": c.get("adjust", c.get("afterIncrease")),
                             # 8192 is Android's CONTENT_CHANGE_TYPE_CHECKED
                             "checked event": any("changes=8192" in e for e in c.get("events", [])),
                             "back": (c.get("back") or [None])[0], "scan": []}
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


def load_ios(run: Path, out: dict[int, dict]) -> None:
    for n in out:
        out[n]["ios"] = {"scan": []}
    for e in rows(first(run, "ios-exposed.jsonl", "iphone-exposed.jsonl")):
        c = out[int(e["id"][4:])]["ios"]
        if e["when"] == "increase":
            c["moved"] = e["value"] != c["before"]["value"]
        else:
            c["before" if e["when"] == "start" else "after"] = e
    now = None
    for line in first(run, "ios-voiceover.tsv", "iphone-voiceover.tsv").read_text().splitlines()[1:]:
        when, said = line.split("\t")
        m = re.search(r"\bCase (\d+)$", said)
        if m:
            now = int(m[1])
        elif now and "End of list" not in said:
            out[now]["ios"]["said" if when == "before" else "back"] = IOS_HINT.sub("", said)
    for line in first(run, "ios-audit.tsv", "iphone-audit.tsv").read_text().splitlines():
        f = line.split("\t")
        if len(f) == 3 and f[1].startswith("case"):
            out[int(f[1][4:])]["ios"]["scan"].append("error")


def check(d: dict[int, dict]) -> None:
    """The planted fault, and nothing else, is what each control exposes, on each platform the run covers."""
    a = {n: d[n]["android"] for n in d}
    i = {n: d[n]["ios"] for n in d}
    name = lambda x: x["description"] or x["text"]
    kind = lambda x: x["class"].rsplit(".", 1)[1]
    state = lambda x: (x["checkable"], x["checked"])
    both = ("before", "after")
    android = {
        "1 named": lambda: name(a[1]["before"]) == "Delete",
        "2 no name": lambda: not name(a[2]["before"]),
        "3 hint, no name": lambda: not name(a[3]["before"]) and a[3]["before"]["actionLabels"],
        "4 name stays": lambda: name(a[4]["after"]) == "Mute",
        "5, 6 no role": lambda: all(kind(a[n]["before"]) == "TextView" and a[n]["before"]["clickable"] for n in (5, 6)),
        "7 state changes": lambda: state(a[7]["before"]) == (True, False) and state(a[7]["after"]) == (True, True),
        "8, 9 no state": lambda: all(not a[n][w]["checkable"] and not a[n][w]["stateDescription"] for n in (8, 9) for w in both),
        "10 state stuck": lambda: state(a[10]["after"]) == (True, False),
        "11, 12 state right": lambda: all(state(a[n]["after"]) == (True, True) for n in (11, 12)),
        "11 sends the event, 12 doesn't": lambda: a[11]["checked event"] and not a[12]["checked event"],
        "13 moves": lambda: a[13]["moved"],
        "14 no value, but moves": lambda: a[14]["accepted"] and a[14]["before"]["range"] is None and not a[14]["before"]["stateDescription"],
        "15 value, doesn't move": lambda: a[15]["before"]["range"] == 60 and not a[15]["moved"],
    }
    ios = {
        "1 named": lambda: i[1]["before"]["label"] == "Delete",
        "2 no name": lambda: not i[2]["before"]["label"],
        "3 hint, no name": lambda: not i[3]["before"]["label"] and i[3]["before"]["hint"],
        "4 name stays": lambda: i[4]["after"]["label"] == "Mute",
        "5, 6 no role": lambda: all(i[n]["before"]["traits"] == ["staticText"] for n in (5, 6)),
        "7 state changes": lambda: i[7]["before"]["value"] == "0" and i[7]["after"]["value"] == "1",
        "8, 9 no state": lambda: all(not i[n][w]["value"] and "selected" not in i[n][w]["traits"] for n in (8, 9) for w in both),
        "10 state stuck": lambda: i[10]["after"]["value"] == "0",
        "11, 12 state right": lambda: all(i[n]["after"]["value"] == "1" for n in (11, 12)),
        "13 moves": lambda: i[13]["moved"],
        "14 no value": lambda: not i[14]["before"]["value"],
        "15 value, doesn't move": lambda: i[15]["before"]["value"] == "60%" and not i[15]["moved"],
    }
    covered = [(label, checks) for label, checks, data in (("Android", android, a[1]), ("iOS", ios, i[1])) if data]
    if not covered:
        sys.exit("no results for the cases in this folder")
    bad = [f"{label} {k}" for label, checks in covered for k, ok in checks.items() if not ok()]
    if bad:
        sys.exit("not as planted: " + "; ".join(bad))


def device_line(text: str) -> str:
    """ "iPhone-16e (iPhone), iOS-27-2-1" -> "iPhone 16e (iPhone), iOS 27.2.1" """
    return re.sub(r"(?<=\d)-(?=\d)", ".", text).replace("-", " ")


def write_speech(run: Path, d: dict[int, dict], cases: list[dict]) -> None:
    """speech.md: what the screen readers said in this run, with no judgement of it."""
    q = lambda s: f"“{s}”" if s else "nothing"
    several = lambda said: " / ".join(q(s) for s in said) if said else "nothing"
    out = ["# Fifteen sample controls: what was said in this run", ""]
    walk = first(run, "android-talkback.json", "android-talkback-focus.json")
    voiceover = first(run, "ios-voiceover.tsv", "iphone-voiceover.tsv")
    if walk:
        meta = json.loads(walk.read_text())["meta"]
        out += [f"Android: {meta['device']}, {meta['os']}, TalkBack {meta['version']}."
                + (f" The walk: {meta['method']}." if meta.get("method") else ""), ""]
    if voiceover:
        out += [f"iOS: {device_line(voiceover.read_text().splitlines()[0].split(chr(9))[1])}.", ""]
    head, rule = ["Case", "Control", "Built as"], 3
    if walk:
        head += ["TalkBack, on arriving", "TalkBack, when used", "TalkBack, coming back"]
    if voiceover:
        head += ["VoiceOver, on arriving", "VoiceOver, read after use"]
    out += ["| " + " | ".join(head) + " |", "|" + "---|" * len(head)]
    for c in cases:
        x, y = d[c["n"]]["android"], d[c["n"]]["ios"]
        row = [str(c["n"]), c["control"], c["built"]]
        if walk:
            used = x["change"] if x["change"] is not None else x["adjust"]
            row += [q(x["said"]), "–" if used is None else several(used), q(x["back"]) if x["back"] else "–"]
        if voiceover:
            row += [q(y.get("said")), q(y["back"]) if c["n"] in CHANGING and y.get("back") else "–"]
        out.append("| " + " | ".join(row) + " |")
    out += ["", "\"When used\" is the press or tick for cases 4 and 7 to 12, and one step up for the sliders, cases 13 to 15. "
            "On iOS those controls were tapped with VoiceOver off and then read; the sliders' step was checked "
            "in the exposed properties, not in speech. Usage hints are left out.", ""]
    (run / "speech.md").write_text("\n".join(out))
    print(f"wrote {run / 'speech.md'}")


def main(run: Path, check_only: bool) -> None:
    cases = json.loads((HERE / "cases.json").read_text())
    d = load(run)
    check(d)
    if check_only:
        print(f"{run}: as planted")
        return
    # "By listening" in cases.json was judged from a gesture walk on an emulator and a Simulator, so only that pair gets it.
    if not ((run / "android-talkback.json").exists() and (run / "ios-voiceover.tsv").exists()):
        write_speech(run, d, cases)
        return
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
    args = [arg for arg in sys.argv[1:] if arg != "--check"]
    if len(args) != 1:
        sys.exit(__doc__)
    main(Path(args[0]), check_only="--check" in sys.argv[1:])
