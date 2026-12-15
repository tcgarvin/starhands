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

### Venues: `tools/art_src/v4/undertow.py`
Your port's painting code goes in this new file (import helpers from v3/v4 modules as cinder.py
does; copy small helpers into your file rather than editing shared ones). Running
`python3 tools/art_src/v4/undertow.py` writes three paintings and their jsons into
`game/art/rooms/` (names below, from `game/data/locations/undertow.json`), each 216x264 with its own
band backing in y240..263 in the port's band colours (quiet and flat; code draws the buttons), and
`{feet, crowd, lanes}` (+ `windows` where ships are drawn into open sky/water). Social is size
"full" (4-5 feet spots, player first); ships and trade are "mixed" (2 feet spots, lanes for
background crowd specks as you see fit). People are drawn by code at the feet spots: imply staff
and regulars by their things, don't paint figures (tiny distant silhouettes are fine).
The ships venue shows our ship: look at how cinder.py and venues.py paint the Foundry Dray
(the old "tug"; game/art/ships/dray/), keep her recognisable, a new drawing of her is fine.

### Port from space: `tools/art_src/space/port_undertow.txt` and `port_undertow_front.txt`
Hand-drawn letter grids, **256 wide x 224 tall**, letters from `tools/art_src/space/key.txt`
ONLY (it now covers every Spacehands 96 colour; do not add letters). Same format and rules as the
station-scale redraw (`brief_big_common.md`), at 256 wide from the start: the berth face on the
LEFT (x roughly 0-45), structure running off the top, bottom and right edges (never seen whole);
our berth mouth centre at about y=112 noted `# bay x y` and `# inside x`; four more berths at other
heights, each `# berth x y` (mouth centre; a real 48x19 ship sits there half in), left EMPTY but
plainly in use (lit, numbered, gear); scale cues (1-2 px windows in long rows, fine repeated
detail varied by hand). Front layer: only what passes over a moored ship at EVERY berth, the rest
'.'. Check: `python3 tools/art_src/ships/grid.py tools/art_src/space port_undertow port_undertow_front`
(both ok), then LOOK at `tools/art_src/space/preview/port_undertow.png` and critique it. Your .py
also exports `game/art/space/port_undertow.png` and `port_undertow_front.png` from the grids (palette
from game/core/palette.gd; alpha fully on or off) and writes `docs/art/undertow/docking.png`
(empty, and a Dray at the bay with the front over her, plus one at another berth, 4x).

### Guide lights: `tools/art_src/motion/port_undertow/` (and `port_undertow_front/` if needed)
Read `docs/animation.md` and `tools/art_src/motion/port_cinder/` (props.json, astra_out.md).
Every berth's guide lights pulse on a shared clock "undertow_bay", staggered between berths; one or
two tiny, rare signs of life deep in the structure, in your port's character. Build with
`python3 tools/art_src/motion/motion.py build port_undertow` and fix everything it prints.

## Checks before you finish
- `tools/art_lint.sh game/art/rooms game/art/space` passes (palette only, no partial alpha).
- Metrics per venue (`tools/art_src/v4/metrics.py` style) against the quality bar: a floor, not a
  goal; value hierarchy and one focal point matter more.
- LOOK at every painting at 1x, 4x, a quarter size and in greyscale (render into /tmp with
  tools/art_src/v3/pix.py). Run `python3 tools/art_src/v4/location_review.py undertow` and look at
  `docs/art/undertow/review.png`: at a quarter size in colour, nobody may mistake your venues for
  another port's same slot (Brassmoor, Kettle, Sunstead, Cinder, and any new port already in
  game/art/rooms). Its greyscale mean must differ clearly from the same slot elsewhere, as the
  register's key light says.
- Write `tools/art_src/v4/undertow/astra_out.md`: per painting the prop list with sizes, the light
  sources, the metrics, the bay/inside/berth numbers, and what you'd like Tim or Claude to look at.
  Keep your final message a short summary.

## Your port: Undertow (id `undertow`)

A town on the sea floor of an ocean world, entered through a flooded lock. Divers, listeners, quiet
families. It makes rations (kelp and fish). Everything is under kilometres of water: pressure,
quiet, slow light, condensation, the hum of pumps, and huge things passing overhead.

