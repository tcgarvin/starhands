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

### Venues: `tools/art_src/v4/bellweather.py`
Your port's painting code goes in this new file (import helpers from v3/v4 modules as cinder.py
does; copy small helpers into your file rather than editing shared ones). Running
`python3 tools/art_src/v4/bellweather.py` writes three paintings and their jsons into
`game/art/rooms/` (names below, from `game/data/locations/bellweather.json`), each 216x264 with its own
band backing in y240..263 in the port's band colours (quiet and flat; code draws the buttons), and
`{feet, crowd, lanes}` (+ `windows` where ships are drawn into open sky/water). Social is size
"full" (4-5 feet spots, player first); ships and trade are "mixed" (2 feet spots, lanes for
background crowd specks as you see fit). People are drawn by code at the feet spots: imply staff
and regulars by their things, don't paint figures (tiny distant silhouettes are fine).
The ships venue shows our ship: look at how cinder.py and venues.py paint the Foundry Dray
(the old "tug"; game/art/ships/dray/), keep her recognisable, a new drawing of her is fine.

### Port from space: `tools/art_src/space/port_bellweather.txt` and `port_bellweather_front.txt`
Hand-drawn letter grids, **256 wide x 224 tall**, letters from `tools/art_src/space/key.txt`
ONLY (it now covers every Spacehands 96 colour; do not add letters). Same format and rules as the
station-scale redraw (`brief_big_common.md`), at 256 wide from the start: the berth face on the
LEFT (x roughly 0-45), structure running off the top, bottom and right edges (never seen whole);
our berth mouth centre at about y=112 noted `# bay x y` and `# inside x`; four more berths at other
heights, each `# berth x y` (mouth centre; a real 48x19 ship sits there half in), left EMPTY but
plainly in use (lit, numbered, gear); scale cues (1-2 px windows in long rows, fine repeated
detail varied by hand). Front layer: only what passes over a moored ship at EVERY berth, the rest
'.'. Check: `python3 tools/art_src/ships/grid.py tools/art_src/space port_bellweather port_bellweather_front`
(both ok), then LOOK at `tools/art_src/space/preview/port_bellweather.png` and critique it. Your .py
also exports `game/art/space/port_bellweather.png` and `port_bellweather_front.png` from the grids (palette
from game/core/palette.gd; alpha fully on or off) and writes `docs/art/bellweather/docking.png`
(empty, and a Dray at the bay with the front over her, plus one at another berth, 4x).

### Guide lights: `tools/art_src/motion/port_bellweather/` (and `port_bellweather_front/` if needed)
Read `docs/animation.md` and `tools/art_src/motion/port_cinder/` (props.json, astra_out.md).
Every berth's guide lights pulse on a shared clock "bellweather_bay", staggered between berths; one or
two tiny, rare signs of life deep in the structure, in your port's character. Build with
`python3 tools/art_src/motion/motion.py build port_bellweather` and fix everything it prints.

## Checks before you finish
- `tools/art_lint.sh game/art/rooms game/art/space` passes (palette only, no partial alpha).
- Metrics per venue (`tools/art_src/v4/metrics.py` style) against the quality bar: a floor, not a
  goal; value hierarchy and one focal point matter more.
- LOOK at every painting at 1x, 4x, a quarter size and in greyscale (render into /tmp with
  tools/art_src/v3/pix.py). Run `python3 tools/art_src/v4/location_review.py bellweather` and look at
  `docs/art/bellweather/review.png`: at a quarter size in colour, nobody may mistake your venues for
  another port's same slot (Brassmoor, Kettle, Sunstead, Cinder, and any new port already in
  game/art/rooms). Its greyscale mean must differ clearly from the same slot elsewhere, as the
  register's key light says.
- Write `tools/art_src/v4/bellweather/astra_out.md`: per painting the prop list with sizes, the light
  sources, the metrics, the bay/inside/berth numbers, and what you'd like Tim or Claude to look at.
  Keep your final message a short summary.

## Your port: Bellweather (id `bellweather`)

