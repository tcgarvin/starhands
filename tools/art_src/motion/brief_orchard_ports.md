# Brief for Astra: guide-light motion for Milkglass and Last Post (15 Dec 2026)

You painted Milkglass and Last Post today (tools/art_src/v4/milkglass.py, lastpost.py; exteriors
game/art/space/port_milkglass.png, port_lastpost.png and their _front layers; berth notes in
tools/art_src/space/port_<id>.txt). They are accepted and in the game. What's missing is their
motion layers, as you did for the four old ports at station scale.

Read `tools/art_src/motion/common_brief.md` (rules and tools), `brief_big_ports.md` (this
kind of job), and your Cinder Cut layers `tools/art_src/motion/port_cinder/` and
`port_cinder_front/` (props.json, astra_out.md) as precedent.

Make `tools/art_src/motion/port_milkglass/`, `port_milkglass_front/` (only if a light on the front
layer should blink with its berth), `port_lastpost/`, `port_lastpost_front/` (same):
- Every berth's guide lights pulse on a shared per-port clock ("milkglass_bay", "lastpost_bay"),
  staggered a little between the five berths so the face feels busy.
- A few tiny signs of life, subtle, long holds, in each port's character: Milkglass: a steam
  vent puffing from the strata, a crawler's lamp on the top shelf, a gallery window run going
  dark and lit; Last Post: a balcony window lit and dark again, a steward's lamp moving along a
  promenade, the LAST POST sign flickering once in a long while.
- Do not change the paintings. Build each with `python3 tools/art_src/motion/motion.py build
  <painting>` and fix every problem it prints.

Touch only those folders; other artists are working in this repo. No git. Write astra_out.md in
each folder; keep your final message short.
