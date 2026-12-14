# Brief for Astra: Cinder Cut, a new mining port

You are the pixel artist. You painted the v4 Brassmoor venues (tools/art_src/v4/venues.py) and the
ports seen from space (tools/art_src/space/port_*.txt). Tim (14 Dec 2026) wants aggressive, fresh
art where **every location is unique**: its own kind of place, palette, structures and light.
Never a recolour of Brassmoor. This run is a whole new port, Cinder Cut. Art and data only: no
game code changes (wiring it into the world comes later).

Read first, in this order:
1. `docs/art/locations.md`: the rules, and the **Cinder Cut column of the register**. That column
   is the spec. Also the Ember Veil row under Sky landmarks.
2. `docs/art/v4-quality-bar.md`: the bar (props per venue, materials, light, overlaps, metrics).
3. `tools/art_src/v4/venues.py` and `tools/art_src/v4/rooms.py`: your own helpers and the
   venue contract (216x264, bottom anchored, band in y240..263, feet/crowd/lanes, WINDOWS).
4. `docs/location-screens.md` (Layout): the small phone sees only y104..263, so the bottom 160 px
   must read on its own; a tall phone sees about y2..263.
5. `game/core/palette.gd` (Spacehands 96) and `tools/art_src/v3/ramps.py`.

## Who Cinder Cut is

A settlement inside the hollowed end of an asteroid in the belt. Miners, shift crews in hard hats,
dust on everything. It exports ore and imports everything else. **The darkest port in the game**:
no windows at all, only the cut's mouth onto the belt. Light is red work lamps, headlamps and the
white-cyan flash of cutter arcs, with deep black between.

- **Dominant ramps: DEEP (SABLE UMBER MAHOGANY MOCHA) and ASH (CHAR ASH STONE CHALK).**
- **Accent: RED (WINE CRIMSON RED ROSE)** for work lamps and their spill. **CYAN only for cutter
  arcs** (a few hot pixels, with PETROL/TEAL spill at most).
- Shared neutrals (VOID, NIGHT, SOOT, GUNMETAL, IRON) are fine as darks, but the picture must not
  read navy: Brassmoor owns NAVY + BRASS, Kettle owns ENAMEL + FLAME, Sunstead owns GREEN + YELLOW.
  No brass fittings, no round portholes, no enamel cabinets, no big curves or domes here. Small
  touches of other ramps (a tin mug, a rag, a FLAME furnace mouth in the Assay Office) are fine.
- **Shape language: jagged rock and diagonals.** Raw cut rock faces with tool marks and strata;
  shafts; timber props and iron bracing set at angles; mesh cages; ladders and chains. Straight
  lines run diagonal, not level, wherever plausible. Nothing round except lamps and wheels.
- **Light:** several red lamp pools in near-black, each lighting the rock, floor and props under
  it (two solid spill bands and a hot core, as in the quality bar); headlamp beams; one cyan arc
  flash. Overall value clearly the darkest of the ports in greyscale.

## What to make

Put all Cinder Cut painting code in a new file, **`tools/art_src/v4/cinder.py`** (import helpers
from venues.py and rooms.py; do not edit those two files, other artists are working in them
today). Running `python3 tools/art_src/v4/cinder.py` writes the three paintings and their jsons
into `game/art/rooms/`. Names are Tim's to change later.

