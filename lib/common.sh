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

# Start tools/serve.py in the background, saving page reports to <report-file>.
# Sets SERVER_PID; the caller's EXIT trap must call stop_server.
PORT="${PORT:-8791}"
start_server() { # report-file
  python3 "$ROOT/tools/serve.py" "$1" "$PORT" >/dev/null 2>&1 &
  SERVER_PID=$!
  sleep 1
  kill -0 "$SERVER_PID" 2>/dev/null || die "tools/serve.py did not start (is port $PORT in use? set PORT=)"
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
    tail -n +"$(( $3 + 1 ))" "$1" 2>/dev/null | grep -Eq "\"label\": ?\"$2\"" && return 0
    sleep 1
  done
  return 1
}

# Number of lines in a file, 0 if it doesn't exist yet.
lines() { if [ -f "$1" ]; then wc -l < "$1" | tr -d ' '; else echo 0; fi; }
