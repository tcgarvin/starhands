# Dev loop

| Script | What it does | Needs |
|---|---|---|
| `tools/test.sh` | Runs `game/tests/test_*.gd` headless; non-zero exit on failure | nothing |
| `tools/snapshot.sh [scene] [frames]` | Renders frames to `build/snapshots/` for visual checks | nothing |
| `tools/ios_build.sh [dest-id]` | Godot → Xcode project → signed debug build | Xcode, signing |
| `tools/ios_mac.sh` | iOS build for this Mac; launch with Xcode Run (My Mac) | Xcode |
| `tools/ios_device.sh` | Build, install and launch on Tim's iPhone | phone connected, unlocked |

Tests extend `TestCase` (`game/tests/test_case.gd`) and define `test_*` methods.
The iOS Simulator does not work with Godot 4.8's stock export templates.
