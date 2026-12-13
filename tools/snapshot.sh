#!/usr/bin/env bash
# Render N frames of a scene on the desktop and save PNGs.
# Usage: tools/snapshot.sh [scene=res://main.tscn] [frames=60] [outdir=build/snapshots]
set -euo pipefail
source "$(dirname "$0")/env.sh"
SCENE="${1:-res://main.tscn}"; FRAMES="${2:-60}"; OUT="${3:-$BUILD/snapshots}"
rm -rf "$OUT"; mkdir -p "$OUT"
"$GODOT" --path "$GAME" --write-movie "$OUT/frame.png" --fixed-fps 60 --quit-after "$FRAMES" "$SCENE" >/dev/null 2>&1
ls "$OUT" | tail -1 | sed "s#^#$OUT/#"
