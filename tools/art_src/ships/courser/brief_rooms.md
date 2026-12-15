# Brief for Astra: the Foundry Courser, stage 4 (plan, bridge inset, NAV, distant sprite, motion)

Your four views of the Courser (`tools/art_src/ships/courser/`, preview/four_views.png) passed review:
Claude likes the single barrel, the post hatch, the lamp and the cream roof; it reads as a Foundry boat
and not a shrunken Dray. Keep all three names (Foundry, Dray, Courser), as you advised.

Claude's room check is `rooms_layout.json` here, taken from your clearances. It accepts your layout:
engine x19-38; hold to port (y5-16) behind the post hatch and the workshop (Electrical) to starboard
at x40-53; galley nook x55-64; gangway hall x66-88 with the ladder up into the bridge cabin, which
holds the helm. Adjust a boundary if the art needs it, and update the json to match.

The game reuses the Dray's DECK room paintings for the Courser (same family, same room types), so
there are no room paintings in this run. Draw, in `tools/art_src/ships/courser/`, exactly as you did for
the Dray (`tools/art_src/ships/dray/plan.txt`, `plan_bridge.txt`, `nav.txt`, `far.txt`, and look
at their previews and at `game/ui/ship_view.gd` to see how SHIP and NAV use them):

1. `plan.txt` (112 x 40): the roof-off MAIN deck over the top view's hull, as the Dray's plan.txt.
   Every room readable from above with its furniture: the barrel's drive in the engine room, sacks
   and a few crates by the post hatch, the electrical cabinet and bench, a galley nook, the hall with
   the door, gangway and the ladder. Keep floors calm: 5x5 crew figures are drawn on them by code,
   so leave a clear patch of floor (at least 7x7) in the engine room, the workshop, the hold, the
   galley and the hall, and list each patch's centre.
2. `plan_bridge.txt`: the bridge cabin with its roof off, an inset drawn over the top view at the
   cabin (like the Dray's 36x27 inset), with the helm seat and wheel/console, and a clear 7x7 spot
   at the helm seat. Give its top-left position on the top view and the helm seat centre inside it.
3. `nav.txt`: the small NAV sprite, redrawn by hand at about 36-38 x 14 (the Dray's is 48 x 18 for 144
   long). Same facing; the barrel, fin, lamp and cream roof must still read.
4. `far.txt`: the distant sprite, about 15 x 6 (the Dray's is 20 x 8).
5. Motion, as you did for the Dray (`tools/art_src/motion/dray/top`, `nav`, `plan`: running lamp and
   drive glow underway): make `tools/art_src/motion/courser/top`, `nav` and `plan` with the same
   props and clocks, using `tools/art_src/motion/motion.py crop` then drawing frames, and
   `python3 tools/art_src/motion/motion.py build courser/top` (and nav, plan). The night lamp on the
   bow is a natural running light.

Check every grid with `python3 tools/art_src/ships/grid.py tools/art_src/ships/courser plan plan_bridge nav far`
until it reports no problems, and look at the previews (put the bridge inset over top.png to check).

Then write `tools/art_src/ships/courser/astra_out_rooms.md`: what you drew, and as a list the numbers
the game needs: each room's clear-floor centre on plan.txt (engine, workshop, cargo, galley, hall),
the bridge inset's top-left on the top view, and the helm seat centre inside the inset.
Do not touch the Dray's files or any game code, and do not commit.
