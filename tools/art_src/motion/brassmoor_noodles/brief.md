# Brief for Astra: bring the Brassmoor noodle bar to life (the motion layer)

You are the pixel artist. Tim wants substantially all of the game's art gently animated,
and this painting is the first. Every pixel you draw is hand-placed, as with the ship art
(docs/ship-art-protocol.md). Read docs/art-direction-v3.md (light and palette) and
docs/art/v4-quality-bar.md first.

The painting is game/art/rooms/brassmoor_noodles.png (216x264, shown 1x then scaled 3x on a
phone). Look at it closely before drawing.

## Tim's bar for motion

- Subtle. Today's benchmarks are the workshop fan and the tiny people strolling in the
  background of the port scenes: you notice them, they never pull at you. "We don't want
  these animations to be overwhelming. They're relatively subtle."
- But alive: "In the noodle bar, there's steam coming up off of various things. That steam
  really ought to be animated."
- Few pixels of travel, restrained contrast, long holds. Nothing brighter than what's
  already painted. Loops should not read as mechanical repeats where you can help it
  (steam can use 6 to 8 frames with uneven timing).

## How the motion layer works (game/ui/motion.gd)

Each moving part ("prop") is a strip of equal-size frames laid over the painting at its
top-left `at`. In a frame, '.' means "the painting shows through"; any letter replaces that
pixel. So a frame only needs letters where it differs from the painting. IMPORTANT: where the
painting already has steam baked in, every frame must paint those pixels back to the
background (otherwise the still steam shows through under the moving steam). Each crop below
comes with `<prop>.base.txt`: the painting's own pixels there, in letters, as your starting
point. key.txt maps letters to Spacehands colours; you may add letters (any Spacehands 96 name
in game/core/palette.gd).

Behaviour per prop, as data (you choose, I may tune):
- play: "loop" | "pingpong" | "now_and_then" (one pass every so often, then rests on frame `rest`)
- ms: frame time, or a list per frame (holds)
- every: [min, max] seconds between passes, for now_and_then
- layer: "back" (default) or "front" (over the people standing in the room)

## What to draw (write these files in tools/art_src/motion/brassmoor_noodles/)

Crops are at x,y with size w x h in the painting. Keep each prop's frames the same size as its
crop unless you need less; if you change size or position, say so in props.json `at`.

| prop | crop x,y w x h | idea |
|---|---|---|
| pot_steam | 96,144 24x30 | steam curling up off the broth pot in the kitchen; replace the still wisps |
| bowl_steam | 122,156 16x25 | thin steam off the bowl on the counter |
| table_steam | 92,190 18x29 | steam off our bowl on the near table (it is in front of everything, near the viewer) |
| lantern_a, lantern_b, lantern_c | 24,24 / 70,17 / 180,37, each 15x17 | the paper lanterns' warm cores: a candle-like flicker, now and then, each on its own timing |
| sign_steam | 96,110 26x12 | the three little steam squiggles on the bowl sign: an occasional slow neon cycle |
| boiler_gauge | 161,163 20x20 | the boiler's pressure gauge needle: a small tremble or slow drift |
| star | 124,47 9x9 | the morning star in the porthole: an occasional twinkle |

You may drop any of these if they hurt the picture, or add one you think the painting needs
(say why). Each file: first line "w h frames", then the frames one after another (h rows
each). Spaces are ignored, so you can group columns in 8s. '#' lines are comments.

Also write props.json:
{"props": [ {"id": "pot_steam", "at": [96, 144], "play": "loop", "ms": [180, 160, ...]}, ... ]}

## Check your work

Run `python3 tools/art_src/motion/motion.py build brassmoor_noodles`; it reports any row of
the wrong width or unknown letter and packs game/art/motion/brassmoor_noodles.png. Fix every
problem it prints. Then write astra_out.md: what you drew, the timing choices, anything you
left out or added, and what you'd like Tim to look at.
