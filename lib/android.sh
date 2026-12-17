# shellcheck shell=bash
# Shared helpers for the Android checks. Source it: . "$ROOT/lib/android.sh"
# Env: ADB (default: adb on PATH, else the macOS SDK one); ANDROID_SERIAL picks the device.

# shellcheck source=common.sh
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

ADB="${ADB:-$(command -v adb || echo "$HOME/Library/Android/sdk/platform-tools/adb")}"
adb() { "$ADB" "$@"; }
dev() { "$ADB" shell "$@" | tr -d '\r'; }          # device shell, without CRs

# Wait for the device and for Android to finish booting.
wait_boot() {
  adb wait-for-device
  until [ "$(dev getprop sys.boot_completed 2>/dev/null)" = 1 ]; do sleep 2; done
}

# Start <package>/.MainActivity fresh and print the last JSON line it logs under <tag>.
# Fails after 15 s with no report.
launch_and_read() { # package tag
  local pkg=$1 tag=$2 line=""
  adb shell am force-stop "$pkg"
  adb logcat -c
  adb shell am start -W -n "$pkg/.MainActivity" >/dev/null
  for _ in $(seq 1 15); do
    line=$(adb logcat -d -s "$tag:I" | grep -o '{.*}' | tail -1 || true)
    [ -n "$line" ] && { echo "$line"; return 0; }
    sleep 1
  done
  return 1
}

# Density of the largest Display size step: smallest width stays 320 dp,
# capped at 1.5x the physical density. Args: width-px height-px physical-dpi
max_density() {
  local short=$(( $1 < $2 ? $1 : $2 )) d
  d=$(( short * 160 / 320 ))
  echo $(( d < $3 * 3 / 2 ? d : $3 * 3 / 2 ))
}
