# Brief for Astra: Sunstead, the farm port's three venues

You are the pixel artist (Claude reviews). You painted the v4 Brassmoor venues in
`tools/art_src/v4/venues.py`; read it, `tools/art_src/v4/rooms.py`, and the painting
`docs/art/v4/rooms_before_after.png` for the standard you already set.

Read first, in this order:
1. `docs/art/locations.md`: the register. Sunstead's column is your contract.
2. `docs/art/v4-quality-bar.md`: the checklist and numeric floors.
3. `docs/economy/README.md`: Sunstead is the FARM port. It makes crops and rations, it buys fuel
   and parts. Five goods exist (fuel, rations, parts, ore, crops).

Tim, 14 Dec: every location must feel different and unique: its own theme, palette, structures.
"Aggressive" fresh art. Never a recolour or crop of Brassmoor.

## Sunstead in one breath
A glasshouse farm ring turning slowly under an artificial summer. Long parallel glass vaults
(barrel arches, ribs marching into the distance), trellis, terraces of planters. Bright
white-gold overhead "sun": the LIGHTEST place in the game (Brassmoor is a dark hall with warm
pools; Sunstead is daylight). Outside the glass: mirror petals throwing sunlight, and the Lamp
(the system's star: a hard white-gold disc with long YELLOW rays; nothing else is that bright).
Crowd: farm hands, families, a supper crowd.

- Dominant ramps: GREEN (PINE LEAF GREEN MINT) and YELLOW (OCHRE MUSTARD LEMON YELLOW).
- Accent: SAND (DUNE SAND PARCHMENT BONE): sacks, canvas, straw, bleached timber.
- Allowed in support (never dominant): MOSS, LIME, COCOA/DEEP woods, SHELL, SKY/ICE for the glass
  and sky, CHALK/STONE, a little RED or PEACH for fruit and flowers. NAVY darks only as the
  darkest outline/recess values, not as the room's colour.
- Forbidden as dominant (other ports own them): NAVY, BRASS, ENAMEL, FLAME, DEEP, ASH. No brass
  hall look, no navy panelled walls, no orange lantern pools as the key light.
- Shape family: long parallel arches. Vault ribs, trellis arches, arched terraces, repeated
  parallel rows. Not Brassmoor's big round windows and gantry curves; not Kettle's tanks.
- Light: from above, white-gold, broad. Shadows are soft green and olive, not navy. Greyscale
  average value must be clearly higher than any Brassmoor venue.

## The three paintings
Write a NEW module `tools/art_src/v4/sunstead.py` (do not edit venues.py or rooms.py: other
ports are being painted at the same time; import their helpers freely). It must run as
`python3 tools/art_src/v4/sunstead.py [outdir]` (default `game/art/rooms`) and write, like
venues.py's write_all, three PNGs and their json (feet, crowd, lanes; optional windows):

1. `sunstead_table` - **The Long Table** (social). Supper under the vines: one long communal
   table running back in perspective down a glass vault, benches, mismatched chairs, bowls,
   bread, a jug, lanterns strung only as small accents, grape/bean vines on trellis arches
   overhead, a serving hatch or kitchen end. Families: a child's cup, a hat on a peg.
2. `sunstead_terrace` - **Landing Terrace** (ships). Landing pads among planters, open to the
   vault: a pad ringed by raised beds and crop rows, a parked visiting ship (you may import
   and reuse `tug()` from venues.py if it fits on a pad, or draw a small Sunstead seed barge),
   a hose reel, a crop cart, pad markings in green/yellow paint, a terrace railing, sky and
   mirror petals beyond. Not a gantry berth (Brassmoor's), not hose booms (Kettle's).
   If part of the sky is open space where real passing ships could show, give its rect and its
   open colours in a WINDOWS entry like venues.py's (only if it reads right in a bright sky).
3. `sunstead_seed` - **Seed & Grain** (trade). Sacks, a big balance scale, a seed library (a
   wall of small labelled drawers and jars of seed), grain bins with chutes, a slate with prices
   for the goods Sunstead sells and buys (crops, rations; fuel, parts wanted). Use
   `letters()` from venues.py for any words. Not a crane, not a ticker hall.

Contracts (same as Brassmoor's): 216x264 each, bottom anchored. The small phone shows from y104
down, so put each focal point between y104 and y240. Rows 240-263 are the button band backing:
calm and flat, in this port's band skin (LEAF and LEMON; e.g. LEAF face with a LEMON or PINE trim
line), not UMBER/NIGHT. Feet are in the 180-wide design frame (x offset 18 into the painting),
crowd entries are [facing, action] with the player first, lanes are [left, right, sole row] in
the full painting for background walkers. Study how venues.py sets these and keep the walking
planes believable (deck depth 14-16 px, contact shadows).

Quality floors: `python3 tools/art_src/v4/metrics.py <png>` edge% >= 45, largest flat region
<= 3% (the band excepted), flat>64 <= 50 ideally. 14-22 distinct props, 2-4 emissive groups
(here: the Lamp/sun, the glass glow, maybe a kitchen hatch), three signs of recent use. Only
Spacehands 96 colours (the Canvas only knows those), no alpha except fully transparent.
Beyond 70% edge a room turns to noise: keep value hierarchy, one focal point per venue.

Before you finish: render all three, run metrics on them, and make a quick side-by-side yourself
(e.g. the three plus brassmoor_noodles/docks/freight) and look at it. At a quarter size, could
anyone mistake a Sunstead room for Brassmoor? If yes, push further. Then write a short note in
`tools/art_src/v4/sunstead_out.md`: what each painting contains, metrics, and anything you'd
still change. Do not commit.
