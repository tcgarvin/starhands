# Brief for Astra: the sky field (a texture of background pieces)

You are the pixel artist for Spacehands. You drew the sky landmarks (tools/art_src/space/sky/), the
ports seen in NAV and the ships. Claude reviews and wires the code.

## Why (Tim, 16 Dec 2026)

The landmarks you drew are lovely but in NAV they read as icons: the Lamp, Tallow, the Wheel and a
regional one all on screen at once. Tim wants something much quieter, like the skybox in EVE Online:
"in the star field there might be 0, or 1, or very rarely 2 features, which don't always have to be
huge, but I don't want them to be obvious icons or obvious entities. It's more like background,
where a character, the 4th time they end up at Cinder Cut, is going to say, oh yeah, there's an
asteroid field around Cinder Cut. They don't even notice it." And: "the background objects do not
need to correlate one-to-one with regions or planets. It's just a texture." And: "not a huge giant
piece of artwork. Multiple pieces of artwork that sit on the starry sky. Some can be quite large,
some small... in my mind it's a fairly generic thing."

So: a library of generic background pieces. Code scatters them over the whole map by a fixed seed
(each piece at a map spot, seen when the ship is near it), so the same stretch of space always has
the same pieces and new ports just sit inside it. The sky colour itself also drifts slowly across
the map (code does that with a dither: don't paint sky colour into the pieces).

## The picture they live in

NAV is about 180 x 112 px on a phone (wider phones up to ~220), VOID (#090c21) with a 1 px starfield
in SLATE / STEEL / HAZE / MIST and a faint dithered tint wash (navy, teal, plum, rust...). The ship
(48x18, hot orange and brass) flies centre-left; ports and passing ships go over everything. Big
pieces are always cropped by the frame: they're bigger than the window. Look at
docs/art/ship-views/tug/nav_voyage.png and your old back_nebula.txt for the scale.

## The register: QUIET

- Background, never subject. At arm's length on a phone a player should see stars first and only
  half-notice the piece. If it draws the eye like the old landmarks, it's too loud.
- Darkest two or three steps of a ramp. Light steps only as single scattered pixels, if at all.
  Nothing brighter than STEEL-level value except a handful of pixels in the rocks.
- No outlines, no hard silhouettes. Edges break up into '.' (transparent) with sparse dithering,
  so the starfield shows through and the piece dissolves into the sky.
- Generic: a wisp of gas, a patch of dust, a far smudge. Not a named thing, not a recognisable
  object, no symmetry.
- Each piece differs from the others in shape and hue so the texture has variety.

## What to draw (grid files in tools/art_src/space/field/, key.txt there: same key as sky/)

| file | what | size (about) | hue |
|---|---|---|---|
| wisp_a.txt | a long torn wisp of glowing gas, a few thin strands | 140 x 44 | PETROL / DEEPSEA, a few TEAL |
| wisp_b.txt | a shorter curled wisp | 84 x 34 | BERRY / WINE, a few MAUVE |
| wisp_c.txt | a small faint wisp | 46 x 18 | GRAPE / INDIGO |
| haze_a.txt | a large, very sparse broken cloud, mostly dither, big holes | 170 x 96 | ABYSS / NIGHT / COBALT |
| haze_b.txt | a medium dust patch, sparse | 110 x 64 | SABLE / ESPRESSO / UMBER |
| haze_c.txt | a medium faint green-grey veil | 100 x 52 | BOG / FERN / OXIDE |
| dark_a.txt | a dark dust blot that HIDES stars: opaque VOID/SABLE body, ragged, a faint dim rim on one side | 90 x 58 | VOID, SABLE, a rim of MAHOGANY or PLUM |
| lane_a.txt | a long faint band of dust and starlight crossing the sky, slightly curved, gaps in it | 230 x 30 | NIGHT / DUSK / a few SLATE |
| cluster_a.txt | a loose knot of faint stars with a little haze | 28 x 22 | SLATE / STEEL / one or two HAZE, DUSK haze |
| smudge_a.txt | a tiny far galaxy, edge-on | 9 x 4 | INDIGO / NEBULA, one PERIWINKLE |
| smudge_b.txt | a tiny far galaxy, round | 6 x 6 | COBALT / NEBULA, one LAVENDER |
| limb_a.txt | the top edge of a huge, dark, far-off planet rising from the bottom of the picture: a very wide shallow arc, night side nearly black (opaque, hides stars), a thin dim rim of light along the curve, a hint of bands | 240 x 30 | OXIDE / DEEPSEA body, rim of GLASS or ENAMEL single-pixel |
| rock_1.txt .. rock_6.txt | asteroids for asteroid fields: code scatters many of these, nearer than the stars | 3x3, 4x3, 5x4, 7x5, 10x7, 14x10 | dull GUNMETAL / CHAR / ASH / IRON, lit upper-left (a few STONE pixels on the biggest), shadow lower-right; irregular, not round |

Rules:
- Spacehands 96 only (letters from key.txt; append letters only if a name is missing: it covers
  all 96 already), no alpha, '.' is transparent. One grid, no mixels.
- The rocks are the only small solid objects; everything else is diffuse.
- Opaque pieces (dark_a, limb_a body) are the only ones that hide stars.

Check every file: `python3 tools/art_src/ships/grid.py tools/art_src/space/field <name>` and look at
the 4x preview it writes in tools/art_src/space/field/preview/. Fix every problem it prints.

When done, write tools/art_src/space/field/astra_out.md: what you drew and anything you want Tim to
look at. Keep your final message short.
