# Brief for Astra: the Foundry Courser, stage 1 (four outside views)

You hand-drew the ship in `tools/art_src/ships/dray/` (it was called the Foundry tug; the folder was
just renamed). Tim (14 Dec 2026) looked at it on the SHIP tab and says it is really an **unarmed
light freighter**. It is now the **Foundry Dray**, the first model of a family of ships built in
Brassmoor's yards. Tim wants the family to grow, every model with its own art and the **same design
sensibility** as the Dray, and asked for a second model. This run is that second model's four
outside views: top, side, front, rear.

Read first:
1. `docs/ship-art-protocol.md` (the rules, the file formats, orientation, landmarks).
2. Everything in `tools/art_src/ships/dray/`: `hull.md`, `key.txt`, `top.txt`, `side.txt`,
   `front.txt`, `rear.txt`, `nav.txt`, `far.txt`, `plan.txt`, `plan_bridge.txt`, `rooms_layout.json`,
   and look at `tools/art_src/ships/dray/preview/four_views.png`, `plan_sheet.png`, `nav.png`.
3. `docs/art/v4-quality-bar.md` and `game/core/palette.gd` (Spacehands 96 only).

## The Courser

A small, quick packet: the family's fast boat. It runs short crossings with mail, parcels and a
handful of crates (a small hold, about a third of the Dray's), and a hand or two plus robots.
Where the Dray is a patient workhorse, the Courser is the one that is always leaving.

Family sensibility to keep (this is what makes it a Foundry ship): orange-brass riveted plating on
rounded, swollen hull curves; the white trim stripe; green enamel engine housings with louvres;
bare iron drive gear at the stern; round portholes; a raised bridge cabin on the roof with raked
warm-lit glass; the tail aerial with a red wind sock; warm light, key light at 10 o'clock;
"maintained, not replaced" wear (patches, latches, a repainted panel).

Its own identity (your call on how, but it must not read as a shrunken Dray):
- **Smaller**: about 104-112 px long in top and side (the Dray is 144), beam about 36-40 in the
  top view. Same pixel scale as the Dray, so a porthole or a door is the same size on both.
- **A different silhouette** that still reads in solid black at NAV size: e.g. one big
  centreline green engine nacelle instead of the Dray's two side pods, or swept outrigger
  engines; a lean, pointed or chisel bow; a tall swept tail. Fast, but still a Foundry teapot,
  not a fighter. **Unarmed.**
- Paint: the same orange-brass base so the family reads at a glance; give it its own livery
  accent (for example a cream upper hull, a red speed stripe, or a number other than 07).
- One signature detail that tells its story (a mail hatch on the flank with a parcel chute? a
  big lamp on the nose for night runs?).

Rooms must fit later (a stage after this one), so leave room for them in the hull as drawn,
roughly aft to fore: engine room; a workshop (Electrical) and a small hold side by side; a galley
nook; a gangway hall with the side door and a ladder up to the **bridge cabin on the roof**, which
holds the helm. One main deck plus the bridge cabin, like the Dray. The side door with its gangway
is on the port flank as on the Dray.

## Files to write, in `tools/art_src/ships/courser/`
- `hull.md`: the ship definition (hull, machinery, lighting, window, signature, story), in the
  style of the Dray's.
- `key.txt`: start from a copy of the Dray's key; add letters if you need them.
- `top.txt`, `side.txt`, `front.txt`, `rear.txt`: hand-drawn, finished, agreeing with each other
  (top.w == side.w, front.w == rear.w == the beam, front.h == side.h).
- `landmarks.txt` if you use one.
- Check with `python3 tools/art_src/ships/grid.py tools/art_src/ships/courser top side front rear`
  until it reports no problems, and look at the previews it writes.

Then write `tools/art_src/ships/courser/astra_out.md`: what you drew and why, its sizes, and, in
one short section, **your opinion on the names** ("Foundry" for the family, "Dray" for the light
freighter, "Courser" for this one): keep them or suggest better ones, with reasons.
Do not touch the Dray's files or any game code, and do not commit.
