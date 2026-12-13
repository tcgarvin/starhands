#!/usr/bin/env bash
# Check PNGs against the palette: every opaque pixel must be a palette colour,
# and alpha must be fully on or fully off.
# Usage: tools/art_lint.sh [png or dir ...]   (default: game/art and build/snapshots)
set -euo pipefail
source "$(dirname "$0")/env.sh"
ARGS=("$@")
[ ${#ARGS[@]} -eq 0 ] && ARGS=("$GAME/art" "$BUILD/snapshots")
FILES=()
for a in "${ARGS[@]}"; do
  if [ -d "$a" ]; then a="$(cd "$a" && pwd)"; while IFS= read -r f; do FILES+=("$f"); done < <(find "$a" -name '*.png'); 
  elif [ -f "$a" ]; then FILES+=("$(cd "$(dirname "$a")" && pwd)/$(basename "$a")"); fi
done
[ ${#FILES[@]} -eq 0 ] && { echo "art_lint: no PNGs"; exit 0; }
exec "$GODOT" --headless --path "$GAME" --script res://tools/art_lint.gd -- "${FILES[@]}"
