# Kettle Reach, revision 2 (Claude's review)

Much better: the belongings, the cold top light, the Co-op's catwalk life and the varied far
tanks all landed, and the numbers are in Brassmoor's range. Two things went too far, both seen
at 4x (render crops yourself and look):

1. **The enamel became a grid.** The domes, the boiler body, the tanks and hull 08 now carry a
   uniform square panel grid with rivets at every crossing, so they read as bathroom tiles, not
   pressure vessels. Shape family is cylinders and domes: seams should *follow the form*.
   - Domes: a few meridian seams converging to a top cap (or concentric rings), not a lattice.
   - Cylinders: horizontal girth bands (riveted rows only on the bands, 2-3 per tank), one or two
     vertical weld seams, and the shading that makes them round (light stripe, core shadow,
     reflected warm light near the bottom from the firebox).
   - Hull 08: long plate lines along her curve and a few rivet rows, not a grid.
   Keep the chips, stains, stencils and patch plates; they're the good kind of detail.
2. **The floor glow became noise.** The Cantina's spill under the firebox is a random dither of
   orange and brown, and the Dock's lower third (y 170-240) is mushy. The bar asks for two solid
   spill bands and a 1-4 px hot core, plus clear deck plates with converging seams. Make the
   spill a calm shape, brightest at the source, stepping down in two bands, lying on plates you
   can read. Same in the Dock and the Co-op.

Also in the Dock: the bottom third should read in greyscale as floor, rail and deck furniture
with clear separations; people stand there at the feet spots, so leave them a calm patch to
stand on.

Don't lose the belongings or the cold top light. flat>64 may rise a little; edge% may drop
(55% is fine). Rebuild, lint, metrics, look at 1x, 4x crops and quarter size. Add "Revision 2"
to `kettle_out.md`; short summary in your final message. Only `tools/art_src/v4/kettle.py`
and its outputs; no git.
