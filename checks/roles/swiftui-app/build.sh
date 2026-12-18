#!/usr/bin/env bash
# Build the SwiftUI roles app for the iOS Simulator with swiftc (no Xcode project).
# Usage: build.sh  -> prints the .app path
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="$(cd "$HERE/.." && pwd)/build/RolesSwiftUI.app"
IOS="${IOS:-27.0}"
rm -rf "$APP" && mkdir -p "$APP"
xcrun -sdk iphonesimulator swiftc -parse-as-library -O -target "arm64-apple-ios$IOS-simulator" \
  "$HERE/RolesSwiftUI.swift" -o "$APP/RolesSwiftUI"
cat > "$APP/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>measure.roles.swiftui</string>
  <key>CFBundleExecutable</key><string>RolesSwiftUI</string>
  <key>CFBundleName</key><string>RolesSwiftUI</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleSupportedPlatforms</key><array><string>iPhoneSimulator</string></array>
  <key>MinimumOSVersion</key><string>$IOS</string>
  <key>UIDeviceFamily</key><array><integer>1</integer></array>
  <key>UILaunchScreen</key><dict/>
</dict></plist>
PLIST
codesign -s - "$APP" 2>/dev/null
echo "$APP"
