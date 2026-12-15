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
