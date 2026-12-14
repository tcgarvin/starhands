# Brief for Astra: the sky landmarks (map markers)

You are the pixel artist for Spacehands. You drew the NAV backdrops (tools/art_src/space/back_*.txt),
the ports seen in NAV and the tug. Claude reviews and wires the code.

## Why

Tim (14 Dec 2026): "the things in the background of the star field, I think those should be
indicators of the map. So as you're moving around on the map, you may be able to look at the
background past the stars and see, oh, I know that galaxy, we must be near so-and-so, or oh, I know
that nebula, we must be near such and such."

So the three meaningless looping backdrops go. In their place, six landmarks, each sitting at a fixed
place on the map. Code places them in NAV by their bearing from the ship: ahead at the right edge,
abeam in the middle, behind at the left. Near things sweep past and grow; far things barely move.
A player should learn them by shape and colour the way you know Orion.

Read first: docs/art/locations.md (the "Sky landmarks" table and the register), the "The map and the
sky" section of docs/economy/README.md, docs/art/v4-quality-bar.md (pixel rules), and look at your
own back_nebula.txt / back_galaxy.txt and docs/art/ship-views/tug/nav_voyage.png for how NAV looks.

## The picture they live in

NAV is about 180 x 112 px on a phone (wider phones up to ~220), VOID with a 1 px starfield in SLATE /
STEEL / HAZE / MIST. The tug (48x18, hot orange and brass) flies at the centre-left; ports and passing
ships go over the landmarks. The landmarks are BEHIND everything. They must read instantly by
silhouette and colour, but stay quieter than the tug and the ports (except the Lamp, which is the
brightest thing in the sky on purpose). Mostly dark and mid steps of their ramps, light steps only in
cores and rims. No black outlines (they are light in space, not objects).

## What to draw (grid files in tools/art_src/space/sky/, key.txt there; add letters as needed)

| file | landmark | size (about) | look |
|---|---|---|---|
| lamp.txt | the Lamp: the system's star, sunward above Sunstead. Far. | 40 x 40 | A hard white-gold disc (CREAM/BONE core, YELLOW/LEMON edge) with long thin YELLOW rays, a few long, more short, a faint OCHRE/MUSTARD halo. Nothing else in the sky is that bright. |
| steam_near.txt, steam_far.txt | the Steam: a reflection nebula beyond Kettle Reach. Regional (grows as you close on Kettle). | near ~96 x 52, far ~44 x 24 | Soft ICE and CYAN billows, like breath on glass: rounded puffs layered, dither-free soft steps DEEPSEA→GLASS→FROST, TEAL/AQUA in the folds, an ICE glow where a hidden star lights it. Cool, airy, rounded. The far one is the same cloud, redrawn small (not a scaled copy). |
| veil_near.txt, veil_far.txt | the Ember Veil: a dark dust cloud lit from behind, beyond Cinder Cut. Regional. | near ~96 x 56, far ~44 x 26 | A black ragged shape (VOID/SABLE body that blots out stars, so use real VOID-ish pixels, opaque) with a jagged RED and FLAME rim (CRIMSON/RED, EMBER/FLARE, one or two ORANGE hot spots), a few torn tendrils. Jagged and angular where the Steam is round. |
| tallow_1.txt, tallow_2.txt, tallow_3.txt | Tallow: a ringed gas giant over the trunk between Brassmoor and Kettle. Near: it really grows and passes. | 14, 28, 52 px across the planet (ring wider) | Banded SAND and COCOA (DUNE/SAND/PARCHMENT bands, ESPRESSO/COCOA/BRONZE belts, a storm spot), lit from the upper left (the Lamp is sunward/up), a dark night side; a thin tilted ring (PARCHMENT/BONE thin, a gap, the ring's shadow on the planet, the planet hiding the ring behind). Three sizes drawn separately so detail grows with size. |
| wheel.txt | the Wheel: a face-on spiral galaxy, far, behind Brassmoor. A compass: seen from everywhere. | 36 x 30 | Two or three NEBULA/COBALT/PERIWINKLE arms with LAVENDER knots, a small bright core (LAVENDER, one PALE pixel). Must not look like your old back_galaxy (that was an angled swirl in NEBULA/INDIGO): this one is face-on, round, calm. |
| needle.txt | the Needle: an edge-on galaxy, far, opposite the Wheel. Compass. | 56 x 9 | A thin VIOLET streak (GRAPE ends, INDIGO body, VIOLET/AMETHYST lit band) with a dark dust lane splitting it lengthwise and a small bulge in the middle. Long and thin: the opposite silhouette to the Wheel. |
| chart_lamp.txt, chart_steam.txt, chart_veil.txt, chart_tallow.txt, chart_wheel.txt, chart_needle.txt | the same six as tiny chart marks | 7-13 px each | The chart (a dark map of ports and lanes) draws each landmark faintly at its map spot so the sky and the chart teach each other. Same silhouette and hue, but dim: only the darkest two steps of each ramp plus at most one mid pixel. They must not compete with ports (brass/seafoam rings) and ship dots. |

Rules:
- Spacehands 96 only (key letters must map to names in game/core/palette.gd), no alpha, '.' is
  transparent so stars show through. One grid, no mixels.
- Each silhouette unlike every other: star with rays / round billows / jagged black with a burning
  rim / banded ball with a ring / round spiral / thin line. Each owns its hue: YELLOW, ICE+CYAN,
  black+RED/FLAME, SAND+COCOA, NEBULA+LAVENDER, VIOLET. Do not let the Steam use NEBULA or the Wheel
  use CYAN, etc.
- The Ember Veil is the one landmark with opaque dark pixels (it hides the stars behind it). Every
  other landmark's dark fringe can just be '.' so it fades into the starfield.

Check every file: `python3 tools/art_src/ships/grid.py tools/art_src/space/sky <name>` and look at the
4x preview it writes in tools/art_src/space/sky/preview/. Fix every problem it prints.

When done, write tools/art_src/space/sky/astra_out.md: what you drew, choices you made, anything you
want Tim to look at. Keep your final message short.
