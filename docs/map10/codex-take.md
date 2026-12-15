# Spacehands — The Long Roads

I'd grow the galaxy along the Brassmoor–Kettle axis, with three new ports beyond each end. Keep the old four close together. They become the familiar, busy middle of a much larger world, where a new hand can learn the ropes before signing on for somewhere distant.

The two new regions are **the Orchard**, an old, settled stretch of space beyond Brassmoor, and **the Sound**, a scattered industrial frontier beyond Kettle Reach.

## 1. The six new ports

**One change to the register.** Reserve an exclusive primary ramp for each new port. Allow secondary ramps to recur, provided the pair is unique. Keep the existing accent ramps out of the dominant pool, and permit accents to recur. A port still has to pass the quarter-size silhouette and greyscale tests. Colour alone should never carry its identity.

### The Orchard

| Register | Milkglass | Bramblewick | Last Post |
|---|---|---|---|
| Position | (-8, -6) | (-8, 6) | (-16, 0) |
| Kind | Salt moon, settlement on its frozen sea | A living tree grown in vacuum, inhabited between its roots | A retired colony liner, permanently moored |
| Makes | Fuel from buried ice | Crops from fruiting chambers | Rations in the old passenger kitchens |
| Needs | Parts, rations | Fuel, parts, rations | Crops, fuel, parts |
| Dominants | SHELL, STEEL | MOSS, COCOA | PEACH, SHELL |
| Accent | ICE | PLUM | RED |
| Shapes | Thin horizontal strata, stepped shelves | Forks, knuckles, branching fingers | Ranks of tall rectangular doors and deep lintels |
| Light | Near-white reflected daylight rising from the snow | Broken lime light through leaves, deep shade | Soft peach light from one continuous wall of windows |
| Outside | Salt flats, tiny crawler tracks, a black horizon | Roots disappearing into space, loose seed pods | An endless procession of empty passenger balconies |
| Social | The Baths, steaming salt pools | The Swing, hammocks strung between roots | Ballroom, with a little mechanical orchestra |
| Ships | A trench cut below the ice | Grappling tendrils enclosing each hull | The old lifeboat launch doors |
| Trade | Salt auction on numbered steps | Pick-your-own hanging baskets | Baggage carousel and claim tickets |

Last Post should be the place people make a special journey to visit. Someone has kept the ballroom polished for a hundred years after the last paying passenger left.

### The Sound

| Register | Bellweather | Stitch | Undertow |
|---|---|---|---|
| Position | (18, -6) | (18, 6) | (26, 0) |
| Kind | Floating town in a planet's upper atmosphere | Shipyard woven from tensioned cables | Submerged settlement on an ocean world |
| Makes | Fuel from atmospheric condensate | Parts from ore and fuel | Crops from kelp beds |
| Needs | Parts, rations | Ore, fuel, rations | Fuel, parts, rations |
| Dominants | VIOLET, PEACH | NEON, STEEL | BLUE, NEBULA |
| Accent | SAND | CYAN | ICE |
| Shapes | Tapered kite sails and trailing pennants | Square mesh, basket weave, interlocking combs | Droplets, scallops and hanging lobes |
| Light | Lavender sunset at floor level, bright silhouettes | Hard green-white strip light from the left, stark shadows | Dim blue light rippling down through water |
| Outside | Thunderheads far below, weather balloons | Unfinished hulls hanging in the web | Kelp forests, enormous passing shadows |
| Social | The Bandstand, a wind-powered organ | The Quilt, a communal repair and sewing loft | The Listening Room, with hydrophones |
| Ships | A windward mast with tether collars | A loom that opens around the ship | A flooded lock draining around the hull |
| Trade | Weather market under snapping awnings | A wall of dispensing drawers | Pneumatic goods tubes from the seabed |

All six get a **256×224 berth-face painting**, five numbered berths, guide lights and real neighbouring ships. At Undertow, the ship enters a pressure lock. At Bellweather, it ties up above the clouds. Neither needs a tiny planet sprite standing in for a destination.

## 2. Five goods are enough

Ten ports already take us from 20 warehouse rows to 50. Keep the existing recipes.

- **2 crops → 1 ration**
- **2 ore + 1 fuel → 1 part**
- Local extraction produces fuel, crops or ore directly.

