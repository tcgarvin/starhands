# Brief for Astra: the Chimes (sky landmark, 15 Dec 2026)

You drew the sky landmarks (`tools/art_src/space/sky/`: read your `brief.md`, `brief_r2.md` and
`astra_out.md` there, and look at `preview/` and `docs/art/sky/landmarks_sheet.png`). The map has
doubled (`docs/map10/README.md`); the Sound, a new region beyond Kettle Reach, gets its own landmark.
Another artist is drawing the Wishbone (the Orchard's landmark) at the same time: touch only the
files named here, never key.txt (it already has every Spacehands 96 colour: do not edit it), never
astra_out.md (write your notes to `astra_chimes.md`), never git.

**The Chimes**, at map (30, -3), past Undertow: five eclipsing moons in a chain. Regional (seen only
within 12 map units, so it means "you are in the Sound"). Look (docs/art/locations.md, Sky
landmarks): **five discs, each smaller than the last, each a different thin PEACH or APRICOT
crescent on black.** A gently curving chain (like wind chimes hung on a string, or a necklace),
largest first, each moon mostly dark (its night side is VOID/near-black, hardly distinguishable
from space: only the rim pixels that catch light say "disc"), lit from the same distant side but
each at a different phase, so the crescents differ: the biggest a fine sliver, the next a fatter
crescent, one nearly half, one just a thread, the smallest a bright bead. Lit edges in the PEACH
ramp (CHESTNUT, SIENNA, PEACH, APRICOT; APRICOT and a touch of CREAM only on the thickest part of
the brightest crescent); one moon may partly eclipse the next, its dark limb cutting into its
neighbour's crescent: that overlap is the signature. Unlike the Steam's billows, the Veil's jagged
black, Tallow's banded ball with a ring, the Lamp's rays, the spiral Wheel, the Needle's streak and
the Wishbone's green V. Mostly dark: the light is in thin curves, not filled discs. The dark sides
may be NIGHT/SOOT-ish pixels so the discs occlude stars, or '.', your call: say which in the notes.

| file | size (exact) | what |
|---|---|---|
| `chimes_near.txt` | 96 x 52 | near: five discs (biggest about 24-28 px across, smallest about 5), chain curving across |
| `chimes_far.txt` | 44 x 24 | the same chain redrawn small (not a scaled copy): five still countable |
| `chart_chimes.txt` | 13 x 7 | the chart mark: the chain's silhouette, dim (only the darkest two steps plus at most one mid pixel) |

Same sizes as steam_near / steam_far / chart_steam. Check each with
`python3 tools/art_src/ships/grid.py tools/art_src/space/sky <name>` and look at the preview at 4x.
Then write `game/art/space/sky_chimes_near.png`, `sky_chimes_far.png` and `sky_chart_chimes.png` from
the grids (transparent '.', alpha fully on or off; a short script `tools/art_src/space/sky/export_chimes.py`
is fine), and run `tools/art_lint.sh game/art/space`. Write `tools/art_src/space/sky/astra_chimes.md`
(what you drew, phases, sizes). Keep your final message short.
