# Brief for Astra: the Foundry Cob, stage 4 (plan, bridge inset, NAV, distant sprite, motion)

Your four views of the Cob (`tools/art_src/ships/cob/`, preview/four_views.png) passed Claude's review:
the diagonal grip with the bite of sky between the jaws reads at every size, the hopper with its
scraps of all six Hew ores tells the story, the twin bells and spread feet make her squat and heavy,
and she is plainly a Foundry boat and not a Dray with a claw. Keep the name Cob, as you advised.

Claude's room check is `rooms_layout.json` here, taken from your clearances, and accepts them:
engine x17-34; ore hold to port (x36-58, y5-26) under the hopper, where the **Mining** station is
worked; workshop (Electrical) to starboard (x36-58, y28-48); galley nook x60-72; gangway hall x74-90
with the ladder (x77-83, y30-36) up to the bridge cabin, which holds the helm. Adjust a boundary if the
art needs it and update the json to match.

The game reuses the Foundry family's DECK room paintings, so there are no room paintings in this run.
Draw, in `tools/art_src/ships/cob/`, as you did for the Dray and the Courser (look at
`tools/art_src/ships/courser/plan.txt`, `plan_bridge.txt`, `nav.txt`, `far.txt`, their previews,
`astra_out_rooms.md`, and `game/ui/ship_view.gd` to see how SHIP and NAV use them):

1. `plan.txt` (136 x 56): the roof-off MAIN deck over the top view's hull. Every room readable from
   above with its furniture: both drives in the engine room; in the ore hold, ore bins or a heap under
   the hopper chute and a Mining console against its forward wall; the electrical cabinet and bench;
   the galley nook; the hall with the door, gangway and ladder. The grapple stays as drawn outside the
   hull. Keep floors calm: 5x5 crew figures are drawn on them by code, so leave a clear patch of floor
   (at least 7x7) in the engine room, the workshop, the ore hold (by the Mining console), the galley
   and the hall, and list each patch's centre.
2. `plan_bridge.txt`: the bridge cabin with its roof off, an inset drawn over the top view at the
   cabin, with the helm seat and controls (perhaps the grapple levers too: the helm looks over the
   jaws), and a clear 7x7 spot at the helm seat. Give its top-left on the top view and the helm seat
   centre inside it.
3. `nav.txt`: the small NAV sprite, redrawn by hand at about 46 x 19 (your silhouette study). The
   grapple, the hopper and the twin bells must read.
4. `far.txt`: the distant sprite, about 18 x 8.
5. Motion, as for the Dray and Courser (`tools/art_src/motion/courser/top`, `nav`, `plan`: running lamp
   and drive glow underway, same props and clocks). Make `tools/art_src/motion/cob/top`, `nav` and
   `plan` using `tools/art_src/motion/motion.py crop` then drawing frames, and
   `python3 tools/art_src/motion/motion.py build cob/top` (and nav, plan). The jaw floodlights are a
   natural running light.

Check every grid with `python3 tools/art_src/ships/grid.py tools/art_src/ships/cob plan plan_bridge nav far`
until it reports no problems, and look at the previews (put the bridge inset over top.png to check).

Then write `tools/art_src/ships/cob/astra_out_rooms.md`: what you drew, and as a list the numbers the
game needs: each room's clear-floor centre on plan.txt (engine, workshop, cargo, galley, hall), the
bridge inset's top-left on the top view, and the helm seat centre inside the inset.
Do not touch the Dray's or Courser's files or any game code, and do not commit.
