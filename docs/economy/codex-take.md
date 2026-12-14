# Spacehands — A working freight economy

My recommendation is **four ports, five goods, three recipes and a public freight service**. Let players learn where things come from, see shortages develop and make a difference by moving cargo. Give the economy enough independence to surprise them occasionally, but never give it responsibility for keeping the game playable.

The test is whether a hand aboard Molly’s Folly can explain why she’s going to Kettle Reach, what’s in her hold and why getting there twenty minutes sooner matters.

## 1. The map

Add **two ports**. One new port would give us a triangle, but we'd be asking one settlement to establish both agriculture and mining. Two gives each industry a distinct home, a reason to travel and a visual identity, for six additional venue paintings.

| Port | Identity | Produces | Needs |
|---|---|---|---|
| **Brassmoor** | A crowded ring of machine shops, shipyards and noodle stalls. | Parts | Ore, fuel, rations |
| **Kettle Reach** | A warm refinery town among the ice collectors at the belt’s edge. | Fuel | Parts, rations |
| **Sunstead** | Long glasshouses turning slowly beneath an artificial summer. | Crops, rations | Fuel, parts |
| **Cinder Cut** | A mining settlement built inside the hollow end of an asteroid. | Ore | Fuel, rations, parts |

```text
              Sunstead
              /      \
       Brassmoor ─── Kettle Reach
              \      /
             Cinder Cut
```

Five bidirectional lanes. Keep Brassmoor–Kettle as the busy trunk. The two outer settlements each have a direct connection to their principal industrial customer or supplier. Leave Sunstead–Cinder Cut missing. Feeding the miners gives merchants a reason to carry goods through an intermediate port.

Keep the existing two-stop timetable machinery. Put two ships on each lane, pairing a quicker hull with a slower one. Reassign existing ships before commissioning more artwork. Long Auger belongs on Cinder Cut–Brassmoor.

Open Kettle’s dark trade slot as the **Co-op Counter**. That's an additional painting, worth budgeting for. Selling fuel is the most important thing to teach there.

## 2. Five goods are enough

| Good | Source or recipe | Reference value |
|---|---|---:|
| Ore | Extracted at Cinder Cut | 12 CR |
| Crops | Grown at Sunstead | 4 CR |
| Fuel | Refined from local ice at Kettle | 14 CR |
| Rations | 2 crops → 1 ration | 10 CR |
| Parts | 2 ore + 1 fuel → 1 part | 48 CR |

One transport unit occupies one manifest crate. Fuel travels in standardized one-tonne cells.

Ice is a permanent local resource attribute. Its refinery recipe takes one unit of local feedstock per fuel cell. I’d also fold smelting into parts manufacture. Separate metals, agricultural chemicals, tools, machinery, quality grades and spoilage can wait until somebody has an interesting decision involving them.

Allow Brassmoor to process crops too, at half Sunstead’s throughput. That gives crops a freight market and establishes that a factory can work away from its raw material source.

Settlements consume rations, maintenance consumes parts and port operations consume fuel. These are permanent destinations for goods. No population simulation is necessary.

## 3. Warehouses, prices and a shared clock

Each port runs a public warehouse. It always publishes a buying and selling price for every good. The warehouse is the counterparty, and its stock determines those prices.

A starting record for Brassmoor’s ore might be:

```json
{
  "good": "ore",
  "stock": 320,
  "target": 400,
  "capacity": 1200,
  "reserved": 40,
  "base": 14
}
```

Start with targets covering roughly 24 hours of expected consumption. Give producers cheaper local bases and consumers dearer ones. Preserve Kettle’s 11 CR fuel and Brassmoor’s 14 CR fuel as initial anchors.

Calculate the midpoint from available stock:

```text
available = stock - reserved
pressure  = clamp(1 - available / target, -1, 1)
mid       = base × (1 + 0.30 × pressure)
buy       = floor(mid × 0.95)
sell      = ceil(mid × 1.05)
```

Here *buy* means the warehouse buys from you. Empty shelves raise prices by up to 30%. A glut depresses them equally. Show actual quotes, never a mysterious sinusoidal trend.

Every fifteen galaxy minutes, the authority settles production and consumption. Initial hourly rates might be 40 ore extracted at Cinder Cut, 48 crops harvested at Sunstead, 32 fuel refined at Kettle and 12 parts manufactured at Brassmoor. A recipe runs only as many whole batches as its inputs and output space permit. Unmet household demand expires. Nobody accumulates a week of hunger.

