# shellcheck shell=bash
# Shared helpers for the iOS Simulator checks. Source it: . "$ROOT/lib/ios.sh"

# shellcheck source=common.sh
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# Find a simulator by name or UDID. Prints "UDID DEVICE-TYPE RUNTIME",
# e.g. "05EC… iPhone-17 iOS-27-2". Fails loudly if none or more than one match.
sim_lookup() {
  local found
  found=$(xcrun simctl list devices available -j | python3 -I -c '
import json, sys
want = sys.argv[1]
for rt, ds in json.load(sys.stdin)["devices"].items():
    for d in ds:
        if want in (d["name"], d["udid"]):
            print(d["udid"], d["deviceTypeIdentifier"].rsplit(".", 1)[-1], rt.rsplit(".", 1)[-1])
' "$1")
  [ -n "$found" ] || die "no simulator named or with UDID '$1' (see: xcrun simctl list devices)"
  [ "$(printf '%s\n' "$found" | wc -l)" -eq 1 ] || die "'$1' matches more than one simulator; pass its UDID"
  echo "$found"
}
