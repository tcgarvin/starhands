#!/usr/bin/env bash
# Render N frames of a scene on the desktop and save PNGs.
# Usage: tools/snapshot.sh [scene=res://main.tscn] [frames=60] [outdir=build/snapshots] [-- user args]
# Example: tools/snapshot.sh res://main.tscn 10 build/snapshots/kit -- --screen=kit --no-save
set -euo pipefail
source "$(dirname "$0")/env.sh"
SCENE="${1:-res://main.tscn}"; FRAMES="${2:-60}"; OUT="${3:-$BUILD/snapshots}"
shift $(( $# < 3 ? $# : 3 ))
[ "${1:-}" = "--" ] && shift
USER_ARGS=("$@")
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"   # Godot runs from game/, so the path must be absolute
find "$OUT" -maxdepth 1 -name 'frame*.png' -delete
# Godot can abort on exit after a movie run; the frames are already written.
"$GODOT" --path "$GAME" --write-movie "$OUT/frame.png" --fixed-fps 60 --quit-after "$FRAMES" "$SCENE" ${USER_ARGS[@]+-- "${USER_ARGS[@]}"} >/dev/null 2>&1 || true
ls "$OUT" | tail -1 | sed "s#^#$OUT/#"
