# shellcheck shell=bash
# Helpers shared by all checks. Sourced by lib/android.sh and lib/ios.sh.

die() { echo "$*" >&2; exit 1; }

# Print one JSON object from key value pairs; values that look like numbers stay numbers.
json_row() {
  python3 -I -c '
import json, re, sys
a = sys.argv[1:]
num = lambda v: (float(v) if "." in v else int(v)) if re.fullmatch(r"-?\d+(\.\d+)?", v) else v
print(json.dumps({k: num(v) for k, v in zip(a[::2], a[1::2])}))' "$@"
}

# Wait (up to 30 s) until tools/serve.py has saved a NEW report with this label.
# Args: report-file label lines-already-there. Older lines can't match.
wait_for_report() {
  for _ in $(seq 1 30); do
    tail -n +"$(( $3 + 1 ))" "$1" 2>/dev/null | grep -Eq "\"label\": ?\"$2\"" && return 0
    sleep 1
  done
  return 1
}

# Number of lines in a file, 0 if it doesn't exist yet.
lines() { if [ -f "$1" ]; then wc -l < "$1" | tr -d ' '; else echo 0; fi; }