I would relax the single-source rule for fuel and crops. Otherwise every outer settlement depends on a long chain of robots successfully relaying essentials. Keep Cinder Cut and its miners the sole ore source. That gives the middle of the map lasting importance.

Start new settlements at **4 fuel, 6 rations and 1 part consumed daily** each. Trial Milkglass and Bellweather at 24 fuel each, Bramblewick and Undertow at 24 crops each, Last Post at 18 rations and Stitch at 6 parts. These are calibration guesses. Stitch alone adds demand for 12 ore daily, so check the miners' output before committing.

Give each good a list of producers in the goods sheet.

## 3. Locals and expresses

Keep all five existing lanes. Add two four-sided circuits.

```text
              Milkglass
             /         \
    Last Post           Brassmoor
             \         /
             Bramblewick

             Bellweather
             /          \
    Kettle Reach        Undertow
             \          /
                Stitch
```

Add **one local Dray per new edge**, staggered around each circuit. Resist automatically doubling every new lane's fleet. Eight new locals and three express Coursers give us 23 ships including the miners.

| Express | Docks at | Passes without stopping |
|---|---|---|
| Night Mail | Last Post ↔ Kettle Reach | Milkglass, Brassmoor |
| Blue Ribbon | Brassmoor ↔ Undertow | Kettle Reach, Bellweather |
| Buttonhook | Bramblewick ↔ Stitch | Brassmoor, Kettle Reach |

A hand travelling Last Post to Undertow takes Night Mail to Kettle and changes to a local via Bellweather or Stitch. Show the next available berths and connecting departure estimates before they sign on. An alternative for a long idle session is to ride the locals to Brassmoor and take Blue Ribbon all the way out.

**One express crossing is one voyage.** Keep the two docking endpoints and add an ordered `via` array. Sum the lane lengths for crossing time, freight fees and distance pay. Map total distance travelled onto the current segment. Reverse the path on the return.

This preserves the existing timetable, crew, shift and contract model. Only endpoints trigger cargo work, refuelling, delivery, shore leave and voyage settlement. Sightings need to compare ships on their current segment.

In NAV, a passing port fills the background, its numbered berths sliding past with the engines still running. The heading changes, the sky swings round, and a small caption reads **PASSING BRASSMOOR · NEXT STOP KETTLE REACH**. No arrival bell.

## 4. Two new skies

- **The Wishbone**, at (-15, -4). A broken comet with two long, diverging MOSS and LIME tails and a scattering of bright fragments between them.
- **The Chimes**, at (25, 4). A chain of five eclipsing moons, diminishing in size, each showing a different narrow PEACH crescent.

Use the existing 12-unit regional visibility rule, individually drawn near and far sprites, and dim chart marks. Keep both compass galaxies.

## 5. Make the chart feel enormous

Keep sunward to the right. The new map is 42 units tall and 12 across, ideal for portrait.

Give the chart the whole sheet. At **10 pixels per unit** the galaxy is 420 pixels tall. Open centred on the hand, allow vertical dragging, and put a small overview button beside a recenter button. The overview fits the entire network at roughly five pixels per unit.

Replace the permanent traffic lists with a bottom drawer for the selected port or ship. Preserve the 16-pixel tap radius. Draw locals as dots, expresses as little chevrons, and your ship in gold. Selecting an express lights its entire path, with solid rings at stops and hollow diamonds at passes. Mark The Scree separately.

Let the next region peek over the edge of the screen. Discovering that the road continues is half the point.

## 6. Risks and cuts

The biggest economic risk is starving Stitch while warehouses between it and Cinder appear healthy. Run the robot month, busy-miner scenario and deterministic replay tests. Retain the existing 0.3–2.5× target bounds, six-hour capacity limit and freight conservation checks. Also count unmet consumption, which currently lapses silently. These proposed rates haven't been simulated.

The art bill is **18 venues, six exteriors and two landmark families**, before motion layers. If constrained, ship the Orchard first with Night Mail. That delivers seven ports and proves multi-hop travel immediately. Cut secondary animation passes and fleet variety next. Keep the distinct interiors, giant berth faces and v4 quality bar intact.