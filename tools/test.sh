#!/usr/bin/env bash
# Everything CI checks, in one command. Needs no phone, emulator or Simulator.
#
# Usage: tools/test.sh      (needs python3, node and shellcheck)
set -euo pipefail
cd "$(dirname "$0")/.."
step() { echo "== $*"; }

step "shell scripts parse and pass shellcheck"
scripts=()
while IFS= read -r f; do [ -f "$f" ] && scripts+=("$f"); done < <(git ls-files -co --exclude-standard '*.sh')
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

step "summaries and figures rebuild unchanged from the raw data"
tools/rebuild.sh

step "docs match the repo (links, quoted speech)"
python3 tools/check_docs.py

echo "all checks passed"