A floating town in a gas giant's upper air, high above the thunderheads. Riggers and weather
traders; it makes fuel (condensate wrung out of the clouds). It hangs from gas envelopes and is held
into the wind like a kite: everything is tethered, trimmed and fluttering.

- **Primary ramp VIOLET (GRAPE INDIGO VIOLET AMETHYST)**, owned by nobody else. **Secondary STEEL
  (STEEL HAZE MIST PALE)**. **Accent SAND (DUNE SAND PARCHMENT BONE)**, for sailcloth highlights,
  rope and signal flags. Not navy (Brassmoor), not blue-water (Undertow owns BLUE + NEBULA), no
  brass fittings, no round portholes, no domes or tanks (Kettle), no glass vaults (Sunstead).
- **Shape family: tapered kite sails and trailing pennants.** Long tapering triangles, sails and
  fins canted into the wind, pennants and streamers, guy lines and stays drawn as long thin
  diagonals, light open lattice decks. Things are pointed and taut, never round or heavy.
- **Key light: lavender sunset at floor level, bright silhouettes.** The sun is low, level with
  the deck, behind things: sails and rigging read as bright-edged silhouettes against a glowing
  AMETHYST/PALE horizon band, with the top of the sky deepening to GRAPE. Light comes from the
  side and below, not from above. Overall value: middle; brighter than Brassmoor and Kettle,
  darker than Sunstead.
- **Outside:** thunderheads far BELOW (towering cloud tops, lightning flickering inside one),
  weather balloons on long lines, other sails of the town fading into haze. The open air is the
  place's soul: show it in every venue.
- Band skin: INDIGO and MIST (see `game/data/locations/bellweather.json` skin).

### 1. The Bandstand (social): `bellweather_bandstand.png` + `.json`, size "full"
A wind-powered organ on an open-sided bandstand at the edge of the deck: pipes of different lengths
fed by a wind scoop or sail, pennants on its crown, a canvas canopy tight on stays, benches, a
rail with the sunset and the clouds beyond, a tea urn or a kettle of weather-tea, a music stand,
coats flapping on pegs, tether cleats in the deck. The organ is the focal point.
Feet: 4 or 5 spots, crowd entries (facing, action), player first.

### 2. The Mast (ships): `bellweather_mast.png` + `.json`, size "mixed"
A windward mast with tether collars: ships ride moored to a tall mast at their bow, swung by the
wind, tethered by collars and lines. Not a gantry berth (Brassmoor), not hose booms (Kettle), not
pads among planters (Sunstead), not a rail cradle in rock (Cinder). The Dray rides at the collar,
lines taut; a rigger's bosun chair on a line; the mast's ladder and spreaders with pennants; deck
edge with cleats and a winch. Open sky above and around: give it a `windows` entry where the sky
is pure, and keep that sky pure VOID only where real ships may be drawn (as cinder_mouth.json),
else the sunset and clouds. Feet: 2 spots; lanes for riggers on a catwalk.

### 3. Weather Market (trade): `bellweather_market.png` + `.json`, size "mixed"
Stalls under snapping awnings on a lattice deck: tapered awnings straining on their lines, a slate
of prices (FUEL, RATIONS, PARTS, ORE, CROPS) hung from a spar, barometers and wind gauges for sale,
condensate jugs (the fuel), crates lashed down, a weather vane, pennants. Not a crane, not a hatch,
not sacks and scales, not an assay office. Feet: 2 spots.

### 4. The port from space
The town from its own sky: at this scale the berth face is a long rank of mooring masts or tethered
spars standing out from the town's edge, each with a tether collar where a ship rides bow-in
(the bay and four berths), lit collar lights; behind them, tiers of open decks hung under great
tapered sail-envelopes, rigging, pennants, a few 1 px windows; cloud tops below, at the bottom
edge, lit lavender. It runs off the top (more envelopes), bottom (hanging decks and cloud) and
right. Key light: the low sun from the left at deck height, so the left edges glow AMETHYST/PALE
and the rest sits in VIOLET/GRAPE silhouette.
