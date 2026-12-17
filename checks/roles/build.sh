#!/usr/bin/env bash
# Build the roles check app. Usage: checks/roles/build.sh  -> checks/roles/build/roles.apk
exec "$(dirname "$0")/../../lib/build-apk.sh" "$(dirname "$0")" roles
