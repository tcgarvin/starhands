# The Chimes

The Sound, past Undertow at (30, −3). Five moons hang in a shallow curve, lit from the upper left. The second moon passes in front of the third, cutting a dark bite out of its bright crescent.

| Drawing | Grid | Moon diameters from left to right |
| --- | --- | --- |
| [Near](preview/chimes_near.png) | 96 × 52 | 28, 21, 16, 11, 5 px |
| [Far](preview/chimes_far.png) | 44 × 24 | 13, 10, 9, 5, 3 px |
| [Chart](preview/chart_chimes.png) | 13 × 7 | Five separate marks |

The first moon shows a fine sliver, the second a fuller crescent. The third is almost half lit before the eclipse. Its thickest part holds all the APRICOT and a single CREAM glint in the near view. The fourth is a thread and the fifth a bright PEACH bead. I redrew the far view with a slightly larger middle moon to keep the eclipse legible.

The NAV moons have opaque VOID night sides with faint NIGHT edges so they block stars. Only dots are transparent. The chart keeps just the lit shapes in CHESTNUT and SIENNA with one PEACH pixel on the third moon.

All three grids passed `grid.py`. I checked the 4× previews and the native sizes against stars. The game PNGs match the grids pixel for pixel and `tools/art_lint.sh game/art/space` reported zero failures.
