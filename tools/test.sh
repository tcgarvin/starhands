#!/usr/bin/env bash
# Run all GDScript tests headless. Exit code is non-zero on failure.
set -euo pipefail
source "$(dirname "$0")/env.sh"
"$GODOT" --headless --path "$GAME" --import >/dev/null 2>&1 || true
exec "$GODOT" --headless --path "$GAME" --script res://tests/run_tests.gd
