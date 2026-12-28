#!/usr/bin/env bash
# Everything CI checks, in one command. Needs no phone, emulator or Simulator.
#
# Usage: tools/test.sh      (needs python3, node and shellcheck)
set -euo pipefail
cd "$(dirname "$0")/.."
step() { echo "== $*"; }

step "shell scripts parse and pass shellcheck"
# In a git checkout, the tracked and new scripts. In a downloaded archive, every script outside build folders.
list_scripts() {
  if git rev-parse --git-dir >/dev/null 2>&1; then git ls-files -co --exclude-standard '*.sh'
  else find . -name '*.sh' -not -path '*/build/*' -not -path '*/node_modules/*' -not -path '*/Pods/*' | sed 's|^\./||'; fi
}
scripts=()
while IFS= read -r f; do [ -f "$f" ] && scripts+=("$f"); done < <(list_scripts)
[ "${#scripts[@]}" -gt 0 ] || { echo "found no shell scripts" >&2; exit 1; }
for f in "${scripts[@]}"; do bash -n "$f"; done
shellcheck -x "${scripts[@]}"

step "shared helpers behave"
(
  # shellcheck source=../lib/android.sh
  . lib/android.sh
  [ "$(json_row a x n 37 f 1.0 v 1.2.3)" = '{"a": "x", "n": 37, "f": 1.0, "v": "1.2.3"}' ]
  [ "$(lines /nonexistent)" = 0 ]
  [ "$(max_density 1080 2400 420)" = 540 ]
  rc=0; (usage "x <y>") 2>/dev/null || rc=$?; [ "$rc" = 2 ]
  tmp=$(mktemp -d)
  save_device "$tmp" android device Pixel os "Android 17"
  python3 -c 'import json, sys; d = json.load(open(sys.argv[1])); assert (d["platform"], d["device"]) == ("android", "Pixel") and d["date"].endswith("Z")' "$tmp/android-device.json"
  rm -rf "$tmp"
)

step "Python and Node parse"
python3 -m py_compile tools/*.py lib/*.py checks/*/*.py
for f in lib/*.mjs checks/*/*.mjs; do node --check "$f"; done

step "result folders keep the contract"
python3 tools/check_results.py
python3 - <<'PY'
import sys
sys.path.insert(0, "tools")
from check_results import platform_of
want = {"android-talkback-focus.json": "android", "rn-talkback.json": "android", "ios-voiceover.tsv": "ios",
        "uikit-voiceover.json": "ios", "iphone-voiceover.tsv": "iphone", "uikit-voiceover-iphone.json": "iphone",
        "cases.md": None}
got = {name: platform_of(name) for name in want}
assert got == want, got
PY

step "every saved run of the test cases has its planted faults"
for run in results/cases/20*/; do python3 checks/cases/summarize.py --check "${run%/}" >/dev/null; done

step "summaries and figures rebuild unchanged from the raw data"
tools/rebuild.sh

step "docs match the repo (links, quoted speech)"
python3 tools/check_docs.py

echo "all checks passed"
