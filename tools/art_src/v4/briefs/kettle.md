# Brief for Astra: Kettle Reach, three fresh venues and its port exterior

You are the pixel artist; Claude reviews. You painted the v4 Brassmoor venues (Noodle Bar, Docks,
Freight Exchange) in `tools/art_src/v4/venues.py`, and drew the NAV ports in
`tools/art_src/space/`. Thank you: they are the bar.

Tim (14 Dec 2026) wants every location to feel different and unique: its own kind of place,
palette, structures and light. "Aggressive fresh art." Kettle Reach's venues today are recoloured
crops of Brassmoor; they go. Read first, in this order:

1. `docs/art/locations.md`: the rules and the register. **The Kettle Reach column is your spec.**
2. `docs/art/v4-quality-bar.md`: the quality bar (checklist, metrics, the lesson that above ~70%
   edge density a big hall turns to noise).
3. `docs/economy/README.md`, the Kettle parts: a warm refinery town among the ice collectors at the
   belt's edge; fuel is refined from local ice; it's where fuel comes from.
4. `tools/art_src/v4/venues.py` and `tools/art_src/v4/rooms.py`: your Brassmoor code, the helpers,
   the 216x264 contract, feet/crowd/lanes, and `game/core/places.gd` for how a venue is shown.

## Kettle Reach, from the register

- **Kind:** a refinery cluster on an ice-collector spar.
- **Dominant ramps:** ENAMEL (OXIDE ENAMEL SEAFOAM CELADON) and FLAME (EMBER FLARE ORANGE CREAM).
  **Accent:** ICE (DEEPSEA GLASS FROST ICE).
- **Not allowed as dominants here:** NAVY and BRASS (Brassmoor's), GREEN and YELLOW (Sunstead's),
  DEEP and ASH (Cinder Cut's). This is the big change from your Brassmoor work: the shell is not
  navy. Shell and recesses go to OXIDE, SOOT/GUNMETAL/IRON (shared cool neutrals) and VOID. Small
  brass or navy details are fine (a valve wheel, a gauge rim), never a large field.
- **Shape family:** cylinders and domes: pressure tanks, boilers, fat pipes with collars, riveted
  bands, domed hatches, round manways. No big ring arches, no round-window-in-a-curved-wall look
  (that's Brassmoor), no long parallel vaults (Sunstead), no jagged rock and diagonals (Cinder Cut).
- **Key light:** firebox glow from below (FLAME, low and warm, lighting undersides, faces from
  under the chin, the floor), and cold window light from above (ICE/FROST, falling from high
  ports or skylights). Two lights, warm under and cold over. Overall value: darker than Sunstead,
  lighter than Cinder Cut; distinct from Brassmoor in greyscale.
- **Crowd:** a few regulars, unhurried. Fewer people than Brassmoor.
- **Outside (windows, any open sky):** the ice collectors' sails (big thin pale membranes on
  booms, catching ice), drifting ice shards, and **the Steam**: Kettle's sky landmark, a
  reflection nebula of soft ICE and CYAN billows, like breath on glass. Tim (14 Dec): the things
  in the star field are map markers, so a player looks out and thinks "I know that nebula, we must
  be near Kettle". So any window at Kettle shows a piece of the Steam, and no other port shows it.
  Keep it soft and low contrast behind the sails; no navy-violet nebula (that's the Wheel).
- **Button band skin:** OXIDE and CELADON (see `game/data/locations/kettle.json`). The band
  backing in the bottom 24 px should sit with that, not Brassmoor's NIGHT/UMBER.

## The three venues

Each is 216x264, bottom anchored, the button band at y 240-263, the small phone shows from y 104
down, the 180-wide design frame is centred (x 18-197). Same contract as Brassmoor: PNG plus json
{feet, crowd, lanes} (feet in the 180-wide frame; crowd entries (facing, action), player first;
lanes (left, right, sole row) in the full painting). Use `tools/art_src/v4/chars.py` only through
the game (people are drawn by code at the feet spots); don't bake people in except as distant
silhouettes if a scene wants them.

The same slot at two ports must not share a structure. Brassmoor's are: Noodle Bar (a long
counter with shelves under a round window and lanterns), Docks (a gantry berth with a hoist over
the tug, side-on, under a great arch window), Freight Exchange (a crane between cradles, a big
ticker board, a clock).

1. **Cantina** (social, `kettle_cantina`, size "full", 3-4 feet spots, people 32x40). Round, low,
   built around a boiler: the room is a squat drum, a big riveted boiler in the middle or to one
   side is the stove and the heat, its firebox door glowing; stools and a curved bench around it;
   mugs warming on the boiler's collar; a kettle (it's Kettle Reach); a few regulars' things
   (a pipe, a hat on a hook, a card game left mid-hand). High small round skylight or ports
   overhead letting in cold light and a sliver of the Steam. Unhurried, warm at the bottom, cold
   at the top. No long bar counter with shelves (that's the Noodle Bar).
2. **Fuel Dock** (ships, `kettle_dock`, size "mixed": 2 people at feet spots, specks on lanes).
   Hose booms swing out to the hull: a ship lies against the spar while fat articulated fuel booms
   (cylinder joints, collars, hose loops) reach out and couple to her tank port. Pressure tanks
   and a refinery column behind. Show the ice collectors' sails and the Steam beyond. Pick a
   viewpoint that is NOT Brassmoor's side-on gantry berth: e.g. looking along the spar with the
   ship's flank close and partial, or from inside the fuelling gallery out through a manway.
   The ship can be the Foundry tug (her portrait is `tug()` in venues.py) or any hull, partly in
   view. Real passing ships are drawn into window rects whose open sky is VOID
   (`WINDOWS` in venues.py); include a window rect for this venue too if it has open sky.
3. **Co-op Counter** (trade, `kettle_coop`, size "mixed"). A hatch and a chalk board in the tank
   farm: among the big squat tanks, a service hatch in a tank's side with a shelf counter, a
   co-operative's chalk board of prices (FUEL 11, RATIONS 9, PARTS 55 are today's prices; chalk
   lettering in CELADON/BONE on OXIDE or SOOT), a scale or a sample rack of fuel jars glowing, a
   bell to ring for service, a ledger. It sells fuel: make fuel the hero (sample bottles lit from
   behind, a meter, a pump). The tank farm stretches back with catwalks; specks walk them.
   Not a crane, not a ticker board, not a clock (Freight Exchange).

