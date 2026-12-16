# Ports and a simple freight economy

> **The current rules are in "Prices and upkeep (15 Dec 2026)" at the end.** The parts above it are history.

14 Dec 2026. Agreed with Tim (decisions below). Two independent takes are in this
folder (claude-take.md, codex-take.md, written from brief.md); this is the merge.

**Built 14 Dec 2026** (see "What's built" at the end): the four ports and five lanes, the 2D chart,
warehouses, prices, contracts on NPC voyages, named Hoist crates, the Exchange and flat NPC hand pay.

## In one paragraph
Each port runs a public warehouse that holds a stock of every good and always quotes a price
to buy and to sell. Stock moves for three reasons only: the port's own works make and use
goods at fixed rates, cargo arrives and leaves on ships, and players trade. Price is a pure
function of stock. Ports post freight contracts when they see a shortage coming, and NPC ships
carry them on their existing timetables, so the cargo a hand moves in Hoist is real cargo
that someone is waiting for. There are no NPC brains, order books or price discovery: the
economy is a small machine that players push on, not a simulation they have to read.

The test (Codex's): a hand aboard Molly's Folly can say why she's going to Kettle Reach, what's
in her hold, and why getting there twenty minutes sooner matters.

## The map: two new ports, four in all

| Port | Kind | Identity | Makes | Needs |
|---|---|---|---|---|
| Brassmoor | HUB | The crowded ring: machine shops, slips, noodle stalls | parts (from ore and fuel) | ore, fuel, rations |
| Kettle Reach | FRONTIER | A warm refinery town among the ice collectors at the belt's edge | fuel (from local ice) | parts, rations |
| Sunstead (new) | FARM | Long glasshouses turning slowly under an artificial summer | crops, rations (from crops) | fuel, parts |
| Cinder Cut (new) | MINE | A mining settlement built into the hollow end of an asteroid | ore | fuel, rations, parts |

```text
              Sunstead
              /      \
       Brassmoor ─── Kettle Reach
              \      /
             Cinder Cut
```

Five lanes. Brassmoor to Kettle stays the busy trunk. Each new port has a lane to both old
ones, and there is no Sunstead to Cinder Cut lane, so feeding the miners means carrying
rations through a crossroads. Every port's raw material is fixed and learnable: fuel comes
from Kettle, ore from Cinder Cut, crops from Sunstead.

Why two, not three: each port costs three venue paintings, and two is enough for each industry
to have its own home. Ice stays a local resource at Kettle (no separate ice port), so "Kettle is
where fuel comes from" holds. An ice moon, a shipyard and a trading post are the obvious next
ports and are not designed here.

Kettle's dark trade slot opens as the **Co-op Counter**: selling fuel is the most important
thing to teach there. That is one more painting (seven new in all).

Ships keep the existing two-port timetables. Two ships per lane, a quick hull paired with a
slow one: reassign the ten existing ships before commissioning more (Long Auger belongs on
Cinder Cut to Brassmoor). More ships per lane come with players, not before.

## The map and the sky
The map is two-dimensional, with fixed coordinates (map units; a lane's crossing time scales
with its length):

| Port | x | y |
|---|---:|---:|
| Brassmoor | 0 | 0 |
| Kettle Reach | 10 | 0 |
| Sunstead | 5 | -6 (sunward) |
| Cinder Cut | 5 | 6 |

16 Dec: the landmarks are retired. The sky is now one quiet texture over the whole map, not tied
to ports or regions (`docs/art/locations.md`, "The sky field"). The rest of this section is history.

Tim, 14 Dec: the things in the star field are map markers. Each region has a landmark
(`docs/art/locations.md`): the Lamp (the star, sunward over Sunstead), the Steam (a nebula
beyond Kettle), the Ember Veil (a dust cloud beyond Cinder Cut), Tallow (a ringed giant over
the trunk), and two far galaxies seen from everywhere as a compass, the Wheel behind Brassmoor
and the Needle opposite it.

How they show, as a pure function of where you are (no state):
- Each landmark has a map position and a distance class: near (Tallow), regional (the Steam,
  the Ember Veil), far (the Lamp, the galaxies).
- Aboard, NAV's picture is the sky to one side of her lane. A landmark's place across the
  picture comes from its bearing against her heading: ahead at the right edge, abeam in the
  middle, behind at the left. As she flies, near things sweep past, regional things slide
  slowly and far things barely move. Near and regional things also grow as she closes on them.
  So on the trunk you watch Tallow come up and pass, with the Steam ahead and growing on the
  way to Kettle; on the run to Cinder Cut the Ember Veil fills the sky.
- At a port, the windows and the port exterior show that port's own landmark and whatever else
  its bearing puts in view.
- The chart draws the landmarks faintly at their map positions, so the sky and the chart teach
  each other.

Built 14 Dec (`game/core/landmarks.gd`, art in `game/art/space/sky_*`); it replaced the three
looping backdrops in `ShipView`. Port positions live in `World.PORTS`; the chart is 2D (trunk down the
page, sunward to the right).

## Goods: five, and three recipes

| Good | Where it comes from | Reference value |
|---|---|---:|
| Ore | Extracted at Cinder Cut | 12 CR |
| Crops | Grown at Sunstead | 4 CR |
| Fuel | Refined from local ice at Kettle | 14 CR |
| Rations | 2 crops → 1 ration (Sunstead; Brassmoor's galleys at half Sunstead's rate) | 10 CR |
| Parts | 2 ore + 1 fuel → 1 part (Brassmoor) | 48 CR |

One unit is one manifest crate (fuel travels in one-tonne cells). Fuel, rations and parts are
the upkeep goods: every port uses them, and every ship's stores already are fuel, rations and
spares, so demand never ends (Puzzle Pirates gets the same from items wearing out).

Cut: separate metal and smelting, ice as a traded good, tools, machinery, chemicals, quality
grades, spoilage, passengers as cargo. Each comes back only when someone has an interesting
decision to make with it.

## Warehouses and prices

Per port, per good, one row (twenty rows in all):

```json
{"port": "brassmoor", "good": "ore", "stock": 320, "reserved": 40,
 "target": 400, "capacity": 1200, "base": 14}
```

- `target` covers about a day of expected use. Producers get a cheaper `base` than consumers.
  Kettle's 11 CR fuel and Brassmoor's 14 CR fuel stay as anchors.
- Every 15 galaxy minutes the authority settles production and use. A recipe runs only as many
  whole batches as its inputs and output space allow, so a short link shows downstream within
  hours: that is the production chain, and players can see it. Unmet use just lapses; nobody
  accumulates a week of hunger. Starting hourly rates: 40 ore at Cinder Cut, 48 crops at
  Sunstead, 32 fuel at Kettle, 12 parts at Brassmoor. These are guesses for the calibration
  test to correct.
- Price from available stock (Codex's formula):

```text
available = stock - reserved
pressure  = clamp(1 - available / target, -1, 1)
mid       = base * (1 + SWING * pressure)       # SWING = 0.30 to start
warehouse buys from you at floor(mid * 0.95), sells to you at ceil(mid * 1.05)
```

  Show real quotes and real stock words ("plenty", "short"), never the sine-wave drift that
  `Places.price` has today. SWING is the one knob for how much trading pays: 0.30 keeps it
  cozy; a wider swing (Claude's take had up to 2x) makes hauling to a shortage pay more.
- **A quote walks the curve.** A sale of 40 crates is priced unit by unit as stock moves,
  committed atomically against the warehouse's revision. A thousand captains arriving with
  fuel fill the warehouse, quotes fall, and eventually it stops buying. That is the main
  defence against a crowd or bots all running the best trade.
- A quarter of target stock is protected for the port's own works and public service.
- **No one strands.** Every port sells emergency fuel for one crossing, at a premium, from a
  reserve outside the stock and not for resale. (Space Sim's longest bug was ships stranded
  beside fuel no one would sell.)

### What moves prices, and why nothing piles up
Nothing about a price is random. The swing is price following stock: SWING only says how far
the price moves when a warehouse is above or below its target. Stock moves because of flows:
what the port makes, what it uses, and what ships bring in and take away. So a price rises
because a good is being used faster than it arrives, and falls because it's arriving faster
than it's used. The sine-wave drift that `Places.price` uses today goes away.

Four rules give every good built-in demand, so the steady state never piles up:

1. **Every good has a steady sink.** Ore is used only by Brassmoor's parts works, and crops
   only by the rations works. Rations are eaten at every port. Fuel is burned by every ship
   that departs: she fills her tank from the port's stock, which ties fuel demand to traffic.
   Parts are used for port upkeep and for ship maintenance on every voyage. More players means
   more ships, and more ships use more fuel, rations and parts.
2. **Producers slow down as their warehouse fills.** Output runs at full rate up to target,
   then falls in a straight line to zero at capacity ("the miners stop cutting when the shed
   is full"). A glut caps itself: the stock settles at a point where output matches what
   leaves, and the price sits low. That low price is what makes it worth hauling the good to
   a port that needs it.
3. **Robots alone supply about 90% of what's used.** The NPC fleet is tuned to leave every
   importing port a little below target, so the economy always has room for what players add.
   Players can push a port up to target, but the rule above stops them from pushing it much
   past.
4. **Contracts chase shortages, not gluts.** A port posts freight only for goods it's short
   of, after counting cargo already on its way. Ships never haul goods to a port that doesn't
   want them.

The calibration test checks all four: no warehouse sits at capacity for more than six galaxy
hours, and no importing port runs out of anything with robots alone.

### Who owns the state, and determinism
`GameService` owns the warehouses today; the shard server later. Persist warehouse snapshots,
the settlement index, the recipe version and an ordered journal of events (deliveries,
reservations, purchases), each with a sequence number; integer arithmetic only. Twenty rows
times 672 settlements is a week, cheap to replay. Snapshot hourly. A returning client fetches
current state and its own receipts; it never replays the shard. Ship positions keep their own
closed-form calculation, as now.

## Freight contracts: the economy for a hand

Ports are the first economic actors. Each settlement, a port projects its stock a day ahead,
counting cargo already inbound, and posts freight for any good heading below target:

```text
Contract 1842
Kettle Reach → Brassmoor
18 fuel · Lantern · voyage 327
Reward 54 CR · loaded
```

- An NPC ship takes compatible contracts on its existing route for its next voyage. Assigning a
  contract reserves the goods at the origin and the space at the destination; loading moves
  them into the hold; unloading moves them into the destination's stock. Each step settles
  exactly once, by contract id.
- Every voyage gets a real cargo list. Today's manifest is a crate count with a fixed unload
  share, which doesn't add up (a tug unloads 24 and loads 36, every time). Now the unloading
  half of a turnaround is what the last voyage carried in, and the loading half is this
  voyage's contracts, topped up with mail, empties and ship's stores so robot dwell and Hoist
  balance stay steady.
- Hoist doesn't change. Its gold crates are named goods, and the chit says
  **9 FUEL CELLS LOADED · 3M SOONER**. Restowing stays as it is.
- Ship speed now moves goods: a well-crewed Molly makes more crossings, so more fuel reaches
  Brassmoor in a day.
- Hand pay is set by whoever underwrites the voyage, which in practice is the ship's owner
  (Tim, 14 Dec). The contract fee goes to the owner. NPC owners pay hands a flat rate, as today,
  whatever the cargo. A player owner sets their own terms (flat pay, a share of the contract
  fee, or both), and the berth list shows those terms before you sign on. The 7,500 CR tug stays
  the goal; measure how many hours it actually takes.

### The Exchange screen
Three rows under the tug ticket in the existing counter: the port's export, its worst shortage,
and the next contracted departure. A sheet opens all five goods with buy and sell prices, stock
words and where each good comes from.

## Later: your own tug, and mining
- A new tug owner can take a contract with **supplied freight**: the port fronts the cargo, you
  are paid a fee on delivery, and a contract you drop goes back on the board. No new owner can
  lose their savings on a bad trade. Buying speculative cargo at the warehouse is there for
  those who want it.
- An owned ship on a standing route while you're away is a timetable like an NPC's, and its
  deliveries are events the journal already handles.
- Mining is player extraction at known deposits (Cinder Cut first) selling into the same
  warehouses.
- Every captain is guaranteed passage home and emergency fuel for one crossing.

## Money
Credits are created on purpose by shift pay, berth fares and contract fees (NPC owners and
ports have bottomless purses). They leave through the tug, later hulls and upgrades, cosmetics,
your own ship's fuel, rations and spares, the warehouse spread and port fees. Track faucets
against sinks per player-hour from day one, and don't disguise a subsidy as a simulated
government. Space Sim's lesson: a fleet propped up by created money looks healthy until you
measure it.

## Many players
- One economy per shard: twenty warehouse rows, server-stepped, every trade atomic and
  journalled.
- Quotes walk the curve; a crowd flattens a margin within the hour, and the next route wins.
- Limits per account: outstanding contracts, reservation expiry, physical hold capacity, and
  server-validated voyages (no teleporting goods).
- Demand is tuned to hauling capacity in slow, published weekly adjustments. Geography never
  changes.
- Two ships per lane gives few berths. Add scheduled services and warehouse throughput together
  as concurrent players grow, and measure time to available work.

## From Space Sim
Taken: commodities and recipes as data (its inputs and outputs shape, in
`game/data/economy.json`); fixed geographic resource advantages; explicit cargo ownership;
the contract lifecycle with a per-port board; the standing counterparty (its spaceport operator
lesson: someone must always stand ready to buy fuel); price floors from replacement cost.

Left: order books, NPC actor brains, migration, labour markets, facility bankruptcy,
endogenous wages, money created by government work, random planet resources, and the rule that
every crossing must pay for itself. A Spacehands ship sails on schedule with a light hold.

## Risks
1. **Freight is invisible bookkeeping.** Mitigation: goods on crates, the cargo named on berths,
   shortages on the Exchange. Test whether a newcomer remembers where fuel comes from without a
   guide.
2. **Stocks pile up or run dry.** Mitigation: a headless calibration test (below) and the
   weekly adjustment.
3. **The world feels empty.** Five lanes, ten ships. Mitigation: measure time to available work
   and add services with population.

## First build
One real fuel contract from Kettle to Brassmoor aboard Molly's Folly, end to end, on the two
existing ports: the warehouse rows and ledger, the contract and its reservation, a named cargo
list, Hoist settling named crates, the delivery receipt and the hands' bonus. Then a headless
month (`godot --headless`) with robots only, accelerated voyages, duplicate events, competing
buyers and week-long absences, asserting that freight is conserved, replay is identical,
departures never stop and every stock stays between 0.3 and 2.5 times target. Then the two
ports, when there's an economy worth painting.

## Decisions (Tim, 14 Dec 2026)
1. Two new ports, Sunstead and Cinder Cut: agreed, names included.
2. SWING at ±30%: agreed. What drives it is explained under "What moves prices".
3. Built-in demand so nothing piles up: the four rules above.
4. Art: fresh paintings for every venue of every port, Kettle Reach included, with no
   recoloured copies of Brassmoor. Every location must look different: see
   `docs/art/locations.md`. Kettle's market opens as the Co-op Counter.
5. Sky landmarks mark the map: see "The map and the sky".
6. Hand pay is set by the voyage's owner: flat for NPC owners, player owners set their own
   terms.

## Claude and Codex
Codex's ideas adopted: two ports, not three, with ice local to Kettle; five goods with parts
made from ore and fuel; the warehouse as counterparty with a linear ±30% price; quotes that
walk the curve; ports projecting shortages and posting contracts with reservations; real cargo
lists (its catch on today's manifest arithmetic); pay kept independent of cargo; the one-contract
vertical slice as the first build. Claude's kept: the no-stranding emergency fuel; goods named
on Hoist crates; contracts shown on the berth list; faucet and sink tracking; owned ships
on standing routes as timetables. Where we differed: Claude had seven goods (metal and ice as
separate goods), three new ports and a wider price swing; the swing is left for Tim.

## What's built (14 Dec 2026)
- **Map**: `World.PORTS` (with `at`), `World.LANES`, `World.lane_length`. Ten ships on five lanes, a quick
  hull and a slow one per lane, each lane with one hold: trunk Molly's Folly and Hearthstone;
  Brassmoor to Sunstead Thimble and Magpie; Brassmoor to Cinder Cut Paper Dart and Long Auger;
  Kettle to Sunstead Grey Tern and Slow Wick; Kettle to Cinder Cut Lantern and Bucket of Bolts.
  Each ship has a `pace` (seconds per map unit) and `leg` is pace times lane length.
  Since 14 Dec (later), every ship is one of two real models of the Foundry family (`ShipInfo.MODELS`,
  `docs/ships.md`): one quick Courser (fast packet, 30-crate manifest) and one Dray (light freighter,
  60-crate manifest) per lane, so every ship carries freight. Coursers: Molly's Folly, Thimble, Paper
  Dart, Grey Tern, Lantern; Drays: Hearthstone, Magpie, Long Auger, Slow Wick, Bucket of Bolts. The
  month sim stayed in bounds after the switch.
- **Economy**: `game/core/economy.gd`, data in `game/data/economy.json` (goods, recipes, use, the
  twenty warehouse rows). Rates are per galaxy day, settled every 15 minutes through integer
  accumulators. Contracts are made when a ship docks for a voyage (the port she's bound for takes
  what it's short of, up to `robot_fill` 85% of target, worst shortage first, never more than the
  origin can spare above a quarter of target, and only downhill), loaded at cast-off, delivered on
  arrival. Ships fill their tanks from port stock (tenths of a cell per departure by hull size) and
  take a crate of parts every twelfth voyage. The state lives in the save (`economy`); a fresh one
  starts a day back so holds are full at once; absences past a week replay only the last week.
  Real numbers had to be much smaller than the guesses above: a lane carries 80 to 370 crates a day.
- **Calibration**: `game/tools/economy_sim.gd` (a month, robots only) and `test_economy.gd` (rows stay
  0.3 to 2.5 times target, nothing at capacity more than six hours, freight conserved, replay in
  pieces matches one go). Robots leave importers at about 0.6 to 0.85 of target; producers sit at 1.3
  to 1.9.
- **Exchange**: the trade counter shows the export, the worst shortage and the next contracted
  departure, and a row opens the goods sheet (all five goods, both prices, stock word, source, and
  who pays most). `Places.price`'s sine drift is gone. Player trading (`Economy.trade`, quotes that
  walk the curve) is in the model but has no screen yet.
- **Hands**: berth rows show the hold ("18 fuel, 6 rations") and "flat" pay; `Game.pay_terms` says
  who pays (NPC owners, flat). Hoist chits name the goods ("9 FUEL CELLS LOADED").
- **Mining** (14 Dec, later; `docs/mining/README.md`): Cinder Cut's ore comes from two robot miners,
  Little Ember and Moth, on six-hour rounds to The Scree (20% loading, 20% transit, 60% mining). A
  miner home lands her ten crates of ore, tapering above target. "The cut" dropped from 90 to 10 a day.
- **Saves**: version 4. A version 3 save keeps the hand, money, skills and logs; timetables start
  over and a hand who was aboard steps ashore at Brassmoor.
- Not yet: emergency fuel (no player ships), supplied-freight contracts for owners, faucet and sink
  tracking.
- Decided (Tim, 14 Dec 2026): no delivery bonus for hands for now. Player trading waits for owned
  ships: no personal cargo allowance on berths. When it comes, build the trading screen together with
  an opportunities panel at the Exchange (the best runs from here: buy price, sell price at the far
  end, crossing time, next ship), plus shortage tags on the chart, rather than investing in the chart
  alone.

## Ten ports (15 Dec 2026)
Tim asked for ten. Design and the Claude/Codex merge: `docs/map10/README.md`. In short: the Orchard
(Milkglass, Bramblewick, Last Post) beyond Brassmoor and the Sound (Bellweather, Stitch, Undertow)
beyond Kettle Reach, still five goods, each new port making one of them (`Economy.sources`; the goods
sheet names the nearest producer). Eight new lanes, one local each, and three **expresses** with a
`via` list (Night Mail, Blue Ribbon, Buttonhook) that dock only at their ends. The Orchard is short of
parts, the Sound of ore. Retuned so the month sim stays in bounds (0.52 to 2.08 of target): Brassmoor's
parts works 40 a day, the cut 36, Stitch's looms 8, maintenance every 18th voyage (23 ships now take
spares far more often).

## Prices and upkeep (15 Dec 2026)
Built for ship ownership, step 1 (`docs/ownership/trade-math.md` has the reasoning). **This replaces the prices, the fixed rates, the
warehouse targets and the shortage contracts described above.** The numbers are in `game/data/economy.json`.
- **Normal prices are cost-plus** (`Economy.book`): raw goods have a price at the source (ore 55, crops 35, fuel 65, Undertow's rations 120);
  anywhere else it's that plus a robot Dray's upkeep for the haul at 60% full. Made goods are their inputs plus 25 (rations) or 75 (parts).
  Parts come to 317 to 395. Nothing is typed in by hand, so a new port prices itself.
- **The price follows stock**: up to 15% either way, from empty to twice the target. A target is ten days of what passes through.
- **Upkeep is real goods**: a crate of parts per five hours under way and 0.06 fuel per map unit, fuel off the shelf of the port she leaves, parts where she docks.
  No robot pay. Parts go by hours really flown, so hands who shorten a crossing save them.
- **Ports answer prices**: works and people bend with the price at once, and over weeks grow (at most 10% a day) or shrink (at most 4%),
  never below 40% of where they began. Nothing counts players.
- **Every ship trades by the same rules** (16 Dec 2026, Tim: bot ships are idle ships with NPC owners): her captain loads what earns most at
  the far end, and her books (`Economy.books`) hold a purse, totals and the last dozen crossings. World ships have two settings a hand's ship
  doesn't: `on_time` (she never waits for a run that pays) and `backed` (the world makes good her losses). The old rule that a world ship
  carried only what covered 95% of a haul is gone. The miners still dig their cargo instead of buying it.
- **Pay**: each world ship pays 14 to 26 CR for a good rested grade 1 shift (`pay` in `World.SHIPS`, times her model's bonus), half when
  tired. Fares halved, a teleport ashore is 5 CR, restowing pays 10. The dockside premium is gone.
- **Check**: `economy_sim.gd` adds owned Drays, the game's own ships and captains. 100 days: one ship alone makes 640 to 675 CR a day at 36 to
  38% (two seeds); 20 ships 510 to 540 at 33 to 35% (two seeds); 10 growing 3% a day to 187 ships 230 at 21%, 11% of round trips losing and
  ships waiting 38% of the time (one seed). The design's model said 510 to 680, 380 to 450 and about 130.
- **Worth knowing**: with only the world's ships flying, towns the ships can't keep fed shrink to the 40% floor, and stock at the biggest
  producers can swing far past target. With only world ships, Brassmoor is out of ore about 85% of the time (its works eat all that two
  freighters bring), Stitch is often out of fuel, and works boom to eight times their start or more. Slower robots also mean fewer ships in port: one is at Brassmoor 30% of the time (48%
  before).
- **Saves** are version 5: the hand, money and skills carry over; timetables and warehouses start over.
