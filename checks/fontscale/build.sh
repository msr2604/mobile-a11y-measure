#!/usr/bin/env bash
# Build the fontscale check app. Usage: checks/fontscale/build.sh  -> checks/fontscale/build/fontscale.apk
exec "$(dirname "$0")/../../lib/build-apk.sh" "$(dirname "$0")" fontscale
