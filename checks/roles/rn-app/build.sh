#!/usr/bin/env bash
# Build the React Native roles app.
# Usage: build.sh apk|ios-sim  -> prints the APK or .app path
#        build.sh version      -> prints the toolkit version, for the result file
# Generates a fresh project in build/ with the React Native CLI, then adds our App.tsx.
# The first build downloads about 1 GB of packages.
set -euo pipefail
export LANG="${LANG:-en_US.UTF-8}" LC_ALL="${LC_ALL:-en_US.UTF-8}"  # CocoaPods needs UTF-8
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
HERE="$(cd "$(dirname "$0")" && pwd)"
RN_VERSION="${RN_VERSION:-0.89.1}"
RN_CLI="${RN_CLI:-21.1.2}"
OUT="$HERE/../build/rn-app"
prepare() {
  mkdir -p "$(dirname "$OUT")"
  [ -d "$OUT/android" ] || (cd "$(dirname "$OUT")" && npx --yes "@react-native-community/cli@$RN_CLI" init RolesRN \
    --directory rn-app --package-name measure.roles.rn --version "$RN_VERSION" --skip-git-init --install-pods false) >&2
  cp "$HERE/App.tsx" "$OUT/App.tsx"
  cd "$OUT"
}
case "${1:-}" in
  # The version in the generated project if there is one, so a cached build can't be mislabelled.
  version) if [ -f "$OUT/package.json" ]; then
             echo "React Native $(sed -nE 's/.*"react-native": *"[^0-9]*([0-9.]+)".*/\1/p' "$OUT/package.json" | head -1)"
           else echo "React Native $RN_VERSION"; fi ;;
  # Release build so the JS bundle is inside the APK (no Metro server); signed with the debug key.
  apk) prepare; (cd android && ./gradlew --quiet assembleRelease -PreactNativeArchitectures=arm64-v8a) >&2 \
       && echo "$OUT/android/app/build/outputs/apk/release/app-release.apk" ;;
  ios-sim) prepare; (cd ios && pod install >/dev/null) && xcodebuild -workspace ios/RolesRN.xcworkspace -scheme RolesRN \
       -configuration Release -sdk iphonesimulator -derivedDataPath build/ios CODE_SIGNING_ALLOWED=NO -quiet >&2 \
       && echo "$OUT/build/ios/Build/Products/Release-iphonesimulator/RolesRN.app" ;;
  *) echo "usage: build.sh apk|ios-sim|version" >&2; exit 2 ;;
esac
