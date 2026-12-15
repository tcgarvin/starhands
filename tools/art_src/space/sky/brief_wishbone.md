# Brief for Astra: the Wishbone (sky landmark, 15 Dec 2026)

You drew the sky landmarks (`tools/art_src/space/sky/`: read your `brief.md` and `astra_out.md`
there, and look at `preview/` and `docs/art/sky/landmarks_sheet.png`). The map has doubled
(`docs/map10/README.md`); the Orchard, a new region beyond Brassmoor, gets its own landmark.
Another artist is drawing the Chimes (the Sound's landmark) at the same time: touch only the files
named here, never key.txt (it already has every Spacehands 96 colour: do not edit it), never git.

**The Wishbone**, at map (-21, -6), past Last Post: a broken comet. Regional (seen only within 12
map units, so it means "you are in the Orchard"). Look (docs/art/locations.md, Sky landmarks):
**two long diverging tails, LIME and CHARTREUSE, with ICE fragments between them; a tiny bright
head.** The comet broke in two: the head is a small hard ICE/PALE core (2-3 px hot), and from it
two thin tails fan out like a wishbone, each slightly curved, long and tapering into the dark,
one more LIME (FERN/ACID/LIME), the other more CHARTREUSE (ACID/LIME/CHARTREUSE at its brightest),
and between them a scatter of tiny ICE/FROST fragments trailing the break. Thin and linear with a
fork: unlike the Steam's round billows, the Veil's jagged black, Tallow's ball, the Wheel's
spiral, the Needle's single straight streak (the Needle is one line; the Wishbone is a V from a
point, curved, green). Mostly the dark and mid steps; light only at the head and the tails' roots.
Faint ends can be '.' so stars show through; no opaque dark pixels.

| file | size (exact) | what |
|---|---|---|
| `wishbone_near.txt` | 96 x 52 | near: tails long and detailed, fragments visible, the head's two pieces just apart |
| `wishbone_far.txt` | 44 x 24 | the same comet redrawn small (not a scaled copy) |
| `chart_wishbone.txt` | 13 x 7 | the chart mark: same silhouette and hue, dim (only the darkest two steps plus at most one mid pixel) |

Same sizes as steam_near / steam_far / chart_steam. Check each with
`python3 tools/art_src/ships/grid.py tools/art_src/space/sky <name>` and look at the preview.
Then write `game/art/space/sky_wishbone_near.png`, `sky_wishbone_far.png` and
`sky_chart_wishbone.png` from the grids (transparent '.', alpha fully on or off; a short script in
`tools/art_src/space/sky/` is fine, or reuse however you wrote the others), and run
`tools/art_lint.sh game/art/space/sky_*wishbone*.png`. Append a "The Wishbone" section to
`tools/art_src/space/sky/astra_out.md`. Keep your final message short.
