# Brief for Astra: a new port of the Sound (15 Dec 2026)

You are the pixel artist. You painted Cinder Cut (tools/art_src/v4/cinder.py, docs/art/cinder/),
the Brassmoor, Kettle and Sunstead venues, and all four ports seen from space at station scale.
Tim asked tonight for the map to grow to ten ports and for "all the art for all those places".
This run is ONE whole new port (named below). Tim wants every location unique: its own kind of
place, palette, structures and light. Never a recolour or a crop of another port. Art and data
only; Claude reviews and wires it into the game afterwards.

Other artists are painting other new ports in this same folder at the same time. Write ONLY the
files listed under "What to make" for your port. Do not edit venues.py, rooms.py, cinder.py,
kettle.py, sunstead.py, key.txt (space or sky), ship_view.gd, any other port's files, or git.

Read first, in this order:
1. `docs/art/locations.md`: the rules, "The six of 15 Dec 2026" table (your port's column is the
   spec; ramps bend for the six: one PRIMARY ramp only you own, a SECONDARY that may recur once),
   and "The ports from space".
2. `docs/art/v4-quality-bar.md`: props per venue, materials, light, overlaps, metrics.
3. `docs/map10/README.md`: where your port sits (the Sound, the frontier beyond Kettle Reach).
4. Your own precedent: `tools/art_src/v4/cinder.py` (venue contract: 216x264, bottom anchored,
   band backing in y240..263, feet/crowd/lanes json, WINDOWS for open sky where ships are drawn),
   `docs/art/cinder/README.md`, and `tools/art_src/space/port_cinder.txt` + `big_cinder_out.md`
   + `brief_big_common.md` + `brief_big_wider.md` (the exterior format).
5. `docs/location-screens.md` (Layout): a small phone sees only y104..263, so the bottom 160 px
   must read on its own; a tall phone sees about y2..263.
6. `game/core/palette.gd` (Spacehands 96, 24 four-step ramps; RAMPS shows each ramp's names).

## What to make

### Venues: `tools/art_src/v4/<id>.py`
Your port's painting code goes in this new file (import helpers from v3/v4 modules as cinder.py
does; copy small helpers into your file rather than editing shared ones). Running
`python3 tools/art_src/v4/<id>.py` writes three paintings and their jsons into
`game/art/rooms/` (names below, from `game/data/locations/<id>.json`), each 216x264 with its own
band backing in y240..263 in the port's band colours (quiet and flat; code draws the buttons), and
`{feet, crowd, lanes}` (+ `windows` where ships are drawn into open sky/water). Social is size
"full" (4-5 feet spots, player first); ships and trade are "mixed" (2 feet spots, lanes for
background crowd specks as you see fit). People are drawn by code at the feet spots: imply staff
and regulars by their things, don't paint figures (tiny distant silhouettes are fine).
The ships venue shows our ship: look at how cinder.py and venues.py paint the Foundry Dray
(the old "tug"; game/art/ships/dray/), keep her recognisable, a new drawing of her is fine.

### Port from space: `tools/art_src/space/port_<id>.txt` and `port_<id>_front.txt`
Hand-drawn letter grids, **256 wide x 224 tall**, letters from `tools/art_src/space/key.txt`
ONLY (it now covers every Spacehands 96 colour; do not add letters). Same format and rules as the
station-scale redraw (`brief_big_common.md`), at 256 wide from the start: the berth face on the
LEFT (x roughly 0-45), structure running off the top, bottom and right edges (never seen whole);
our berth mouth centre at about y=112 noted `# bay x y` and `# inside x`; four more berths at other
heights, each `# berth x y` (mouth centre; a real 48x19 ship sits there half in), left EMPTY but
plainly in use (lit, numbered, gear); scale cues (1-2 px windows in long rows, fine repeated
detail varied by hand). Front layer: only what passes over a moored ship at EVERY berth, the rest
'.'. Check: `python3 tools/art_src/ships/grid.py tools/art_src/space port_<id> port_<id>_front`
(both ok), then LOOK at `tools/art_src/space/preview/port_<id>.png` and critique it. Your .py
also exports `game/art/space/port_<id>.png` and `port_<id>_front.png` from the grids (palette
from game/core/palette.gd; alpha fully on or off) and writes `docs/art/<id>/docking.png`
(empty, and a Dray at the bay with the front over her, plus one at another berth, 4x).

### Guide lights: `tools/art_src/motion/port_<id>/` (and `port_<id>_front/` if needed)
Read `docs/animation.md` and `tools/art_src/motion/port_cinder/` (props.json, astra_out.md).
Every berth's guide lights pulse on a shared clock "<id>_bay", staggered between berths; one or
two tiny, rare signs of life deep in the structure, in your port's character. Build with
`python3 tools/art_src/motion/motion.py build port_<id>` and fix everything it prints.

## Checks before you finish
- `tools/art_lint.sh game/art/rooms game/art/space` passes (palette only, no partial alpha).
- Metrics per venue (`tools/art_src/v4/metrics.py` style) against the quality bar: a floor, not a
  goal; value hierarchy and one focal point matter more.
- LOOK at every painting at 1x, 4x, a quarter size and in greyscale (render into /tmp with
  tools/art_src/v3/pix.py). Run `python3 tools/art_src/v4/location_review.py <id>` and look at
  `docs/art/<id>/review.png`: at a quarter size in colour, nobody may mistake your venues for
  another port's same slot (Brassmoor, Kettle, Sunstead, Cinder, and any new port already in
  game/art/rooms). Its greyscale mean must differ clearly from the same slot elsewhere, as the
  register's key light says.
- Write `tools/art_src/v4/<id>/astra_out.md`: per painting the prop list with sizes, the light
  sources, the metrics, the bay/inside/berth numbers, and what you'd like Tim or Claude to look at.
  Keep your final message a short summary.
