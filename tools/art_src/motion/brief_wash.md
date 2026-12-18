# Brief for Astra: engine wash, five levels

You are the pixel artist. You already drew the three Foundry hulls (Dray, Courser, Cob) and their
running lights and engine glints (tools/art_src/motion/<hull>/{nav,top,plan}/: read props.json,
drive.txt and astra_out.md first). Read docs/animation.md (data format), docs/art-direction-v3.md,
docs/art/v4-quality-bar.md and tools/art_src/motion/common_brief.md.

## What Tim asked (18 Dec 2026)

"Can we add engine wash to the ship animations? Probably just a glow at low multiples of speed, but a
cool rocket exhaust at higher rates. Probably.. 5 levels in the animation?"

Her speed is a multiple of robot speed: x1 with only robots aboard, about x5 after one hand's shift,
up to x80 with a full crew flat out. Code now sets a state key `wash` on every hull painting:

| wash | speed | what Tim wants to see |
|---|---|---|
| 0 | moored, backing out, coming about | nothing (no wash prop) |
| 1 | x1 to x2 (robots) | a dim glow at the nozzle, barely past the hull |
| 2 | x2 to x5 | a brighter glow, a short soft bloom behind the nozzle |
| 3 | x5 to x15 | a short flame: hot core, a tongue that flickers |
| 4 | x15 to x40 | a proper exhaust plume, longer, a clear hot core |
| 5 | x40 and up | the cool one: a long hard rocket plume, bright core, shock diamonds |

She climbs through the levels as she gathers way leaving port, and falls back down as she slows to
dock, so the five should read as one family growing: same colours, same nozzle, longer and hotter.

## What to draw

For each hull (dray, courser, cob) and each view (nav, top, plan): five props `wash_1` .. `wash_5`,
each with `"when": {"wash": 1}` (etc.) in that painting's props.json, `play: loop`, on a shared
clock per level (`wash_1` .. `wash_5`) so NAV, top and plan flicker in step. Keep the existing
`lamp` and `drive` props; you decide whether `drive` still earns its place under the wash (if it
fights it, give drive `"when": {"wash": 0}`, or remove it, and say so).

- The wash sits behind the stern, so its `at` x is negative (code draws props anywhere; the build
  tool accepts it). Line it up on each engine's nozzle as drawn. The Cob has two pods, so two
  plumes (one prop wide enough for both, or two props per level: your call).
- `plan` is the roof-off interior of the same hull; its stern outline matches `top`, so the same
  frames at the same spot will usually do (copy the .txt files).
- Sizes to aim for (lengths behind the nozzle, your judgment wins):
  NAV (sprites 38-48 px long): L1 1-2, L2 3-4, L3 6-9, L4 12-16, L5 20-30 px.
  SHIP top/plan (112-144 px long, 3x NAV): L1 2-3, L2 5-7, L3 10-16, L4 18-26, L5 30-44 px.
  In SHIP the hull is centred in a 180 px wide picture, so only 18 px (Dray) to 34 px (Courser) shows
  behind her: long plumes run off the left edge, which is fine and reads as power.
- NAV shows dust streaks flying past (1 px tall, SLATE/STEEL/HAZE, up to 8 px long at speed), and
  the sky behind is VOID or a dim solid tint. The plume should read clearly against both.

## Art rules (hard)

- Every pixel hand-placed, palette letters only (key.txt per painting; add letters from the
  Spacehands 96 as needed, e.g. CREAM, BONE, GOLD, BRASS, PEACH, SIENNA, FROST, GLASS).
- No steady dither, no checkerboard, no noise. Solid colour clusters with clean edges; banding from
  core to fringe in 2-4 solid steps. A dither is never a steady texture (Tim, 17 Dec).
- Avoid the usual pixel-art pitfalls: no orphan single pixels flickering at random, no pillow
  shading, no jaggy one-pixel stair noise on the plume edge, no blurry anti-aliasing smear.
- Motion: the core holds steady; the tongue and fringe do the flickering (length and edge change,
  not the whole shape). Low levels breathe slowly (long holds, 3-4 frames, 200-600 ms). High levels
  flicker fast (4-6 frames, 50-110 ms) but never strobe: no frame where the plume vanishes, and
  neighbouring frames differ by a few pixels. L5's shock diamonds may pulse or crawl back slowly.
- Choose one exhaust colour story for the Foundry family and keep it across all three hulls and
  all five levels (the existing drive glints are cool HAZE/MIST/STEEL; a warm drive is fine if it
  reads better, say why). Brighter than the hull is allowed here: it's a rocket.
- Facing: fore is right, so the plume trails left.

## Tools and checks

- `python3 tools/art_src/motion/motion.py build <hull>/<view>` for all nine paintings: fix every
  problem it prints. It writes game/art/motion/<hull>/<view>.{png,json}.
- To look at your work, composite onto the hull (game/art/ships/<hull>/<view>.png) over VOID with a
  small python script using tools/art_src/v3/pix.py (in /tmp or the scratch folder, not the repo) and
  view it zoomed. Make one contact sheet: rows = hulls x views, columns = levels 1-5 (frame 0), and
  save it as docs/art/motion/wash_sheet.png.
- Don't edit any .gd file.

When done, write astra_out.md in each painting's folder (append a "Wash" section) and a short
overall summary in your final message: colour story, what each level does, anything Tim should
look at.
