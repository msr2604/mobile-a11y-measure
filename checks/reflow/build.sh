#!/usr/bin/env bash
# Build the reflow check app. Usage: checks/reflow/build.sh  -> checks/reflow/build/reflow.apk
exec "$(dirname "$0")/../../lib/build-apk.sh" "$(dirname "$0")" reflow
