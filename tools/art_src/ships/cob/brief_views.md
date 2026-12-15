# Brief for Astra: a third Foundry model, the miner, stage 1 (four outside views)

You drew the Foundry Dray (`tools/art_src/ships/dray/`, light freighter, 144 long) and the Foundry
Courser (`tools/art_src/ships/courser/`, fast packet, 112 long). Tim (14 Dec 2026) wants every base
ship type to have its own art. The game now has **asteroid mining** (`docs/mining/README.md`): two
robot miners, Little Ember and Moth, run six-hour rounds from Cinder Cut (a mining settlement built
into the hollow end of an asteroid) out to The Scree, a rubble field, where they spend most of the
round holding rocks in a **grapple** and cutting seams of ore out of them into a **hopper**; then they
carry ten crates of ore home. Today they borrow the Dray's hull. This run is their own model's four
outside views: top, side, front, rear.

Read first:
1. `docs/ship-art-protocol.md` (rules, file formats, orientation, landmarks).
2. `tools/art_src/ships/dray/` and `tools/art_src/ships/courser/`: `hull.md`, `key.txt`, `top.txt`,
   `side.txt`, `front.txt`, `rear.txt`, and look at both `preview/four_views.png`, plus
   `docs/art/ships/foundry_family.png` (the two together).
3. `docs/art/v4-quality-bar.md`, `game/core/palette.gd` (Spacehands 96 only), and for the miners' world
   `docs/art/cinder/README.md` and `docs/mining/README.md`. The Hew puzzle's ores are copper (orange),
   cobalt (blue), malachite (green), gold, amethyst, quartz.

## The miner

Working name **Foundry Cob** (a cob is a short, stout, strong horse; the family keeps working-horse
names). Give your opinion on the name; suggest a better one if you have it.

A slow, sturdy, short-range ore tender: one or two hands plus robots, a hopper of ore, and a forward
**grapple** that holds a rock while cutters work it. Where the Dray is the patient freighter and the
Courser always leaving, the Cob is the one that comes home scuffed and dusty.

Family sensibility to keep: orange-brass riveted plating on rounded, swollen curves; the white trim
stripe; green enamel engine housings with louvres; bare iron drive gear at the stern; round portholes;
a raised bridge cabin on the roof with raked warm glass; the tail aerial with a red wind sock; key
light at 10 o'clock; "maintained, not replaced" wear.

Its own identity (your call, but it must not read as a Dray with a claw bolted on):
- **Size**: about 120-136 long in top and side, beam a little wider than the Dray's for its length
  (squat and heavy). Same pixel scale as the other two.
- **The grapple** at the bow is the signature and must read in solid black at NAV size: jaws or arms
  that hold a rock forward of the nose, with cutter heads or lamps aimed into them. Draw it open or
  closed on an empty grip (no rock in the views; a rock may be added in motion later).
- An ore **hopper** or bins (a chute down into the hold), heavy skids or landing feet, dust and
  scuffing low on the hull, maybe a work-lamp bar. Unarmed: tools, not weapons.
- Paint: the family's orange-brass base; its own accent (e.g. yellow-and-black hazard banding on the
  grapple, a soot-darkened lower hull, a different number).

Rooms must fit later, roughly aft to fore: engine room; a workshop (Electrical) and the ore hold side
by side or one behind the other (the Mining station is worked from the hold, watching the grapple);
a galley nook; a gangway hall with the port-side door and a ladder up to the **bridge cabin on the
roof** (helm). One main deck plus the bridge cabin, like the others.

## Files to write, in `tools/art_src/ships/cob/`
- `hull.md`: the ship definition (hull, machinery, lighting, windows, signature, story) in the style of
  the Courser's.
- `key.txt`: start from a copy of the Dray's key; add letters if you need them.
- `top.txt`, `side.txt`, `front.txt`, `rear.txt`: hand-drawn, finished, agreeing with each other
  (top.w == side.w, front.w == rear.w == the beam, front.h == side.h). `landmarks.txt` if you use one.
- Check with `python3 tools/art_src/ships/grid.py tools/art_src/ships/cob top side front rear` until it
  reports no problems, and look at the previews it writes. If `tools/art_src/ships/compare_family.py`
  helps, use it to see the Cob beside the Dray and Courser.

Then write `tools/art_src/ships/cob/astra_out.md`: what you drew and why, its sizes, your take on the
name, and the room clearances you left (x ranges on the top view for each room). Do not touch the
Dray's or Courser's files or any game code, and do not commit.
