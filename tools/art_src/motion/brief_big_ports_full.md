# Brief for Astra: the motion layer, sweep of the art

You are the pixel artist. You already brought the Brassmoor noodle bar to life
(tools/art_src/motion/brassmoor_noodles/: read its brief.md, props.json and astra_out.md first).
Tim watched it and said "That is awesome. Please continue." Now we do the rest of the art the same
way. Read docs/animation.md (the agreed rules and data format), docs/art-direction-v3.md and
docs/art/v4-quality-bar.md.

## Tim's rules (14 Dec 2026)

- Subtle, like the noodle bar, the workshop fan and the background walkers. No hard budget: give each
  painting what it naturally wants, but never overwhelming. Long holds, small travel, nothing brighter
  than what's painted.
- Declarative: everything you do is frames plus props.json data. Nothing needs new code.
- State: props can react to state with "when". Red alert is not special, just a state; each painting
  decides whether it has anything that reacts (a storage closet with no alarm lamp ignores it).
  Props that should pulse together across rooms share a "clock" name (use "alert" for alert lamps).
  Reflected red light only if it's cheap (a few pixels), not whole-room tints.
- Every moving pixel is hand-placed by you.

## State keys available

| key | where | meaning |
|---|---|---|
| powered | every painting | true unless the room is dark (only the workshop goes dark: it lights as the Electrical puzzle restores power) |
| underway | ship deck rooms | true while the ship is flying, false at the dock |
| alert | ship deck rooms (shared) | red alert |

A prop without "when" always plays. A prop with {"alert": true} only shows in red alert. To make a
variant (e.g. a console's calm readout vs. its alert readout), use two props at the same spot with
opposite "when" ({"alert": false} / {"alert": true}). "rest": -1 hides a now_and_then prop between passes.

## Tools

- `python3 tools/art_src/motion/motion.py crop <painting> <prop> x y w h` writes
  `<painting>/<prop>.base.txt` (the painting's pixels as letters) and grows that painting's key.txt.
- Draw `<painting>/<prop>.txt` ("w h frames", then frames; '.' = painting shows through; where
  something moving is baked into the painting, paint it back to background in every frame).
- `<painting>/props.json` as in the noodle bar.
- `python3 tools/art_src/motion/motion.py build <painting>`: fix every problem it prints.
- Painting keys: rooms under game/art/rooms (brassmoor_docks, workshop -> workshop_lit.png) and ship
  rooms as foundry_tug/deck_<room> (game/art/ships/foundry_tug/deck_<room>.png, 216x104; the
  folder is tools/art_src/motion/foundry_tug/deck_<room>/).
- To look at a painting, render a zoomed copy (e.g. a small python script using
  tools/art_src/v3/pix.py read/scale/write into /tmp) and view it.

When done, write astra_out.md in each painting's folder (what moves, timing, states used, what you'd
like Tim to look at), and keep a short overall summary in your final message.
## This run: the four port exteriors, redrawn at station scale

Tim (15 Dec) asked for the ports to be huge in NAV, with many berths, and you just redrew all four
at 176x224: game/art/space/port_{brassmoor,kettle,sunstead,cinder}.png and their *_front.png
(sources and berth notes in tools/art_src/space/port_<id>.txt and big_<id>_out.md). The old
motion layers for the small Brassmoor and Kettle exteriors no longer fit; they are kept for
reference in tools/art_src/motion/old_small/ (read their astra_out.md: mast dip, gallery shadow,
bay guide lights on a shared clock). Make new motion layers for all eight paintings
(painting keys port_brassmoor, port_brassmoor_front, port_kettle, port_kettle_front,
port_sunstead, port_sunstead_front, port_cinder, port_cinder_front; folders
tools/art_src/motion/<key>/).

What they want, your call within each port's character (docs/art/locations.md):
- Every berth on the face looks in use: its guide/beacon lights pulse on a shared per-port clock
  (e.g. "brassmoor_bay"), staggered a little between berths so the face feels busy. Our berth
  (the "# bay" one near y=112) the same as the rest.
- A few tiny signs of life deep in the structure: a window run going dark and lit, a lift car,
  a Kettle vent flare, a Sunstead sprinkler/pad lamp, a Cinder cutter arc flash (CYAN, rare) and
  red work lamps. Subtle, long holds; the station is far bigger than the ship, so motion is small.
- State: "underway" (true while the player's ship is flying, false at the dock) is available if
  you want the bay guide lights to run only while she's arriving or leaving. Optional.
- The front layers only need motion if a light on them should blink with its berth.
Do not change the paintings themselves. Build each with motion.py build and fix every problem.
