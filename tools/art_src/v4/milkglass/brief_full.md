# Brief for Astra: a new port, venues and exterior (15 Dec 2026, the Orchard)

You are the pixel artist for Spacehands. You painted the v4 Brassmoor venues
(`tools/art_src/v4/venues.py`), Sunstead (`sunstead.py`), Cinder Cut (`cinder.py`), the ports seen
from space at station scale (`tools/art_src/space/port_*.txt`) and the sky landmarks. Claude
reviews and wires the game code; you draw every pixel.

Tim (15 Dec, from bed) asked for the map to double to ten ports, and "all the art for all those
places as well". This run is ONE new port (named below). Other artists are painting the other new
ports in this same folder at the same time, so: **touch only your own port's files** (listed at
the end), never git, never key.txt, venues.py, rooms.py, location_sheet.py or another port's files.

## Read first, in this order
1. `docs/art/locations.md`: the rules, and **the table "The six of 15 Dec 2026"**: your port's
   column is the spec (kind, primary/secondary ramps, accent, shape family, key light, crowd,
   outside, the three venues, band skin). Note the bent ramp rule: your primary ramp is yours
   alone; colour carries less than before, so **shape, light and value must do more**.
2. `docs/art/v4-quality-bar.md`: the bar (props per venue, materials, light, overlaps, metrics).
3. `docs/map10/README.md`: where your port sits and what it makes.
4. Precedent: `tools/art_src/v4/cinder.py` (your Cinder Cut, the latest whole port: venues, jsons,
   WINDOWS, band, exterior writer, docking review) and `docs/art/cinder/README.md`.
5. `tools/art_src/v4/venues.py` and `rooms.py`: your helpers and the venue contract.
6. `docs/location-screens.md` (Layout): the small phone sees only y104..263, so the bottom 160 px
   must read on its own; a tall phone sees about y2..263; the 180-wide crop is the centre.
7. `game/core/palette.gd` (Spacehands 96; ramps are four steps, dark to light).

## 1. Three venues: `game/art/rooms/<art>.png` + `<art>.json`
- 216 x 264, bottom anchored. Each paints its own band backing in y240..263 in the port's band
  skin colours (quiet and flat; code draws the buttons on it).
- Sibling `.json`: `{"feet": [[x,y],...], "crowd": [[facing, action],...], "lanes": [[x0,x1,y],...]}`
  as in cinder.py (player first; crew are 32x40, ~14 px wide, soles on the foot y). Social venue
  4-6 feet; ships and trade 2. Lanes are where background walker specks may cross.
- The ships venue opens onto the outside somewhere; real passing ships are drawn by code where
  pixels are pure VOID, so give it a `windows` entry like cinder_mouth's (WINDOWS in cinder.py).
  If a ship is painted in the ships venue, use a Foundry Dray (the old tug; see how venues.py and
  cinder.py paint her) or the Courser (`game/art/ships/courser/`), recognisable.
- Same slot, different idea: look at every accepted painting of the same slot
  (`game/art/rooms/{brassmoor,kettle,sunstead,cinder}_*.png`) and do not share a structure.
- 14-22 distinct props per venue, one focal point, 2-4 emissive groups with real spill, signs of
  recent use. Metrics are a floor (edge% >= 45 above the band), hierarchy matters more.
- Put all the code in `tools/art_src/v4/<id>.py`; running it writes the three paintings, their
  jsons, the exterior grids and PNGs, and the docking review.

## 2. The port from space: `tools/art_src/space/port_<id>.txt` and `port_<id>_front.txt`
Read `tools/art_src/space/brief_big_common.md` and `brief_big_wider.md` (the station-scale
round). Draw it directly at **256 wide x 224 tall**:
- The berth face on the left (x about 0-40); **five numbered berths** at different heights, ours
  near the vertical middle (mouth centre about y=112) noted `# bay x y` and `# inside x`, the four
  others `# berth x y` (mouth centre; a moored 48x19 ship's centre sits there, half in). Leave
  berths empty, but lit and in use: guide lights, numbers, gear.
- The structure runs off the top, bottom and right edges (never seen whole, never ends); scale
  cues (1-2 px window rows, thin deck lines, tiny repeated hand-varied details). Columns past
  about 176 are deeper in, quieter.
- Front layer, same size: only what passes in front of a moored ship at every berth.
- Letters: `tools/art_src/space/key.txt` now has every Spacehands 96 colour. **Do not edit it.**
- Also write `game/art/space/port_<id>.png` and `port_<id>_front.png` (alpha fully on or off), and
  a docking review like cinder.py's `docking_review()` into `docs/art/<id>/docking.png`, with the
  Dray (`game/art/ships/dray/nav.png`) in our bay and a Courser at one other berth.
- Check: `python3 tools/art_src/ships/grid.py tools/art_src/space port_<id> port_<id>_front` must
  report ok, then LOOK at `tools/art_src/space/preview/port_<id>.png`.
- At a quarter size it must not be mistakable for any other port exterior in `game/art/space/`.

## Checks before you finish
- `tools/art_lint.sh game/art/rooms/<id>_*.png game/art/space/port_<id>*.png` passes.
- `python3 tools/art_src/v4/metrics.py`-style numbers for each venue.
- Look at your paintings at 1x, 4x, a quarter size and in greyscale beside the other ports'
  same slots. Name the port at a quarter size without reading anything, or it isn't done.

## Your files (only these)
`tools/art_src/v4/<id>.py`, `tools/art_src/v4/<id>/` (notes, scratch), `game/art/rooms/<art>.png`
and `.json` for your three venues, `tools/art_src/space/port_<id>.txt`, `port_<id>_front.txt`,
`game/art/space/port_<id>.png`, `port_<id>_front.png`, `docs/art/<id>/`.
Do not commit. When done write `tools/art_src/v4/<id>/astra_out.md`: each painting's contents
(props with sizes), light sources, metrics, the bay/inside/berth numbers, feet, and anything you'd
like Tim or Claude to look at. Keep your final message short.

# Your port: Milkglass (id milkglass)

Read `tools/art_src/v4/brief_orchard_common.md` first (the contract, files and checks); this is
the port-specific part. `<id>` is `milkglass`.

## Who Milkglass is
A salt-cutters' town on the frozen pink salt sea of a small moon, in the Orchard (old settled
space, beyond Brassmoor). Under the salt is ice, which they melt and crack into fuel: it makes
fuel. Salt cutters in goggles and padded suits; bathers in the steaming salt pools. The sky is
black (no air) with a hard horizon; the moon is small, so the horizon curves a little.

