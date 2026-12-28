# shellcheck shell=bash
# Shared helpers for the Android checks. Source it: . "$HERE/../../lib/android.sh"
# Env: ADB (default: adb on PATH, else the macOS SDK one); ANDROID_SERIAL picks the device.

# shellcheck source=common.sh
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

ADB="${ADB:-$(command -v adb || echo "$HOME/Library/Android/sdk/platform-tools/adb")}"
adb() { "$ADB" "$@"; }
dev() { "$ADB" shell "$@" | tr -d '\r'; }          # device shell, without CRs

# Wait (up to 3 minutes) for the device and for Android to finish booting.
wait_boot() {
  adb get-state >/dev/null 2>&1 || die "no Android device (start an emulator, or set ANDROID_SERIAL)"
  for _ in $(seq 1 90); do
    [ "$(dev getprop sys.boot_completed 2>/dev/null)" = 1 ] && return 0
    sleep 2
  done
  die "the Android device did not finish booting"
}

# Build a check's android-app/ and install it. Args: check-folder name
install_app() {
  local apk
  apk=$("$ROOT/lib/build-apk.sh" "$1" "$2") || die "build failed: $2"
  adb install -r "$apk" >/dev/null
}

# Start <package>/.MainActivity fresh and print the last JSON line it logs under <tag>.
# Fails after 15 s with no report.
launch_and_read() { # package tag
  local pkg=$1 tag=$2 line=""
  dev am force-stop "$pkg"
  adb logcat -c
  dev am start -W -n "$pkg/.MainActivity" >/dev/null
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

# Version name of an installed package, e.g. pkg_version com.android.chrome
pkg_version() { dev dumpsys package "$1" | awk -F= '/versionName/ && !v {v=$2} END {print v}'; }

# Keep the screen on: a phone left alone goes to sleep, and a sleeping phone shows no app to read.
wake() { dev input keyevent KEYCODE_WAKEUP >/dev/null; }

# True on an emulator, false on a real phone.
is_emulator() { case "$(dev getprop ro.hardware)" in ranchu | goldfish*) return 0 ;; *) return 1 ;; esac; }

# Save what the run was made on to <run-folder>/android-device.json. Call it after the results are in place.
# Args: run-folder [key value]...   The extra pairs name the tools used, e.g. chrome 145.0.7632.26
save_android_device() {
  local kind=phone
  ! is_emulator || kind=emulator
  save_device "$1" android device "$(dev getprop ro.product.model)" kind "$kind" \
    os "Android $(dev getprop ro.build.version.release)" sdk "$(dev getprop ro.build.version.sdk)" \
    build "$(dev getprop ro.build.id)" "${@:2}"
}

# Find mweb-talkover, which drives TalkBack: next to this repo, or where TALKOVER points. Exports TALKOVER.
require_talkover() {
  export TALKOVER="${TALKOVER:-$ROOT/../mweb-talkover}"
  [ -f "$TALKOVER/src/android/backend.js" ] \
    || die "mweb-talkover not found at $TALKOVER (git clone https://github.com/msr2604/mweb-talkover next to this repo, or set TALKOVER)"
}
talkover_version() { git -C "$TALKOVER" describe --tags --always; }
talkback_version() { pkg_version com.google.android.marvin.talkback; }

# Nodes (lib/android-nodes) reads what every control on screen exposes, from outside the app.
#   nodes_install            build it and put it on the device
#   nodes [click <name>|...] run it; see Nodes.java for the commands
#   nodes_remove             take it off the device; safe in an EXIT trap
export NODES_DEX=/data/local/tmp/nodes.dex
nodes_install() { adb push "$("$ROOT/lib/android-nodes/build.sh")" "$NODES_DEX" >/dev/null; }
nodes() { adb shell "CLASSPATH=$NODES_DEX app_process / Nodes $*"; }
nodes_remove() { adb shell rm -f "$NODES_DEX" >/dev/null 2>&1 || true; }

# Device facts for result rows: "model sdk build-id".
device_info() { echo "$(dev getprop ro.product.model | tr ' ' '-') $(dev getprop ro.build.version.sdk) $(dev getprop ro.build.id)"; }

# Put display and text settings back to their defaults. Safe to call from an EXIT trap.
reset_display() {
  dev wm density reset >/dev/null 2>&1 || true
  dev settings put system font_scale 1.0 >/dev/null 2>&1 || true
}
