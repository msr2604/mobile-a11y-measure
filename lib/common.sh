# shellcheck shell=bash
# Helpers shared by all checks. Sourced by lib/android.sh and lib/ios.sh.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

die() { echo "$*" >&2; exit 1; }
usage() { echo "usage: $*" >&2; exit 2; }

# Print one JSON object from key value pairs; values that look like numbers stay numbers.
json_row() {
  python3 -I -c '
import json, re, sys
a = sys.argv[1:]
num = lambda v: (float(v) if "." in v else int(v)) if re.fullmatch(r"-?\d+(\.\d+)?", v) else v
print(json.dumps({k: num(v) for k, v in zip(a[::2], a[1::2])}))' "$@"
}

# Save what a run was made on, as <run-folder>/<platform>-device.json. Scripts call this last, so a
# failed run can't relabel results that are already in the folder.
# Args: run-folder platform key value...   Use save_android_device or save_ios_device.
save_device() {
  mkdir -p "$1"
  json_row platform "$2" "${@:3}" date "$(date -u +%FT%TZ)" > "$1/$2-device.json"
}

# Start lib/serve.py in the background, saving page reports to <report-file>.
# Sets SERVER_PID; the caller's EXIT trap must call stop_server.
PORT="${PORT:-8791}"
start_server() { # report-file
  python3 "$ROOT/lib/serve.py" "$1" "$PORT" >/dev/null 2>&1 &
  SERVER_PID=$!
  sleep 1
  kill -0 "$SERVER_PID" 2>/dev/null || die "lib/serve.py did not start (is port $PORT in use? set PORT=)"
}
stop_server() {
  [ -n "${SERVER_PID:-}" ] || return 0
  kill "$SERVER_PID" 2>/dev/null || true
  wait "$SERVER_PID" 2>/dev/null || true
}

# Wait (up to 30 s) until the server has saved a NEW report with this label.
# Args: report-file label lines-already-there. Older lines can't match.
wait_for_report() {
  for _ in $(seq 1 30); do
    # awk reads to the end, so a long file can't end the pipe early and look like "no report"
    awk -v skip="$3" -v want="\"label\": ?\"$2\"" 'NR > skip && $0 ~ want { found = 1 } END { exit !found }' "$1" 2>/dev/null && return 0
    sleep 1
  done
  return 1
}

# Number of lines in a file, 0 if it doesn't exist yet.
lines() { if [ -f "$1" ]; then wc -l < "$1" | tr -d ' '; else echo 0; fi; }