## The port exterior (NAV)

`tools/art_src/space/port_kettle.txt` and `port_kettle_front.txt` (96x80; you drew them) read as
navy and brass with orange windows: Brassmoor's palette. Redraw them to the register: ENAMEL
tanks and domes on a long spar, FLAME firebox windows, ICE accents, and the ice-collector sails on
booms. Keep the size, the `# bay 18 40` and `# inside 34` notes (`game/ui/ship_view.gd` BAYS) so
ships still dock, and keep the front layer's job (the parts in front of a docking ship). Then
redo its motion props (`tools/art_src/motion/port_kettle*`, see `tools/art_src/motion/common_brief.md`
for the tools) so they sit on the new art, and rebuild `game/art/space/port_kettle*.png` and
`game/art/motion/port_kettle*`. Hold a sail glint or an ice shard drift if it's natural.

## Deliverables and rules

- New file `tools/art_src/v4/kettle.py` (import helpers from venues.py and rooms.py; **do not
  edit venues.py or rooms.py**: other painters are working on Sunstead and Cinder Cut at the same
  time). `python3 tools/art_src/v4/kettle.py` writes `game/art/rooms/kettle_cantina`,
  `kettle_dock`, `kettle_coop` (.png and .json).
- Spacehands 96 only, no alpha, `tools/art_lint.sh game/art/rooms game/art/space game/art/motion`
  must pass. Run `python3 tools/art_src/v4/metrics.py` on each; aim at the quality-bar numbers.
- Look at your own work zoomed (render a 3x copy into /tmp and view it), at 1x and at a quarter
  size, and in greyscale next to the Brassmoor venue of the same slot. At a quarter size in colour,
  someone should name the port without reading anything.
- Don't touch game/data, docs, or git. Don't commit.
- When done, write `tools/art_src/v4/briefs/kettle_out.md`: what each painting shows, how it differs
  from Brassmoor's same slot, metrics, what you'd like Tim to look at. Keep a short summary in your
  final message.
