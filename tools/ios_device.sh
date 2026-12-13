#!/usr/bin/env bash
# Build, install and launch on Tim's iPhone (must be connected/paired and unlocked).
set -euo pipefail
source "$(dirname "$0")/env.sh"
APP="$("$(dirname "$0")/ios_build.sh" "$IPHONE_UDID" | tail -1)"
xcrun devicectl device install app --device "$IPHONE_UDID" "$APP" >/dev/null
xcrun devicectl device process launch --device "$IPHONE_UDID" "$BUNDLE_ID"
