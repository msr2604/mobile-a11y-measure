#!/usr/bin/env bash
# Build the React Native roles app. Usage: build.sh apk|ios-sim
# Generates a fresh project in build/ with the React Native CLI (pinned below), then adds our App.tsx.
set -euo pipefail
export LANG="${LANG:-en_US.UTF-8}" LC_ALL="${LC_ALL:-en_US.UTF-8}"  # CocoaPods needs UTF-8
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
HERE="$(cd "$(dirname "$0")" && pwd)"
RN_VERSION="${RN_VERSION:-0.89.1}"
OUT="$HERE/../build/rn-app"
mkdir -p "$(dirname "$OUT")"
[ -d "$OUT/android" ] || (cd "$(dirname "$OUT")" && npx --yes @react-native-community/cli@latest init RolesRN \
  --directory rn-app --package-name measure.roles.rn --version "$RN_VERSION" --skip-git-init --install-pods false)
cp "$HERE/App.tsx" "$OUT/App.tsx"
cd "$OUT"
case "${1:-apk}" in
  # Release build so the JS bundle is inside the APK (no Metro server); signed with the debug key.
  apk) (cd android && ./gradlew --quiet assembleRelease -PreactNativeArchitectures=arm64-v8a) \
       && echo "$OUT/android/app/build/outputs/apk/release/app-release.apk" ;;
  ios-sim) (cd ios && pod install >/dev/null) && xcodebuild -workspace ios/RolesRN.xcworkspace -scheme RolesRN \
       -configuration Release -sdk iphonesimulator -derivedDataPath build/ios CODE_SIGNING_ALLOWED=NO -quiet \
       && echo "$OUT/build/ios/Build/Products/Release-iphonesimulator/RolesRN.app" ;;
  *) echo "usage: build.sh apk|ios-sim" >&2; exit 2 ;;
esac
