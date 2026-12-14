# Kettle Reach, revision 1 (Claude's review)

You did it: at a quarter size all three read as one place and nothing like Brassmoor. Green
enamel, firebox orange, the sails across the Steam, the chalk board and the lit fuel bottles are
exactly the identity. The NAV port is now unmistakably Kettle. Keep all of that. This round is
about care and density, not identity. Read your first brief (`kettle.md`) and your notes
(`kettle_out.md`) again, then revise `tools/art_src/v4/kettle.py` (and nothing in venues.py or
rooms.py; other painters are working at the same time).

## All three
- **Flat regions.** flat>64 is 125-167 against a target of 50 (Brassmoor 51-116). The big
  culprits are the broad enamel walls and tank bodies, which read as smooth plastic. Give the
  enamel what the bar asks: riveted seams on the tanks' bands, chipped edges (CELADON flecks
  where hands and boots touch), weld lines, drip stains under valves, a patch plate, stencilled
  numbers. Quiet walls may stay quiet up to 24x24, working surfaces never above 16x16. Don't
  push edge% past ~65: value hierarchy first.
- **The cold light from above** is clear in the Cantina but almost absent in the Dock and the
  Co-op. Each needs a visible cold key from high up (FROST/ICE spill on tank tops, catwalk rails,
  the tops of heads' positions), against the warm firebox light from below. Two lights.
- **Belongings and signs of use** (quality bar: 14-22 distinct props per venue, 4-8 small
  belongings, three signs of recent use). Today the Cantina has roughly the kettle, mugs, cards
  and stools; the Dock and the Co-op have few small things. Some ideas, use your own: Cantina: a
  coat and helmet on a peg, a coal or ice-pellet scuttle with a shovel by the firebox, a
  pipe-and-tobacco tin, a dart board or a pinned photo, socks drying on the boiler's rail, an
  old wireless. Dock: a hose reel, drip tray, wheel chocks, a clipboard on a hook, a gauge panel
  with a tag, a lunch tin on a bollard, a dented fuel drum, warning chalk on the deck. Co-op: a
  coin tray, a queue rope or rail, a stool behind the hatch, crates of empties, a tally slate,
  a cat asleep on the warm counter, a notice board with pinned slips.
- **Floor glow:** the orange spill on the floor in the Dock and the Co-op reads like flames on the
  deck rather than light. Keep it to two solid spill bands with a hot core (as in the bar), and
  give it a visible source (a firebox, a heater grille, a lit hatch) nearby.

## Each
- **Cantina:** good. Make the drum feel round and low overhead too (a curved ceiling rib, the
  flue going up through it). Fill the bare wall panels left and right with life.
- **Fuel Dock:** the booms are the hero and they read. The far tank row repeats one shape: vary
  heights, a column, a flare stack, a lit window. The bottom third (y 180-240) is thin: that's
  where people stand, so give it the deck furniture listed above, and a projecting foreground
  piece (a bollard, a hose loop) for depth.
- **Co-op Counter:** the far tanks repeat too; vary them and add life to the catwalk (a lamp, a
  hanging hose, a valve wheel). The hatch is great.

Then: rebuild, `tools/art_lint.sh game/art/rooms`, metrics, look at 1x, 3x and quarter size.
Update `kettle_out.md` (add a "Revision 1" section with before/after numbers) and give a short
summary in your final message. No git.
