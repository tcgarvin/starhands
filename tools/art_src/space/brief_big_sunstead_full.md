# Brief for Astra: the ports at true station scale (round 2 of the port exteriors)

Tim, 15 Dec: "in nav view, the stations that you ship docks with appear to be very, very small. Not
really all that much bigger than the ship itself. We want that art to be much, much larger. To the
point where you shouldn't be able to see the entirety of the thing you're docking with. It should be
clear that there are multiple points at which to dock. ... it should be clear that this is a big
station typically, and many people might be here." And: "big bonus points if we could show if
there's another ship docked there. One or two would be interesting."

You drew the current exteriors (`port_<id>.txt` and `port_<id>_front.txt` in this folder,
120x110 or smaller). Redraw YOUR port (named below) from scratch at station scale, same format,
same letters. Read first: `docs/art/locations.md` (the register; your port's column is copied
below), `docs/art/v4-quality-bar.md`, and look at `preview/port_*.png` and the ship sprites the
station must dwarf: `game/art/ships/dray/nav.png` (48x18), `courser/nav.png` (38x14),
`cob/nav.png` (46x19). Ships point RIGHT (nose right).

## How the NAV picture works (game/ui/ship_view.gd)
- The picture is 180 px wide and about 96 to 160 px tall. The ship flies at mid-height.
- Arriving, the port slides in from the right; we only ever see its LEFT face and the first
  ~110 px of depth behind that face. The ship flies nose-first into the bay on that left face.
- Docked at the start of a voyage, the port is mirrored and sits at the left of the picture, the
  ship half out of the bay. Again only the left face and ~60-110 px behind it show.
- So the station must be far bigger than the picture: it runs off the top and bottom of the
  picture, and off the right. Nobody sees the whole thing, ever. The art is a big slab of
  station, its berth face on the left, with structure that obviously carries on past every edge.

## Size and layout
- Exactly **176 wide x 224 tall**. Design the berth face on the left (x roughly 0-40); the art
  must be solid station at the top, bottom and right edges (cut off mid-structure, never a
  rounded-off end: it continues out of frame). Some open space/sky pockets inside the silhouette
  are fine, but the top, bottom and right edges must read as "carries on".
- **Our berth** (the player's ship docks here) near the vertical middle, its mouth centre at
  about y = 112. Note it as `# bay x y` (where her nose centreline enters, i.e. the mouth) and
  `# inside x` (the x past which her tail is out of sight), as before.
- **At least four more berths** of the same kind along the face, at different heights (e.g. two
  above, two below, roughly 34-44 px apart vertically, not all in one perfect column if your
  shape family suggests otherwise), so in any picture height you see our berth plus one or two
  others, and the eye infers dozens more off-frame. Each mouth must take a 48x19 ship nose-first,
  half in. Note each as `# berth x y` (the mouth centre: a moored ship's centre sits exactly
  there, half in, half out). The game will draw one or two REAL ships docked at these berths, so
  leave them EMPTY in the art (no painted ships), but make the berths look in use: lit
  mouths, signal lights, loading gear, a gangway, numbers.
- **Scale cues**: this structure is hundreds of metres. Windows are 1-2 px dots in long rows,
  decks are thin lines, there are many tiny repeated details (hand-placed, varied), lights, and
  big forms that the 48 px ship looks small against. The berth mouths should be the one
  ship-sized thing; everything else should be bigger or much finer-grained.
- **Front layer** `port_<id>_front.txt`, also 176x224: only what draws OVER a moored ship, i.e.
  the near lip / arms / clamps of EVERY berth (ours and the others), the rest '.'.

## Rules
- Hand-place every pixel as before. Repeat your own hand-drawn modules if you like (stations are
  modular), but vary them (a patched panel, a dark window run, a different crane).
- Your port's ramps, shape family and light ONLY (column below); it must be instantly tellable
  from the other three at a quarter size. Its silhouette at 176x224 must still say its kind.
- Colours: letters from `key.txt` only. New letters were just added at the end (* PALE, % FLARE,
  & ORCHID, = LILAC, ~ PETROL, ^ AQUA, ? SKY, ! MOSS, $ OLIVE). DO NOT edit key.txt (three other
  ports are being drawn at the same time). If you truly need another colour, say so in your
  notes and use the nearest existing letter.
- Key light at about 10 o'clock unless your column says otherwise.
- Check: `python3 tools/art_src/ships/grid.py tools/art_src/space port_<id> port_<id>_front`
  must report ok for both; then LOOK at `preview/port_<id>.png` (4x with silhouette) and
  critique it yourself before finishing. Also do a mental check: a 48x19 ship at a berth.
- Write ONLY `port_<id>.txt`, `port_<id>_front.txt`, and notes in `big_<id>_out.md` (what you
  drew, the bay/inside/berth numbers, anything left). Do not touch other files, the motion
  layer, or git. Do not commit.
## Your port: Sunstead (id sunstead)
A glasshouse farm ring under an artificial summer, sunward. Dominant GREEN (PINE LEAF GREEN MINT)
and YELLOW (OCHRE MUSTARD LEMON YELLOW), accent SAND (DUNE SAND PARCHMENT BONE); glass may use
ICE/FROST/SKY tints with green inside; frames light neutrals (MIST PALE CHALK) lit by the sun;
NAVY darks only for shadow and outlines. Brightest port in the game, lit hard white-gold from the
top (the Lamp), far side green-olive shadow. Shape family: long parallel arches (glass barrel
vaults, ribs, trellis, terraces). Its ships venue is the Landing Terrace: pads among planters,
open to the vault. At this scale: tiers of enormous glass vaults (rows of crops inside) stepping
up and down off frame, the berths as landing terraces/pads cut into the vault ends with planters
and pad lights, mirror petal edges catching light at the top edge.