### 1. The Lamp Room (social): `cinder_lamproom.png` + `.json`, size "full"
The miners' bar in the old lamp store. Ideas, your call: the back wall is racks of miners'
headlamps on charge, rows of tiny red/ROSE charge pips (the room's signature light); a bar that's a
heavy timber plank on ore drums or an old ore cart; a chalk shift-tally board (CHALK marks);
hard hats and respirators on pegs; a mesh lift cage or shaft gate at the back with a chain; rock
walls with diagonal timber props; a dust curtain; mugs, a lunch tin, a dropped glove. Bar keeper
or regulars implied by things, not painted figures (code places 32x40 people at the feet spots).
Feet: 4 or 5 spots on the floor, crowd entries (facing, action), player first, like noodles.

### 2. The Mouth (ships): `cinder_mouth.png` + `.json`, size "mixed"
Ships cradle on rails just inside the rock. **Not a gantry berth** (that's Brassmoor's Docks) and
no hose booms (Kettle). The upper part is the cut's mouth: a jagged rock opening onto the belt,
with braced timber/iron frame at its lip, and through it black space with drifting belt rocks
and **the Ember Veil**: a black ragged dust shape with a RED and FLAME rim, lit from behind. Real
ships will be drawn through the mouth by code where pixels are VOID, so keep open space pure VOID
and give the mouth a WINDOWS entry (rect and sky colours, as brassmoor_docks). Below: the
Foundry tug (see how venues.py paints her in the Docks; a new painting of her is fine, keep her
recognisable) sitting in a rail cradle with chocks and diagonal struts, a winch or capstan with
cable, ore skips, a cutter crew's arc flash on the rock face, red lamp pools on the rail bed.
Feet: 2 spots on the walking plane, plus crowd speck lanes behind a rail as in the Docks.

### 3. The Assay Office (trade): `cinder_assay.png` + `.json`, size "mixed"
Ore samples in labelled trays and pigeonholes, a small crucible furnace (its mouth may glow FLAME,
the one warm spot), a heavy beam balance with weights, a chalk price board (FUEL, RATIONS, PARTS,
and ORE) written in CHALK on CHAR slate, a sample drill core rack, a cage window for the assayer.
Not a crane between cradles (Brassmoor) and not a hatch-and-chalkboard in a tank farm (Kettle):
make it a cramped, cluttered office cut into rock. Feet 2 spots, lanes as you see fit.

### The band
Each venue paints its own band backing in y240..263 (as `band()` in venues.py) in Cinder Cut's
band colours: **MAHOGANY and ASH** (e.g. a MAHOGANY face with an ASH/CHAR trim line), quiet and
flat. Code draws the buttons on it.

### 4. The port from space: `tools/art_src/space/port_cinder.txt` and `port_cinder_front.txt`
The same grid format as port_kettle.txt (header comments `# bay x y` and `# inside x`, then
"w h", then rows; key letters from tools/art_src/space/key.txt: **only append new letters to
key.txt, never change existing ones**, another artist may be editing Kettle's grids). About
100-120 wide and 80-100 tall. A lumpy, jagged asteroid (ASH/CHAR/STONE rock, DEEP shadow side,
CHALK lit edge from one side) with its hollow end cut open on the **left** as the bay: a squarish
braced mouth tall enough for the tug (48x18) to fly into, with red lamps flanking it. A headframe
or derrick on top, a conveyor or ore chute, a few red-lit bores in the rock, maybe one cyan arc.
The `_front` layer is only what sits in front of the docked tug (the near lip and bracing of the
mouth); everything else transparent, same size. The ship flies in from the left: bay x is the
mouth's x, bay y its vertical centre, inside how far in the tug's centre comes to rest (Kettle:
`# bay 18 40`, `# inside 34`). Also write the two PNGs to `game/art/space/port_cinder.png` and
`port_cinder_front.png` (a short script is fine; tools/art_src/ships/grid.py shows how grids are
read; palette from game/core/palette.gd; alpha only fully on or off).

## Checks before you finish
- `tools/art_lint.sh game/art/rooms game/art/space` passes (palette only, no partial alpha).
- `python3 tools/art_src/v4/metrics.py` style numbers for each venue against the quality-bar
  targets (edge% >= 45 above the band, flat>64 <= 50ish, no large flat working surfaces; the band
  is allowed to be flat). Remember the lesson there: metrics are a floor, hierarchy matters more.
- Look at your own paintings zoomed (render with tools/art_src/v3/pix.py scale into /tmp) at 1x,
  4x and a quarter size, and in greyscale. At a quarter size in colour, it must not be mistakable
  for Brassmoor (game/art/rooms/brassmoor_*.png).
- Render the space port at 4x with the tug (game/art/ships/foundry_tug/nav.png) inside the bay
  and the front layer over her, to check the bay numbers.

When done, write `tools/art_src/v4/cinder/astra_out.md`: what each painting contains (prop list
with sizes), the light sources, the metrics, the bay numbers, and anything you'd like Tim or me to
look at. Keep your final message a short summary.
