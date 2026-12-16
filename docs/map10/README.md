# Ten ports, two new regions, and express runs

15 Dec 2026, overnight. Tim (from bed): "Let's keep growing the size of the map... double it, go up to
10 planets. We need to see some scale on that chart... ships can do multi-hop traversal without
docking at every thing along the way... and all the art for all those places as well."

Two independent takes in this folder (`claude-take.md`, `codex-take.md`, written from `brief.md`);
this is the merge. Codex's map, ports and goods won; where they differ from mine is at the end.

## The shape: a long road, sunward to the right

The old four stay where they are, close together: the busy middle, where a new hand learns the
ropes. The map grows along the trunk, three new ports beyond each end, so it is about 44 units long
and 14 wide (the old map was 10 by 12). On a phone the trunk runs down the page, so a long map is
the right shape: the chart scrolls.

- **The Orchard**, beyond Brassmoor: old, settled space. Milkglass, Bramblewick, Last Post.
- **The Middle** (the old four): Brassmoor, Kettle Reach, Sunstead, Cinder Cut.
- **The Sound**, beyond Kettle Reach: a scattered industrial frontier. Bellweather, Stitch, Undertow.

```text
                 Milkglass ─────────┐
               /                    Brassmoor ──── Sunstead ──── ...
      Last Post                      |   \           |
               \                     |    Cinder Cut |
                 Bramblewick ────────┘         \     |
                                          Kettle Reach
                                         /           \
                               Bellweather           Stitch
                                         \           /
                                           Undertow
```
(Chart orientation; see the chart itself for the real picture.)

| Port | id | Kind | At | Makes | Region |
|---|---|---|---|---|---|
| Milkglass | milkglass | A settlement on the frozen salt sea of a small moon | (-7, -7) | fuel (ice under the salt) | Orchard |
| Bramblewick | bramblewick | A living tree grown in vacuum, people live between its roots | (-9, 5) | crops (fruiting chambers) | Orchard |
| Last Post | lastpost | A retired colony liner, moored for good | (-17, -1) | rations (the old passenger kitchens, from crops) | Orchard |
| Bellweather | bellweather | A floating town in a gas giant's upper air | (17, -7) | fuel (condensate from the clouds) | Sound |
| Stitch | stitch | A shipyard woven from tensioned cables | (19, 5) | parts (from ore and fuel) | Sound |
| Undertow | undertow | A town on the sea floor of an ocean world | (27, 1) | rations (kelp and fish) | Sound |

Each new kind is unlike the old four (ring station, refinery spar, glasshouse ring, hollowed
asteroid) and unlike each other: a moon's surface, a living thing, a ship, a planet's sky, a
structure with no hull at all, and underwater.

