#!/usr/bin/env bash
# Build the iOS app for "My Mac (Designed for iPhone)".
# Launching it outside Xcode is blocked by Gatekeeper ("damaged" error for a
# hand-made wrapper), so launch with Xcode's Run button on the My Mac destination:
#   open build/ios/Spacehands.xcodeproj   then Run (Cmd-R).
set -euo pipefail
source "$(dirname "$0")/env.sh"
"$(dirname "$0")/ios_build.sh" "$MAC_DEST_ID"
