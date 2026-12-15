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

# Your port: Last Post (id lastpost)

Read `tools/art_src/v4/brief_orchard_common.md` first (the contract, files and checks); this is
the port-specific part. `<id>` is `lastpost`.

## Who Last Post is
A retired colony liner, moored for good at the far end of the Orchard, a hundred years after her
last passenger. The ballroom is still polished; old stewards in livery keep her as she was;
visitors come in their best. Her passenger kitchens make rations (from crops). Faded grandeur,
loved and kept, not a wreck: polished wood, worn carpet runners, brass-free (Brassmoor owns
brass) fittings in COCOA wood and PEACH leather, numbered doors.

- **Primary PEACH (CHESTNUT SIENNA PEACH APRICOT): yours alone.** Secondary COCOA (ESPRESSO
  COCOA BRONZE TAWNY): polished panelling, parquet, leather. Accent RED (WINE CRIMSON RED ROSE)
  for carpet, velvet ropes, livery, a few lamps. Neutrals for darks; space is VOID. Avoid BRASS
  and GOLD as materials (Brassmoor's); BRONZE and TAWNY can do the metal trim.
- **Shape family: ranks of tall rectangular doors and deep lintels.** Long repeated rows of tall
  doors, door frames with deep heavy lintels, rectangular panels, recessed bays, pilasters. Tall
  verticals with heavy horizontals above. No arches (Sunstead), no domes, no round portholes
  (Brassmoor), no diagonals (Cinder).
- **Key light: soft peach light from one long wall of windows**, low and sideways, raking across
  the floor in long tall rectangles of light (one per window) with soft shadow between, dust in
  the beams. Warm, gentle, mid-value overall: not Brassmoor's lamp pools in a dark hall, not
  Sunstead's overhead glare.
- **Outside:** endless empty passenger balconies along the liner's flank, receding; the Wishbone
  (a broken comet: two long diverging LIME/CHARTREUSE tails, ICE fragments between, a tiny bright
  head) through the windows; a small one is fine.
- Band skin: **SIENNA and TAWNY**. UI skin in `game/data/locations/lastpost.json` (read only).

## The venues (art names from game/data/locations/lastpost.json)
1. **The Ballroom** (social) `lastpost_ballroom`, size "full": the polished parquet floor
   (COCOA/BRONZE boards with a long reflection of the windows in it), the long wall of tall
   windows onto the balconies and the Wishbone, a little **mechanical orchestra** on a dais (an
   automaton band: a drum, a bellows, a pianola, a violin arm: small, many readable parts, the
   room's focal point), a velvet rope, small tables with lamps, a dance card left on a chair, a
   steward's trolley with glasses, a chandelier made of tall rectangular crystal drops (not
   round), a clock. 4-6 feet.
2. **The Lifeboat Doors** (ships) `lastpost_doors`, size "mixed": the old launch bay: a rank of
   tall numbered lifeboat doors along the liner's flank, one standing open onto space (WINDOWS,
   pure VOID, so real ships pass outside) with a ship (Dray or Courser) moored in the old
   lifeboat cradle and davits, a launch rail, painted door numbers, an old muster board with
   passenger names, life rings stacked (the one round thing allowed), a steward with a clipboard
   implied by a desk and lamp, a velvet-roped gangway. 2 feet, plus speck lanes.
3. **Baggage Claim** (trade) `lastpost_claim`, size "mixed": a baggage carousel (a long flat
   belt with a heavy rectangular hood and destination plates, trunks and cases riding it), claim
   tickets on a spike and a wall of numbered pigeonholes, a claim desk with a bell and ledger, a
   price board of the four goods (FUEL, RATIONS, PARTS, ORE) as an old departure board with
   flip letters, labelled trunks stacked, a porter's trolley. 2 feet.

## The port from space
The liner's flank, enormous, never seen whole: a tall wall of hull in PEACH/SIENNA paint, faded,
with **ranks upon ranks of tall rectangular doors and balconies** (tiny, 1-2 px windows and door
slots in long rows, deck after deck), deep lintel lines between decks, and five **berths as
open lifeboat doors** at different heights on the left face, each with davit arms, guide lights,
a painted number. The hull runs off the top, bottom and right; deeper in (right), superstructure
and a funnel base or promenade decks, quieter. Must read as a ship's side (not a station) at a
quarter size, unlike the other ports.
