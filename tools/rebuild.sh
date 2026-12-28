#!/usr/bin/env bash
# Rebuild every summary and figure from the saved raw results.
# It fails if a file changes, so the published tables always come from the data. CI runs it.
#
# Usage: tools/rebuild.sh
set -euo pipefail
cd "$(dirname "$0")/.."
# Runs made with earlier versions of the scripts are kept as they were (see results/README.md).
LEGACY=" units/2026-12-06 contrast/2026-12-07 roles/2026-12-17 roles/2026-12-23 "
SUMMARIES="units-summary.csv contrast.md boxes.md cases.md speech.md talkback.md voiceover.md state.md"
made() { find results docs/images -type f \( -name '*.md' -o -name '*.csv' -o -name '*.svg' \) -exec shasum {} + | sort -k2; }

before=$(made)
for script in checks/*/summarize.py; do
  check=$(basename "$(dirname "$script")")
  for run in results/"$check"/20*/; do
    run=${run%/}
    case "$LEGACY" in *" ${run#results/} "*) continue ;; esac
    # Only folders that already hold a summary: some runs cover one phone and were never summarized.
    summarized=no
    for name in $SUMMARIES; do [ -f "$run/$name" ] && summarized=yes; done
    [ "$summarized" = yes ] || continue
    python3 "$script" "$run" >/dev/null
  done
done
python3 tools/figures.py >/dev/null
after=$(made)

if [ "$before" != "$after" ]; then
  diff <(echo "$before") <(echo "$after") | awk '/^[<>]/ {print $3}' | sort -u >&2 || true
  echo "the files above changed when rebuilt from the raw data: review them, then commit" >&2
  exit 1
fi
echo "summaries and figures match the raw data"
