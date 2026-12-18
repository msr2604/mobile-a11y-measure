"""Turn the log of a VoiceOver walk into a result file.

Usage: python3 checks/roles/parse-voiceover.py <log> <out.json> <app> <toolkit>

The UI test in ios-app/ prints one line per stop: VOROLE<TAB>step<TAB>speech
("start" is the speech when the app opens, "top" the first item read again after stepping
away and back, "3+" a hint VoiceOver added after a pause at step 3). ios.sh adds one
VOMETA<TAB>device<TAB>os<TAB>xcode line. The test stops when VoiceOver repeats
itself, so repeated stops at the end are dropped.
"""
import datetime
import json
import sys


def main(log: str, out: str, app: str, toolkit: str) -> None:
    meta = {"screenReader": "VoiceOver", "app": app, "toolkit": toolkit,
            "method": "XCUIDevice.voiceOverService moveForward(), one call per step",
            "date": datetime.datetime.now(datetime.timezone.utc).date().isoformat()}
    launch, top, steps = [], [], []
    for line in open(log, encoding="utf-8", errors="replace"):
        kind, *f = line.rstrip("\r\n").split("\t")
        if kind == "VOMETA" and len(f) == 3:
            meta.update(device=f[0], os=f[1], xcode=f[2])
        elif kind == "VOROLE" and len(f) >= 2:
            step, said = f[0], " ".join(f[1:]).strip()
            if step == "start":
                launch.append(said)
            elif step == "top":
                top.append(said)
            elif step.endswith("+"):
                steps[-1]["said"].append(said)
            else:
                steps.append({"step": int(step), "said": [said]})
    while len(steps) > 1 and steps[-1]["said"] == steps[-2]["said"]:
        steps.pop()
    if not steps:
        sys.exit("no VOROLE lines in the log")
    with open(out, "w", encoding="utf-8") as f:
        json.dump({"meta": meta, "launch": launch, "top": top, "steps": steps}, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print(len(steps), "steps")


if __name__ == "__main__":
    if len(sys.argv) != 5:
        sys.exit(__doc__)
    main(*sys.argv[1:])
