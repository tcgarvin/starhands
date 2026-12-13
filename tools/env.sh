# Shared settings for the dev-loop scripts.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
GAME="$ROOT/game"
BUILD="$ROOT/build"
BUNDLE_ID="com.tcgarvin.spacehands"
IPHONE_UDID="${IPHONE_UDID:-00008110-001174912EDA201E}"
MAC_DEST_ID="${MAC_DEST_ID:-00008132-001C69220221801C}"  # "My Mac (Designed for iPhone)" from xcodebuild -showdestinations
