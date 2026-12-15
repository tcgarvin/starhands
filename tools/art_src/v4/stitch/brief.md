# Brief for Astra: Stitch (id stitch), all its art

Read `tools/art_src/v4/new_port_common.md` first and follow it; this page is only what is
particular to Stitch. Your code file is `tools/art_src/v4/stitch.py`; notes and any scratch in
`tools/art_src/v4/stitch/`.

## Who Stitch is
In the Sound, a scattered industrial frontier beyond Kettle Reach. **A shipyard woven from tensioned
cables**: a vast web of cables and woven straps, tensioned between anchor frames; workshops, lofts
and looms are hung in it; **unfinished hulls hang in the web** being built and mended. It makes
**parts** (from ore and fuel; it needs ore from Cinder Cut). Riggers and weavers at the looms, sparks.

- **Primary NEON (BERRY MAGENTA PINK BUBBLEGUM)**: the cable sheathing, webbing straps, woven
  panels and quilted padding are magenta-dyed; it is the colour of the whole structure, not of neon
  signs. **Secondary IRON (SOOT GUNMETAL IRON PEWTER)**: anchor frames, clamps, tensioners, tools.
  **Accent CYAN**: welding sparks and arc points, a few status pips. No NAVY/BRASS, no ENAMEL/FLAME,
  not VIOLET as dominant (Bellweather owns it). Keep it from reading as a pink nightclub: it is a
  hard-working yard; MAGENTA as dyed industrial material, IRON hardware, white light.
- **Shape family: square mesh, basket weave, interlocking combs.** Everything is a grid or a weave:
  over-under woven straps, square cable nets, tension combs (rows of teeth that cables pass through),
  interlocking comb frames. Straight lines, right angles, the occasional diagonal tension line. No
  curves except sagging cable catenaries (sparingly), no forks (Bramblewick), no arches.
- **Key light: hard white strip light from the left, stark shadows.** Long strip lights (CHALK/PALE
  hot core) on the left side of every room throw sharp-edged shadows to the right: lit faces hard
  and pale, shadows deep SOOT/BERRY with no soft falloff. High contrast; a clearly different value
  structure from the others in greyscale (bright left, dark right).
- **Outside**: unfinished hulls hanging in the web, half-plated ribs held in cable cradles; the Steam
  (Kettle's reflection nebula, soft ICE and CYAN billows like breath on glass) in the sky.
- **Band skin: MAGENTA and IRON** (e.g. an IRON face with a MAGENTA trim line, or the reverse). The
  button skin is in game/data/locations/stitch.json (normal MAGENTA/PINK/BERRY, pressed IRON/PEWTER).

## The three venues
1. **The Quilt** (social, `stitch_quilt`, full): a communal mending loft. A big loft slung in the
   web: a huge patchwork quilt of woven magenta squares stretched on a square frame being mended by
   many hands (needles, spools, shears, a half-finished patch), quilted padding on benches, a tea urn
   or kettle on a crate, sewing lamps, mugs, a sleeping cat on the quilt, strip light from the left.
   The floor is woven strapping (basket weave). Not a bar, not a supper table, not a lamp store.
2. **The Loom** (ships, `stitch_loom`, mixed): it opens round the ship. The player's ship (Foundry
   livery, readable) held in a great loom frame: a square grid of tensioned cables and comb bars
   that has opened (parted) around her hull and is woven half-closed under her; heddle frames above,
   tension wheels, riggers' harness lines, a spark of welding (CYAN) on a hull patch nearby; beyond
   the frame, through an open square of the web, space with an unfinished hull hanging in cables and
   the Steam: give that opening a `windows` entry (pure VOID sky). Not a gantry, hose booms, pads,
   rail cradle or tendrils.
3. **The Drawers** (trade, `stitch_drawers`, mixed): a wall of dispensing drawers. A tall square
   grid of numbered steel drawers (IRON) in a magenta-cabled frame, some drawers sliding out on their
   own on cable pulleys, a parts tray at the bottom with a bolt or a gear dispensed; a clerk's
   punch-card or token slot; a price board (parts it sells; ore, fuel, rations it buys); a cable
   trolley with crates; a parts sorting comb. **Careful: Sunstead's seed library is also a wall of
   small drawers.** Make this one mechanical and big: drawers the size of crates, the grid a
   strapped square mesh, cables and pulleys driving it, hard strip light; nothing like jars and
   labels in daylight.

## The port from space
A vast woven cable web filling the frame: square-mesh nets and woven strap panels (MAGENTA/BERRY)
tensioned between IRON anchor frames and comb bars, receding in layers, running off every edge.
Hung in the web: unfinished hulls (bare ribs, half-plated) in cable cradles, deeper in. The berth face
on the left: **each berth is a square loom frame** whose cables part round a moored ship (the front
layer is the near cables and comb bars across a moored hull). Scale cues: tiny strip lights (white)
along anchor frames, rows of tiny loft windows, cyan weld sparks. The Steam is NOT in this picture
(the sky draws it). Motion: berth guide lights on "stitch_bay"; rare weld sparks (CYAN) on a far
hull, a shuttle running along a cable, a loft window strip.
