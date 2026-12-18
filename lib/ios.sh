# shellcheck shell=bash
# Shared helpers for the iOS checks. Source it: . "$HERE/../../lib/ios.sh"
# Env: IOS_DEVICE picks the Simulator (name or UDID). Default: the one booted Simulator.

# shellcheck source=common.sh
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# Print IOS_DEVICE, or the UDID of the booted Simulator when exactly one is booted.
ios_device() {
  [ -z "${IOS_DEVICE:-}" ] || { echo "$IOS_DEVICE"; return 0; }
  local booted
  booted=$(xcrun simctl list devices booted | grep -Eo '[0-9A-F]{8}-[0-9A-F-]{27}' || true)
  [ "$(printf '%s\n' "$booted" | grep -c .)" -eq 1 ] \
    || die "set IOS_DEVICE to a Simulator name or UDID (see: xcrun simctl list devices)"
  echo "$booted"
}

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

# Find a paired physical iPhone by name or UDID. Prints "UDID MODEL iOS-VERSION",
# e.g. "00008140-… iPhone-16e iOS-27-2-1". Prints nothing if there's no match.
phone_lookup() {
  local tmp; tmp=$(mktemp)
  xcrun devicectl list devices --json-output "$tmp" >/dev/null 2>&1 || true
  python3 -I -c '
import json, sys
want, path = sys.argv[1:3]
try:
    devices = json.load(open(path))["result"]["devices"]
except (OSError, ValueError, KeyError):
    devices = []
for d in devices:
    hw, dp = d.get("hardwareProperties", {}), d.get("deviceProperties", {})
    if hw.get("reality") != "physical":
        continue
    if want in (hw.get("udid"), dp.get("name")):
        print(hw["udid"], hw.get("marketingName", "iPhone").replace(" ", "-"),
              "iOS-" + dp.get("osVersionNumber", "unknown").replace(".", "-"))
' "$1" "$tmp"
  rm -f "$tmp"
}
