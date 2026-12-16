# Dev loop

| Script | What it does | Needs |
|---|---|---|
| `tools/test.sh` | Runs `game/tests/test_*.gd` headless; non-zero exit on failure | nothing |
| `tools/snapshot.sh [scene] [frames] [outdir] [-- args]` | Renders frames for visual checks, e.g. `tools/snapshot.sh res://main.tscn 6 build/snapshots/kit -- --screen=kit --no-save` | nothing |
| `tools/art_lint.sh [png/dir ...]` | Fails if any pixel is off-palette or half-transparent (default: `game/art`, `build/snapshots`) | nothing |
| `tools/ios_build.sh [dest-id]` | Godot → Xcode project → signed debug build | Xcode, signing |
| `tools/ios_mac.sh` | iOS build for this Mac; launch with Xcode Run (My Mac) | Xcode |
| `tools/ios_device.sh` | Build, install and launch on Tim's iPhone | phone connected, unlocked |

Economy calibration: `$GODOT --headless --path game --script res://tools/economy_sim.gd -- days=60 warm=30 every=10 ships=20 grow=3 crews=0 seed=1` prints every warehouse against target, how the ports grew, and what `ships` player-owned Drays earn (`grow` adds that many percent a day; `crews` works the miners). `res://tools/captain_sim.gd -- days=60 work=1 hours=0 plan=1 purse=2000` is what captaining her yourself earns.

Tests extend `TestCase` (`game/tests/test_case.gd`) and define `test_*` methods.
The iOS Simulator does not work with Godot 4.8's stock export templates.

Game user args (after `--`): `--screen=<name>` opens a screen (`title`, `port`, `aboard`, `kit`), `--no-save` uses a throwaway state, `--fresh` ignores the save.
Location screens (docs/location-screens.md): `--venue=social|ships|trade`, `--at=kettle`, `--open=goals|allwork|chart|comms|locker|buy|fleet|join`, `--tap-band=<slot>`, `--arrive` (ride a berth to the other port first), `--own=<name> --lane=<port> --away=<days> --purse=<CR>` (own a Dray and have been away; `--mine` goes aboard her, `--screen=afar` looks in on her; `--cargo=parts:10 --cast=kettle --then=<seconds> --sell=parts` captains her in that order, and `--open=trade:parts|course:kettle|route` opens her sheets), `--credits=<n>`, `--no-devbar`.
Aboard (docs: ship views): `--view=nav|ship|deck`, `--board=<ship id>` (which ship to sign on to), `--underway` (a third of the way across), `--room=<id>`.
Debug builds show a `+1H` button bottom-right that advances game time by an hour.
