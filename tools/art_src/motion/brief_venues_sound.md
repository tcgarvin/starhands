# Brief for Astra: bring the six new ports' venues to life (16 Dec 2026)

Tim looked at the venues you painted last night for the six new ports and said a lot of what's in
them looks like it should move, but doesn't. He's right: their ports from space have guide lights,
but none of the eighteen venue paintings has a motion layer yet. This run does that, the same way
you did the Brassmoor noodle bar (Tim: "That is awesome"), the docks and the freight exchange.

Read first:
- `tools/art_src/motion/common_brief.md` (Tim's rules, state keys, tools) and `docs/animation.md`.
- Precedent: `tools/art_src/motion/brassmoor_noodles/`, `brassmoor_docks/`, `brassmoor_freight/`
  (brief.md / props.json / astra_out.md).
- The painting scripts and your own notes for your ports: `tools/art_src/v4/<port>.py`,
  `tools/art_src/v4/<port>/astra_final*.md`, `docs/art/<port>/README.md`, and each painting's
  `game/art/rooms/<painting>.json` (its `lanes` are where code walkers stroll and its `windows` are
  where code draws real passing ships: don't draw people walking the floor or ships in windows,
  that's already done in code).

Your ports for this run: Bellweather (bellweather_bandstand, bellweather_mast, bellweather_market) and Undertow (undertow_listening, undertow_lock, undertow_tubes).

For each of the three venues of each port (painting keys `<port>_<venue>`, see game/art/rooms/),
make `tools/art_src/motion/<painting>/` with frames, `props.json` and `astra_out.md`, and build it
with `python3 tools/art_src/motion/motion.py build <painting>`, fixing every problem it prints.

Also Undertow's port from space has no motion layer yet: make `tools/art_src/motion/port_undertow/` (and `port_undertow_front/` only if a front-layer light should blink with its berth) as in `tools/art_src/v4/undertow/brief_r2.md` item 2, with Bellweather's `port_bellweather/` as precedent: each lock mouth's guide lamps pulse on a shared clock "undertow_bay", staggered per berth, plus one or two rare, slow signs of life in Undertow's character. Build it the same way.


What to animate: look at each painting zoomed in and find what it already suggests should move,
in that port's own character: flames and lamps that breathe, steam, water, things that sway or
hang, signs that flicker, screens and gauges, machines that tick over, plants, fabric, birds, fish,
cables, smoke, a figure's small idle (only if a fixed painted figure, never a walker). Typically
three to six props per painting: one or two continuous (a slow loop: lamp breathe, water shimmer,
sway) and a few now_and_then surprises with long holds. Subtle: small travel, long holds, nothing
brighter than what's painted, every moving pixel hand-placed. Where things of one kind repeat
(lamps along a rail, lanterns), give them a shared clock with staggered holds so they don't blink
in unison, as the guide lights do. Price boards and slates must not show changing numbers (real
prices are drawn by code under the picture).

The ships venue of each port shows our ship painted at its berth: leave the hull alone (it is
swapped by code for whichever ship you're on); animate the berth around it.

Don't change any painting, key.txt outside your own motion folders, or anything outside the
folders named above: other artists are working in this repo at the same time. No git.

Check: `tools/art_lint.sh game/art/motion` passes. Then for one or two of your paintings, make a
review GIF the way docs/animation.md describes (snapshot with
`godot --path game --resolution 390x844 --write-movie /tmp/<x>/f.png --fixed-fps 60 --quit-after 600 -- --screen=port --at=<port> --venue=<social|ships|trade> --no-save --no-devbar`
then `python3 tools/art_src/motion/gif.py /tmp/<x> tools/art_src/motion/<painting>/review.gif`), look at
the frames, and fix anything that reads wrong. Keep your final message short: per painting, what moves.
