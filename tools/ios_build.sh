#!/usr/bin/env bash
# Export the Godot project to Xcode and build a signed iOS debug app.
# Usage: tools/ios_build.sh [destination-id]   (default: this Mac)
set -euo pipefail
source "$(dirname "$0")/env.sh"
DEST="${1:-$MAC_DEST_ID}"
mkdir -p "$BUILD/ios"
"$GODOT" --headless --path "$GAME" --export-debug "iOS" "$BUILD/ios/Spacehands.ipa" 2>&1 | grep -E 'ERROR' && exit 1 || true
xcodebuild -project "$BUILD/ios/Spacehands.xcodeproj" -scheme Spacehands -configuration Debug \
  -destination "id=$DEST" -derivedDataPath "$BUILD/dd" \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration -quiet build
echo "$BUILD/dd/Build/Products/Debug-iphoneos/Spacehands.app"