- **Primary ramp BLUE (ABYSS ORBIT BLUE SKY)**, owned by nobody else. **Secondary NEBULA (NEBULA
  COBALT PERIWINKLE LAVENDER)**. **Accent LIME (FERN ACID LIME CHARTREUSE)**: bioluminescence,
  kelp, a few lamps. Not navy (Brassmoor owns NAVY + BRASS), not violet (Bellweather), not the
  ICE/CYAN of Kettle's windows; no brass, no domes or tanks (Kettle), no glass vaults (Sunstead).
- **Shape family: droplets, scallops and hanging lobes.** Rooms are lobes hung from above or
  bulging out like drops; scalloped edges on canopies, shelves and hulls; droplet lamps; hanging
  kelp and cables in lobed bundles; nothing angular where a curve-and-drop will do. (Brassmoor
  owns big curves and rings: Undertow's curves are small, repeated, pendant, scalloped.)
- **Key light: dim blue light rippling down through water; the dimmest port after Cinder.** Caustic
  ripples on floors and walls (patterns of thin bright SKY/PERIWINKLE lines), shafts of light from
  above fading downwards, LIME glows from lamps and living things. Overall value low, but clearly
  above Cinder Cut's.
- **Outside:** kelp forests, enormous passing shadows (something whale-sized, only its silhouette),
  drifting particles, and far above, the surface, through which **the Chimes** (five eclipsing
  moons in a chain, thin PEACH/APRICOT crescents) can be glimpsed, wobbling. Show water in every
  venue (a viewport, a lock, a tube).
- Band skin: ORBIT and COBALT (see `game/data/locations/undertow.json` skin).

### 1. The Listening Room (social): `undertow_listening.png` + `.json`, size "full"
A quiet lounge built around hydrophones: brass-free, scallop-shelled listening horns or trumpets
hanging from the ceiling on cables, headsets on hooks, a big viewport onto the kelp with a huge
shadow passing, low cushioned benches in lobes, a hot-kelp-tea pot, a chalk log of "what we heard"
(whale song tallies), droplet lamps glowing LIME, condensation runs. The hanging horns are the focus.
Feet: 4 or 5 spots, crowd entries, player first.

### 2. The Lock (ships): `undertow_lock.png` + `.json`, size "mixed"
A flooded lock draining round the hull: the Dray sits in a lock chamber as the water drains away
(a waterline partway down her hull, run-off streaming from her, puddles and drips), scalloped lock
gates, a pump house with a big valve wheel, a gauge, divers' gear racks (helmets, fins), a lock
keeper's lit window. Not a gantry, hose booms, landing pads or rail cradle. Above: the lock's
outer gate as a big window onto the sea (give it a `windows` entry if real ships should appear
in the water, using the water colours as "sky"; keep that water pure where they're drawn). Feet:
2 spots; lanes for divers on a gallery.

### 3. The Tubes (trade): `undertow_tubes.png` + `.json`, size "mixed"
Pneumatic goods tubes from the seabed: a wall of glassy tubes in lobed bundles coming down from
above and up from the floor, capsules (drop-shaped canisters) arriving in a receiving cup, a
sorter's counter, a slate of prices (FUEL, RATIONS, PARTS, ORE, CROPS), dried kelp bales and fish
in crates, a capsule mid-tube. Not a crane, hatch, sacks or assay. Feet: 2 spots.

### 4. The port from space
The planet ports are no exception to the berth-face rule: you see the town's berths, not a planet.
Show the town's lock face on the sea floor, from the water: five flooded lock mouths (the bay and
four berths) set in a scalloped wall of hanging lobed habitats, each lock lit with LIME guide
lamps, numbered; above, the lobes hang from a great arch of rock or a cable canopy, kelp rising
past the right edge, a big dim shadow overhead; the sea floor at the bottom edge. Water everywhere
is the background inside the picture (ABYSS, with ripples of ORBIT), but the outer void of the NAV
picture is still drawn by code, so keep the structure solid to every edge as the others do. Key
light: dim from above, rippling; lamps LIME.
