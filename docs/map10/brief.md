# Brief: double the map to ten ports, with multi-hop voyages

Spacehands (this repo): a cozy, phone-portrait (180x320), 16-bit pixel-art space MMO in the
spirit of Puzzle Pirates, with an idle side. Godot 4, GDScript. Read first:
`docs/economy/README.md` (the four-port economy as built), `docs/art/locations.md` (the
location register and its rules), `docs/art/v4-quality-bar.md`, `game/core/world.gd` (ports,
lanes, ships as pure functions of galaxy time), `game/core/economy.gd`, `game/data/economy.json`,
`game/core/landmarks.gd`, `game/ui/sheets/chart_sheet.gd`, `docs/mining/README.md`.

## Tim's ask (15 Dec 2026, verbatim in spirit)
"Let's keep growing the size of the map. I think we could probably double it, go up to 10
planets. We need to see some scale on that chart. One of the things that's going to come out
of that is we're going to need to make sure that ships can do multi-hop traversal without
docking at every thing along the way, or landing at planets along the way. And then all the
art for all those places as well."

Standing rules from Tim: every location must feel unique (its own kind of place: moons,
stations, worlds; its own theme, palette, shape family, light; never a recolour). Ports render
at station scale in NAV with numbered berths. Sky landmarks mark regions of the map. Keep the
economy stable in the headless sim. Ship ownership is being designed elsewhere right now: do not
design ownership, buying ships or player trading.

## Today
Four ports: Brassmoor (0,0) ring station hub, Kettle Reach (10,0) refinery spar, Sunstead
(5,-6) glasshouse ring, Cinder Cut (5,6) hollowed asteroid; plus The Scree (a mining field).
Map -y is sunward. Five lanes, two ships per lane (a quick Courser with a 30-crate manifest,
a slow Dray with 60), two robot miners. Five goods: ore (Cinder), crops (Sunstead), fuel
(Kettle), rations (Sunstead, Brassmoor galleys), parts (Brassmoor from ore+fuel). Every ship
runs a two-port route back and forth, docking at both ends. Landmarks: the Lamp (star, far
sunward), the Steam (nebula past Kettle), the Ember Veil (dust past Cinder), Tallow (ringed
giant over the trunk), two compass galaxies (the Wheel west, the Needle east).

Ramps of Spacehands 96 already claimed as dominants: NAVY, BRASS (Brassmoor), ENAMEL, FLAME
(Kettle), GREEN, YELLOW (Sunstead), DEEP, ASH (Cinder). Accents: PLUM, ICE, SAND, RED/CYAN.
The 24 ramps: NAVY STEEL IRON ASH SAND BRASS FLAME YELLOW SHELL PEACH COCOA DEEP PLUM VIOLET
NEBULA BLUE ICE CYAN ENAMEL GREEN MOSS LIME RED NEON. Note: there are not enough unclaimed
ramps for six new ports to each claim two unique dominants; the rule needs to bend somehow.
Shape families claimed: big curves; cylinders and domes; long parallel arches; jagged rock
and diagonals.

## What we want from you (800-1300 words, Markdown)
1. Six new ports (ten in all). For each: name, kind of place (vary them: moons, worlds,
   stations, something stranger), map position, what it makes and needs, and a register
   column: dominant ramps, accent, shape family, key light, outside, social/ships/trade
   venues (each different from every other port's same slot). Say how you bend the ramp rule.
2. Goods: do we add any? (Keep it small; every good is a row at every port.) Recipes.
3. The lane graph and multi-hop: which lanes, which ships run express routes that pass
   through ports without docking, and how that should look aboard (NAV) and on the chart.
   How does a hand get from one corner of the map to the other?
4. New sky landmarks for the new regions (one per new region, unlike any other).
5. The chart at this scale on a 180 px wide phone: how to make the map feel big.
6. Risks, and what to cut if the art budget is the constraint.
Be concrete. Disagree with the brief where it's wrong.
