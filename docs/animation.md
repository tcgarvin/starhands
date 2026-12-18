# Animation: the motion layer

Agreed with Tim, 14 Dec 2026 (strategy doc: https://claude.ai/artifact/Up6mvLgrsLPDM6qTsKFDAG).

## Rules

- Substantially all art gets gentle motion: DECK rooms, port venues, the SHIP plan, NAV, port exteriors.
- Subtle by default. The workshop fan and the background walkers are the bar. No hard budget and no
  reduce-motion switch: if a scene gets too busy, we change it together.
- Declarative first. A painting's moving parts are data in a sidecar, reacting to state through simple
  rules. Custom code only where it can't be helped (walkers, which real ships pass a window, live screens
  like the helm monitor).
- Every moving pixel is hand-drawn by Astra; code only times, places and chooses.
- No character equipment animation for now.

## How it works

`game/ui/motion.gd`. A painting's sidecar is `game/art/motion/<painting>.json` (+ its `.png` strip
atlas), where `<painting>` is the path under `art/rooms` or `art/ships` without the extension
(`brassmoor_noodles`, `dray/deck_helm`). RoomView loads it for any painting, named or by texture.

Each prop: `id`, `at` (painting pixels), `size`, `frames`, `src` (atlas offset), and behaviour:

| key | meaning |
|---|---|
| `play` | `loop`, `pingpong`, or `now_and_then` (one pass somewhere in each `every` slot, else `rest`) |
| `ms` | frame time, or a list per frame (holds) |
| `every` | `[min, max]` seconds between passes for `now_and_then` |
| `when` | `{key: value}` the state must match, e.g. `{"powered": true}`, `{"alert": true}`, `{"mining": true}` |
| `clock` | a shared clock name: props on it keep in step (alert lamps pulse together, across rooms) |
| `layer` | `back` (behind people, default) or `front` (over them) |
| `rest` | frame between passes; `-1` shows nothing |

Variants (a screen off / idle / active) are props at the same spot with different `when`.

State is a plain dictionary: the scene's own facts over the shared `Motion.world`. RoomView sets
`powered` from its power; screens call `room.set_state(key, value)`. Hull art (NAV `nav`, SHIP
`top`/`plan`) gets `underway` and `wash`, her engine wash level 0-5 (ShipView.wash_level: 0 moored or
not yet making way, then x1-2, x2-5, x5-15, x15-40, x40+ of robot speed, eased by the way she has
gathered, so she climbs through them casting off). Each hull draws `wash_1`..`wash_5` behind her
nozzles (negative `at`), a glow at 1 growing to a rocket plume with shock diamonds at 5 (Tim, 18 Dec). Red alert is just
`Motion.world.alert = true`: art that has an alarm lamp declares a prop with `when: {alert: true}`; art
without one ignores it. The clock runs on frame time, so `tools/snapshot.sh` captures real motion.

## Making art for it

`tools/art_src/motion/motion.py`:

1. `crop <painting> <prop> x y w h` writes `<prop>.base.txt`, the painting's pixels as letters (key.txt).
2. Astra draws `<prop>.txt` (`w h frames`, then the frames; `.` = painting shows through; baked-in
   motion such as still steam must be painted back to background in every frame) and `props.json`.
3. `build <painting>` checks and packs into `game/art/motion/`.
4. Review: `tools/snapshot.sh ... ` then `python3 tools/art_src/motion/gif.py <frames> <out.gif>`; Tim
   sees a GIF before it ships.

## The custom parts (kept few)

- **Walkers** (`game/ui/specks.gd`): people strolling a painting's lanes, from `World.crowd`.
- **Passing ships** (`World.sightings_aboard`, `World.sightings_port`): one service, a pure function of
  galaxy time. Aboard, real crossings with other ships on her lane (overtaking, overtaken, oncoming),
  sampled per 2-minute window with a draw that's the same for both ships of a pair, so both decks see
  each other at the same moment (about 3 to 4 an hour). At a port, its real departures and arrivals,
  sampled. NAV draws them in `ship_view.gd`; a painting's windows (notes `"windows": [{"rect", "sky"}]`,
  e.g. the Brassmoor docks arch) draw them in `game/ui/traffic.gd`, behind every non-sky pixel. A
  hull's `far.png` is its distant look in windows (falls back to `nav.png`).
- **Live screens** such as the helm scope (`bridge_fx.gd`).

Dev: `--next-sighting` skips to just before the next ship passes; `--alert`; `--room=<id>` aboard.
