# Brief for Astra: the berth close-ups (SHIP view, docked)

Tim, 17 Dec 2026: "When we dock with the location ... the nav view has a great visual typically. I
think we also need a good visual for the ship. So a closer up view of the dock around the ship.
We'll need a different one for each location, naturally." And: "there's probably some art in
front of the ship, there's probably some art behind the ship, and that art probably needs to be
animated, and there needs to be sort of an animation of the ship going into the dock as well ...
the actual art is unique per location." And: "we may have multiple motion rigs over time.
Depending on the art, you may decide that we need different motion rigs."

You drew every port from space (`tools/art_src/space/port_<id>.txt`, the 256x224 berth faces NAV
shows) and the three hulls. Now draw the close-up of ONE berth: ours, the `# bay` berth of that
NAV exterior, seen from straight above at the SHIP view's scale (about 3x NAV). The ship view
today draws the hull's top view (`game/art/ships/<hull>/top.png`: dray 144x52, cob 136x56,
courser 112x40, nose RIGHT) on a plain star field even when she's docked. Your painting goes
around her: the berth she sits in. It must read as a zoom into that port's NAV berth (same
structure, same colours, same light), now big enough to see the clamps, the floor, the people.

Read first: `docs/art/locations.md` (your port's column: kind, ramps, shape family, key light,
outside; NEVER another port's dominants), `docs/art/v4-quality-bar.md`, your port's NAV art
`tools/art_src/space/preview/port_<id>.png` and its venues (`docs/art/<id>/`), especially its
ships venue (the docks room): the close-up is the same place from above.

## The picture
- The SHIP picture is 180 to 216 px wide and 56 to 160 px tall (above a puzzle it's a 56 px
  strip). It's centred on the ship's centre. So most of the time we see the ship's whole hull and
  a 20-40 px collar of berth around her; at its tallest, the berth walls above and below.
- Top-down, the camera looks straight down, as in the hulls' top views. Key light as your port's
  column says (the hulls are lit from about 10 o'clock; match or justify).

## Canvas and notes
- `dock_<id>.txt`, exactly **256 wide x 176 tall**, the back layer (everything under the hull).
- `dock_<id>_front.txt`, same size, only what lies OVER the hull, the rest '.'.
- Drawn like NAV's port art: the port is on the RIGHT, the berth opens to the LEFT, and she flies
  in nose-first (nose right) and stays nose-in while moored. Casting off she backs out of the
  berth, then the port swings away off the top or bottom of the picture. The game NEVER mirrors
  the art (Tim saw mirrored numbers), so berth numbers and signs may be painted normally.
- Her centreline is **y = 88**. Notes at the top of `dock_<id>.txt`:
  `# back x` (where her nose stops: the berth's inner end), `# mouth x` (where the berth opens),
  `# rig <name>` (the docking rig, below). Every hull must fit with her nose at `back`: the clear
  slot is at least 150 long and 60 wide (y 58-118) for the biggest hull; walls, cradles and clamp
  roots may close in to fit the hull's outline better than a rectangle. Put `back` at about
  x = 208-216, so the picture, centred on the ship, still has painted berth on the right.
- '.' in the back layer is open space (the game draws stars there). Use it where your port is
  open to space; a port that is solid all round (a lock, a cut) fills every pixel.
- Under her: whatever the berth's floor is (a cradle, water, ice, a root bowl, a mesh). It's
  mostly hidden by the hull, but the courser (112x40) leaves a lot showing; make it worth seeing.

## Front layer (over the hull)
Clamps, collars, gantry arms, tendrils, threads, gangways, hoses that reach onto her: what makes
her look HELD. Keep it light: no more than about 15% of a 144x52 hull, and the middle third of
the hull's length clear (SHIP's roof-off decks draw crew there). Reach from the walls inward.

## Motion (same format as every other painting)
Read `tools/art_src/motion/common_brief.md` and `docs/animation.md`. Your two paintings get motion
keys `dock_<id>` and `dock_<id>_front` (folders `tools/art_src/motion/dock_<id>/` and
`.../dock_<id>_front/`, made by `motion.py crop`). First export your paintings so `motion.py` can
find them: `python3 tools/art_src/ships/grid.py tools/art_src/space/dock dock_<id> dock_<id>_front`,
then copy `tools/art_src/space/dock/preview/dock_<id>_1x.png` to `game/art/space/dock_<id>.png`
(and the same for `_front`). Give each what it naturally wants: guide lights, a crane or loader
going about its work, people on the gangway, water, leaves, threads. Subtle, long holds.

New state keys, set by the game in this view:
| key | meaning |
|---|---|
| docked | true while she's moored |
| docking | true during the 10 s she flies in, or out |
| dock_t | 0 to 1: how far in she is (0 = clear of the mouth, 1 = moored). Rises arriving, falls as she backs out leaving |

New play mode **`scrub`**: a prop whose frame is picked by a number in the state, not the clock:
`"play": "scrub", "by": "dock_t"` shows frame `floor(dock_t * frames)` (the last frame at 1). Use it
for anything that moves WITH her docking: clamps swinging shut, tendrils closing, a lock flooding
or draining, the loom closing, a gangway extending. Use `when` for things that only run docked
(`{"docked": true}`) or only while she's coming in (`{"docking": true}`).

## The rig (how her hull moves in)
The game moves the hull; the art moves around her. Pick the rig that suits your berth and name it
in `# rig`:
- `glide`: she flies in along the centreline from the left and stops with her nose at `back`
  (default; most berths).
- `settle`: as glide, then in the last second she drops 2 px "down" into a cradle (the hull's
  shadow tightens). For cradles, pads, locks.
If your berth wants a different move (she's lowered, hauled, turned), describe it in your notes
precisely (frames, pixels, timing) and use the nearest of these for now; we'll add rigs.

## Rules
- Hand-place every pixel. Your port's ramps, shape family and light ONLY; at a quarter size it
  must be tellable from every other port's close-up, and must not be a recolour of anyone's.
- Letters from `tools/art_src/space/dock/key.txt` only (same as `space/key.txt`); DO NOT edit it.
- Brassmoor's berth is done and Tim liked the direction: look at `dock_brassmoor.txt`, `brassmoor_out.md`
  and `docs/art/docks/brassmoor_phone.png` for the bar, and then make yours as different from it as
  your port is from Brassmoor.
- Check `python3 tools/art_src/ships/grid.py tools/art_src/space/dock dock_<id> dock_<id>_front`
  reports ok, then LOOK at the previews, and make yourself a composite with each of the three
  hulls' `top.png` at her docked spot (nose at `back`, centred on y 88) in a scratch folder under
  /tmp/dock_<id>/, at 1x and 4x, and critique it. Check the 56 px strip crop (y 60-116) too. Eight other ports are being drawn at the same time by
  other runs: touch only your own port's files.
- Write ONLY: your two grids, the two exported PNGs in game/art/space, your motion folders and
  their build output (game/art/motion/dock_<id>*), and notes in `tools/art_src/space/dock/<id>_out.md`
  (what you drew, back/mouth/rig, motion props and states, what to look at). No other files, no git.


# Your port: Kettle Reach (id `kettle`)

Kettle Reach is a refinery cluster on an ice-collector spar: dominant ENAMEL and FLAME, accent ICE, cylinders and domes (pressure tanks, boilers, fat pipes with collars), firebox glow from below and cold window light from above, a few unhurried regulars. Read its column in docs/art/locations.md. Its NAV art is `port_kettle.txt` (our berth is
the `# bay`), and its ships venue is `game/art/rooms/kettle_dock.png`, the Fuel Dock: hose booms swing out to the hull. The close-up is that
berth from above. Suggestion (yours to change if you have a better idea that stays in the column):
Round tank shoulders and domed pressure vessels close round the slot; fat collared pipes run in; the FRONT layer is the hose booms swung out over her with nozzles on her fuel ports; frost and ice shards drift in the open space; firebox glow from grilles below. A good rig: glide, with the hose booms as scrub props swinging out as dock_t rises.