## Goods: still five
Ten ports take the warehouse from 20 rows to 50. No new goods in this step; every new port makes one
of the five. Two regions, each fed mostly from home, each missing one thing:
- The Orchard makes its own fuel, crops and rations, and needs **parts** from Brassmoor.
- The Sound makes its own fuel, parts and rations, and needs **ore** from Cinder Cut (Stitch's works).
So "fuel comes from Kettle" becomes "fuel comes from Kettle, Milkglass and Bellweather", and ore
stays Cinder Cut's alone, which keeps the middle important. The goods sheet lists every producer.

## Lanes: two circuits on the trunk
The five old lanes stay. Eight new ones make a four-sided circuit at each end of the trunk:
Brassmoor-Milkglass, Milkglass-Last Post, Last Post-Bramblewick, Bramblewick-Brassmoor;
Kettle-Bellweather, Bellweather-Undertow, Undertow-Stitch, Stitch-Kettle. Thirteen lanes.

One local per new lane (not two: berths come with players), alternating quick Coursers and slow
Drays, and three express Coursers.

## Express runs (multi-hop)
A ship's route still has two ends, where she docks. An express adds an ordered **via** list: ports
she passes without docking. Her path is real lanes end to end; her leg is the whole path (pace times
its length); her freight goes end to end and pays by the whole distance; her hands' fare covers the
whole run. Only the ends have a turnaround, cargo work, refuelling, deliveries and stepping ashore.
`World.route_path`, `voyage_path`, `path_point`, `path_marks`, `map_pos`, `shortest_path`.

| Express | Docks at | Passes without stopping | What she carries |
|---|---|---|---|
| Night Mail | Last Post, Kettle Reach | Milkglass, Brassmoor | rations east, fuel and parts west |
| Blue Ribbon | Brassmoor, Undertow | Kettle Reach, Bellweather | parts out, rations home |
| Buttonhook | Cinder Cut, Stitch | Kettle Reach | ore for the Stitch works |

- **NAV**: as she passes a via port its berth face slides by above her lane, its ships at their
  berths, her engines still running; the sky turns with her heading on each lane; the route plate
  says "via ...". No arrival bell.
- **The chart**: an express's dot follows the lanes; tapping her lights her whole path.
- **Getting across the map**: Last Post to Undertow is Night Mail to Kettle, then a Sound local; or
  the Orchard locals to Brassmoor and Blue Ribbon all the way out. Teleport (10 CR) stays.
- **Sightings** compare ships on the lane they are on now, so an express sees the locals she passes.

## Sky landmarks for the new regions
- **The Wishbone** (-21, -6), the Orchard: a broken comet, two long diverging tails with bright
  fragments between them. Regional.
- **The Chimes** (30, -3), the Sound: a chain of five eclipsing moons, each smaller than the last, each
  a different thin crescent. Regional.
The Steam (16, 1) now sits at the Sound's inner edge, the Wheel and the Needle stay the compass.

## The chart
At this size the chart is the whole sheet, a map you drag in any direction at a fixed scale, the same
both ways (14 px a unit, so about 770 px long and 270 px across against a 172 x 290 px page; nothing is
squeezed to the phone's width). Dragging is held to the map's bounds plus a few pixels. It opens
centred on you; a corner button fits the whole network. Port names sit under their ports, kept whole on
the page while any of the ring is. Region names sit faint in the space between ports. Expresses are chevrons,
locals dots, you gold. The lists under the map became a line for what you tapped.

## The art
Eighteen venues, six berth faces (256x224, five numbered berths, guide lights, real ships at their
berths, as `docs/art/locations.md` "The ports from space"), and two landmarks with chart marks. Three
art threads, two ports each, by Astra against the register. Until each lands, a port uses placeholder
venues (allowed for a day or two by the register) and no exterior in NAV.

## Where Codex and I differed
- **Map shape**: I put the new six in a ring around the old four; Codex stretched the map along the
  trunk. Codex's: it fits a portrait chart and makes the middle the crossroads. Adopted.
- **Goods**: I added timber, glass and tea; Codex kept five. Codex's: 50 rows are enough to calibrate,
  trading screens wait for owned ships, and new goods would want new chains. A good for Tim to decide
  later.
- **Ramps**: both bent the rule the same way (an exclusive primary ramp, secondaries may recur as a
  unique pair). I tidied Codex's so no port's primary is anyone else's secondary.
- **Ports**: we both had a shipyard, a cloud town, an ocean town and a forest. Codex's Last Post (a
  liner kept polished a hundred years after the last passenger) and Milkglass are better than my desert
  and twilight worlds. Codex made Undertow grow crops; I made it make rations so the Sound feeds itself.
- **Express ore run**: Codex's third express was Bramblewick to Stitch; Stitch needs ore, so it's
  Cinder Cut to Stitch via Kettle.

## What's built (15 Dec 2026, overnight)
- `World.PORTS` (with `region`), `REGIONS`, `LANES`, eleven new ships (`saltlick`, `whistle`, `dowager`,
  `acorn`, `skylark`, `plumb`, `barnacle`, `bobbin`, and the expresses `nightmail`, `ribbon`, `buttonhook`).
  Path helpers: `route_path`, `voyage_path`, `path_length`, `route_length`, `path_point`, `path_marks`,
  `map_pos`, `shortest_path`. `voyage_times` and `ship_at` carry `via`. Sightings by the lane a ship is on.
- Economy rows for the six (`game/data/economy.json`); contract fees by the whole run.
- NAV: follows the path and heading; a via port's berth face slides past with PASSING <PORT>. Route plate
  diamonds and "via"; ORDERS lists the passes. LEAVE SHIP from an express goes to the nearest port on her path.
- Chart: drag any way (2D, clamped to the map), centred on you, ALL/YOU, region names, edge arrows naming
  the ports past the top and bottom (little arrows for ones off the sides), chevrons for expresses, tap a
  ship for her run. Dev: `--open=chart --chart=all`, `--chart-pick=<ship>`, `--chart-pan=<dx>,<dy>` (a drag
  in page pixels after opening).
- Location data for the six with temporary placeholder venues (`game/data/locations/<id>.json`).
- Art: three threads (Milkglass and Last Post with the Wishbone; Bellweather and Undertow with the Chimes;
  Bramblewick and Stitch).