`GameService` owns this state today, the shard server later. Persist warehouse snapshots, settlement index, recipe version and an ordered event journal. Deliveries, reservations and purchases are timestamped events. Process ties in a documented order using server sequence numbers and integer arithmetic.

There are only twenty warehouse rows. A week of unattended production is 672 settlement boundaries, cheap even replayed directly. Snapshot hourly. Returning clients download current state and their own receipts. They never replay the shard’s history. Ship position keeps its existing independent calculation.

**A displayed price is not a promise for unlimited volume.** Quote a whole transaction by walking the stock curve, summing marginal unit prices. Commit atomically against a warehouse revision. If a thousand captains arrive with fuel, early sales fill the warehouse, later quotes fall and eventually purchases stop. A stale quote requires confirmation again.

Protect a quarter of target stock for public service and production. Limit outstanding contracts per account, expire uncollected reservations quickly, enforce physical hold capacity and validate voyages server-side. Bots can still work efficiently, but they cannot multiply a profitable quote, reserve the entire refinery or teleport goods.

## 4. Make it playable before ownership

The first economic agents should be the ports themselves. They commission freight against projected deficits, accounting for cargo already inbound.

```text
Contract 1842
Kettle Reach → Brassmoor
18 fuel · Lantern · voyage 327
Reward 54 CR · loaded
```

Reserve the goods and destination space when assigning the contract. Transfer them into the hold at loading and into destination stock at unloading. Settle each transition exactly once using the contract ID.

NPC captains take compatible contracts on their existing routes. Their timetable continues even with a light hold. Public mail, empty containers and ship supplies fill unused handling work, keeping robot dwell and Hoist balance predictable.

There’s a subtle problem in today’s manifest. A tug handles 60 crates, unloading 24 and loading 36. She cannot repeatedly arrive carrying 24 after leaving with 36 unless something accounts for the difference. Give each voyage an actual persistent cargo list. Incoming freight comes from the preceding voyage. Use separate handling entries for consumed supplies and dock work.

Hoist stays mechanically identical. Its tally can now say **9 FUEL CELLS LOADED · 3M SOONER**. Restowing remains available everywhere it is today.

Keep berth wages and shift pay independent of cargo profitability. Add a modest completed-contract bonus, perhaps 10% of qualifying shift pay, credited automatically on delivery. A hand who logs off gets the same entitlement. Preserve the 7,500 CR tug goal and measure how many working hours it actually takes.

At the Exchange, fit three rows beneath the tug ticket in the existing 160-pixel counter. Show the local export, greatest shortage and next contracted departure. A sheet opens all five goods, their prices, stock and known sources.

Later, a new tug owner can accept supplied freight for a guaranteed fee without risking working capital, or buy speculative cargo. Mining adds player extraction at known deposits, feeding the same warehouses. Guarantee a basic passage home and emergency fuel sufficient for one crossing, unavailable for resale.

## 5. What survives from Space Sim

Borrow its data-defined recipes, geographical resource advantages, explicit cargo ownership, contract lifecycle and standing service providers.

Its September decision log is particularly instructive. Industrialists held approximately 22,000 fuel units while stranded ships placed rescue orders too small to attract deliveries. Introducing service operators helped, yet ships could still sit idle beside available fuel.

Spacehands should institutionalize that service from day one. Leave behind order books, entrepreneurial NPC brains, facility bankruptcy, endogenous wages and the requirement that every scheduled crossing justify itself financially.

Public wages and freight fees deliberately create credits. Track those faucets against tug purchases, later hull upgrades, cosmetics and operating expenses. Don’t disguise a subsidy inside a simulated government.

## 6. Three risks and the first build

1. **The world feels empty.** Ten ships provide very few simultaneous berths across five lanes. Scale scheduled services and warehouse throughput together as concurrent population grows. Measure time to available work.
2. **Players overwhelm the economy.** Tune demand against active hauling capacity using slow, published weekly adjustments. Keep geographical advantages fixed. Measure profitable routes and warehouse saturation.
3. **Freight becomes invisible bookkeeping.** Put cargo names, shortages and delivery outcomes on the screens players already use. Test whether newcomers remember where fuel comes from without consulting a guide.

**First build:** make just one real fuel contract travel from Kettle to Brassmoor aboard Molly’s Folly. Implement the warehouse ledger, reservation, named manifest, Hoist settlement and delivery receipt. Run a headless month with robots, accelerated voyages, duplicate events, competing buyers and week-long absences. Assert conservation of freight, identical replay results and uninterrupted departures.

Then add the two ports. By that point, their paintings will have an economy worth illustrating.