- **Primary SHELL (CLAY BLUSH SHELL IVORY): the pink salt. Yours alone.** Secondary STEEL
  (STEEL HAZE MIST PALE): cut faces, frost, goggles, machines. Accent ICE (DEEPSEA GLASS FROST
  ICE) for the ice under the salt, meltwater, steam. Neutrals for darks; the black sky is VOID.
- **Shape family: thin horizontal strata, stepped shelves.** Salt beds in fine level bands (1-3
  px layers in alternating CLAY/BLUSH/SHELL/IVORY), terraces and benches cut as steps, long low
  buildings, ledges, slabs stacked flat. Level lines everywhere (Cinder Cut owns diagonals;
  Sunstead owns arches; Kettle owns cylinders and domes; Brassmoor owns big curves). No arches,
  no domes, no round portholes.
- **Key light: near-white daylight thrown UP from the salt**: the floors are the brightest thing
  in the room (IVORY, PALE), undersides of shelves and ceilings are lit from below, shadows fall
  upward and in under ledges. The brightest floors in the game. Greyscale mean should be high,
  but distinct from Sunstead (Sunstead is overhead gold sun; Milkglass is cold-pink glare from
  below against a black sky). Keep real darks: the black sky and deep cut shadows give contrast.
- **Outside:** pink salt flats, crawler tracks, a black horizon. The Wishbone (a broken comet:
  two long diverging LIME/CHARTREUSE tails, ICE fragments between, a tiny bright head) hangs in
  the black sky over the flats; a small one is fine in a venue sky.
- Band skin: **BLUSH and PALE** (e.g. a BLUSH face, PALE trim line). The UI skin is in
  `game/data/locations/milkglass.json` (read only).

## The venues (art names from game/data/locations/milkglass.json)
1. **The Baths** (social) `milkglass_baths`, size "full": steaming salt pools, the town's social
   heart. Stepped pools cut in level terraces (shallow to deep), ICE-blue water with FROST
   highlights and wisps of steam rising (hand-placed, a few curling columns), towels on racks,
   goggles hung on pegs, a heater or pump with pipes, a bench shelf, slippers left at the edge, a
   drinks shelf or tea urn, a tally of bath tokens, a window strip onto the salt flats and black
   sky. People at the pools' edge and on the benches: 4-6 feet.
2. **The Trench** (ships) `milkglass_trench`, size "mixed": a long berth cut down below the ice:
   the ship sits in a slot trench with stratified salt walls on both sides (the cut shows the
   strata and the ICE layer underneath), the black sky and a strip of open space above (WINDOWS
   there, pure VOID, so real ships pass). A moored ship (Dray or Courser) lowered into the slot,
   held by flat clamps or slings from a level gantry beam (not Brassmoor's arch gantry: a straight
   flat beam across the trench), fuel lines of melted ice (ICE-tinted pipes), salt-crawler at the
   lip, ladders down the strata, cut blocks stacked flat. Walking plane on a ledge in front: 2 feet,
   plus speck lanes behind.
3. **Salt Steps** (trade) `milkglass_steps`, size "mixed": an auction on numbered steps: a wide
   stepped amphitheatre of salt benches climbing upward in level tiers, each step painted with a
   big number, cut salt blocks and fuel cans lotted on the steps with chalk tickets, an
   auctioneer's lectern with a gavel and a bell, a price board of the four goods (FUEL, RATIONS,
   PARTS, ORE) in the port's colours, crates, a scale, a hanging lamp or two. 2 feet.

## The port from space
Not a planet, a berth face. The edge of the salt sea where it breaks off into a sheer stratified
**salt cliff** (the moon's surface seen edge-on, the flats on top running off the right, black
sky above the top-left can be a small pocket only; the structure must fill most of the frame):
strata in fine level bands, the town built into the cliff as long level galleries and stepped
terraces, five **berths cut into the cliff face as level slots** (trenches seen end-on) at
different heights, each with guide lights in a level row, a flat gantry beam and a number. Ice
showing as ICE/GLASS bands deep in the cut; steam venting; a crawler on the top shelf; window
rows as 1 px dots in long level lines. Up-lit undersides. It must read pink and level at a
quarter size, unlike Sunstead's vaults, Kettle's tanks, Brassmoor's ring and Cinder's rock.
