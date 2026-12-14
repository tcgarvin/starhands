## This run: big, slow moves at the Brassmoor freight exchange and docks

Tim, after seeing the sweep (his words): "slow animations that are large are sometimes warranted and
sometimes very good. So I think of the fan in the workshop. That's a good example. I also think of in
the freight area, some evidence of those big containers moving around. There's a crane and some other
things. Even picking something up and moving it somewhere else would be interesting. It doesn't have to
be overwrought, although I'm tempted to make it overwrought, but it doesn't have to be overwrought.
Same for the docking area."

So: real work, slowly. A crane trolley runs along its rail, the hook lowers, picks up a container
(or a crate, a pallet...), lifts, carries it across, sets it down somewhere else, and goes back.
Long holds between moves (the whole cycle can be a minute or two), smooth starts and stops.
Ambitious is welcome; clutter isn't.

## New in the motion layer: paths (docs/animation.md, game/ui/motion.gd)

A prop can have "path": waypoints relative to its "at", looping:
  "path": [{"to": [0, 0], "hold": 4000},
           {"to": [60, 0], "ms": 6000},
           {"to": [60, 0], "ms": 2500, "len": 40, "hold": 1500}, ...]
- It sits at the first waypoint, glides to each next one over "ms" (eased; "ease": "linear" for
  constant speed) and waits "hold" ms there. After the last it starts over, so end where you began.
- "len" crops the prop to that many rows from its top: draw a cable as a tall thin strip and give it
  "len" per waypoint so it pays out and reels in. (len and position both glide.)
- Parts that move together must share a "clock" name (e.g. "freight_crane") and have waypoint lists
  with the same timing, so trolley, cable, hook and load stay locked together.
- A load that is picked up: give it its own path that holds at the pick-up spot while the hook comes
  down, then follows the hook's waypoints, then holds at the drop spot. To make the load "appear"
  only while it's elsewhere, it can sit visibly where it starts: that's the point.
- Props draw in props.json order: later ones over earlier ones.
- Anything that now moves but is baked into the painting must be painted out: add a 1-frame static prop
  (no path) earlier in props.json that repaints the background where the baked crane/hook/load was.

Keep every existing prop in brassmoor_freight and brassmoor_docks unless the new work replaces it
(the docks' swaying hook may become part of the crane's work). Don't touch the docks' arch sky:
passing ships are drawn there by code. Build both with motion.py build and update astra_out.md.
