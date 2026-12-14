# Brief for Astra: the Spacehands modal frame (a 9-slice), hand-drawn

You are the pixel artist. Tim wants every piece of art hand-placed, and this frame will be
used everywhere in the game, again and again: unlock cards, puzzle help, confirmations. Tim:
"ornate, following our Starbound-inspired art direction." Read docs/art-direction-v3.md
(sections on light and palette) and docs/art/v4-quality-bar.md first. Starbound is the bar
for care, not a style to copy. Look at mock_ref.png (the current mock card at 3x: plain
brass stripes; Tim likes its shape, not its frame).

The game is 180x320 logical pixels, shown at 3x on phones. The modal sits centred over the
dimmed screen. Typical size 168x224, also as small as 120x80 (a confirmation).

## What to draw (write these files in tools/art_src/ui/modal/)

1. `frame.txt` 48x48: the 9-slice source.
   - Corners are the four 12x12 squares. Draw them richly: these carry the ornament
     (rivets, scrollwork in brass, a cut gem or lamp, whatever reads as a built,
     cared-for brass-and-enamel instrument bezel on a working spaceship).
   - Edges are the 24 px between the corners (x 12-35 on top/bottom, y 12-35 on the sides).
     The code TILES them with a period of 8 px, so each edge must be exactly three repeats
     of an 8 px pattern and must join seamlessly to itself and to the corners.
   - The border band (the frame itself) should be 8-10 px thick, so content inside starts
     about 12 px in. It must not eat the 180 px screen width.
   - The centre (x 12-35, y 12-35) is the panel ground behind text and demo boards. It also
     tiles with period 8. Keep it quiet and dark (NIGHT/DUSK family) so text and boards
     read; at most a very faint 8 px texture. The inner edge of the frame should cast a
     1 px shadow onto the ground (top and left) per the 10 o'clock key light.
   - Light from the upper left: lit edges top/left, shadow bottom/right.
   - Outside the frame's silhouette use '.' (transparent); stepped/clipped outer corners
     are welcome.
2. `crest.txt` up to 48 wide x 18 tall: a centrepiece that sits on the middle of the top
   edge, overlapping it (not stretched, placed once). It frames a short heading word or a
   station badge; leave a dark plaque about 30x8 in it for that text, and say in your
   reply where the plaque is (x, y, w, h within crest.txt) and where the crest's top-left
   should sit relative to the frame (e.g. its plaque centred on the top edge).

## Format and palette
Each grid file: first line "w h", then h rows of w characters. Spaces are ignored, so
group rows in 8s. Use only letters in key.txt (Spacehands 96 names); you may add letters
to key.txt for other Spacehands 96 colours (the full list is in game/core/palette.gd).
'.' is transparent. No transparency or blending: shading is ramp steps. Budget about
12-18 colours.

Check your work with: python3 tools/art_src/ships/grid.py tools/art_src/ui/modal
(writes preview/*.png, 4x with a ruler, and reports bad rows). Fix every problem it
reports. Reply with a short note: the idea, the colours, plaque position, and anything you
want the code to do (e.g. a lamp in a corner that could blink between two colours).
