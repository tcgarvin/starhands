# Claude's take: more ports and a simple economy

Written before reading Codex's take (brief.md).

## The shape in one paragraph
Every port holds a small stock of each good. Stock moves for three reasons only: the port's
own works make or use goods at fixed rates, NPC ships deliver fixed ladings on their
timetable, and players deliver or buy. Price is a pure function of stock. The port's
exchange always buys and sells at that price, with a spread. There are no actor brains, no
order books and no price discovery, so the economy is a small, legible machine that players
push on, not a simulation they have to read.

## The map: three new ports, five in all
Three, because each one adds a raw material that the existing two can't, and each new port
costs three paintings. Five ports and seven goods is enough for one real chain plus a loop.

| Port | Kind | Identity | Makes | Needs |
|---|---|---|---|---|
| Brassmoor | HUB | The ring port, foundries on the lower decks | metal (from ore), parts (from metal) | ore, rations, fuel |
| Kettle Reach | FRONTIER | Fuel stop on the belt's edge | fuel (from ice) | ice, rations, parts |
| Cinder Shelf (new) | MINE | Rock-rats' camp bolted into a belt asteroid | ore | rations, fuel, parts |
| Hoarfrost (new) | ICE | Ice-cutters on a frozen moonlet, far out | ice | rations, fuel, parts |
| Greenwell (new) | FARM | A sunward farm ring, all glasshouse light | grain, rations (from grain) | ice (as water), parts |

Lanes: Greenwell to Brassmoor, Brassmoor to Kettle, Kettle to Cinder, Kettle to Hoarfrost,
and a short belt lane Cinder to Hoarfrost. Brassmoor and Kettle become the two crossroads,
which is what their names already promise. Two more ports are pencilled in for later and not
designed: a shipyard (where the tug is built, once hulls are goods) and a trading post.

## Goods and the chain
Seven goods: three raw, three refined, one made.

- Raw, from a fixed place: **ore** (Cinder), **ice** (Hoarfrost), **grain** (Greenwell).
- Refined: **fuel** (Kettle, 3 ice to 1 fuel), **metal** (Brassmoor, 2 ore to 1 metal),
  **rations** (Greenwell, 2 grain to 1 ration).
- Made: **parts** (Brassmoor, 2 metal to 1 part).

Fuel, rations and parts are the three upkeep goods: every port eats them, and every ship's
stores already are fuel, rations and spares. That gives steady demand everywhere and a
reason a remote port wants a delivery. Cut from Space Sim: tools, facilities as goods,
chemicals, glass, electronics and everything above tier 2. Cut for now: luxury goods and
passengers as cargo.

## Stock and price
Per port, per good: `stock`, `par` (the stock the port is happy at), `base` price, and its
works. One economy tick every 10 galaxy minutes, folded the same way the timetable folds
shift events:

```
stock += make_rate - use_rate          # works and the port's own people
stock += deliveries_arrived - loads_departed   # NPC ships and players, as events
stock = clamp(stock, 0, 3 * par)       # a full warehouse idles the extractors
price = base * clamp(sqrt(par / max(stock, 1)), 0.5, 2.0)
buy at price * 1.05, sell at price * 0.95
```

A works runs a tick only if its inputs are in stock (fuel needs ice at Kettle), so a short
link shows up downstream within hours: that is the whole production chain, and it's visible.
State is tiny: five ports times seven goods. The server owns it and steps it; a client fetches
it. Offline single-player today does the same fold locally: a week away is about 1,000 ticks
over 35 cells, which is nothing.

The robot-only economy is tuned to sit a little short of par where things are needed, so
there's always some work for players, and never so short that a port runs dry of fuel.
Fuel never goes to zero anywhere: below 10% of par, the port sells emergency fuel at double
price from a reserve that isn't in the stock. No one strands (Space Sim's longest-running bug).

## NPC ships carry real goods
Each NPC ship gets a lading per direction in `World.SHIPS`, e.g. Molly's Folly:
`"lading": {"kettle>brassmoor": {"fuel": 20}, "brassmoor>kettle": {"parts": 8, "rations": 14}}`.
Cargo is taken from the origin's stock at departure (or as much as there is) and added to the
destination's at arrival. Arrivals are already on the timetable, so the robots' baseline flow
is known in advance. Player work speeds ships and shortens turnarounds, so it now moves goods:
a fast Molly delivers more fuel a day. Hoist's gold crates show the goods they are ("ORE",
"GRAIN") and the chit says "12 crates of Cinder ore for Brassmoor".

## Contracts: how a hand meets the economy before owning a ship
A port whose stock of a good is below 60% of par posts a contract at its exchange: a quantity
and a bonus per crate, scaled by how short it is. An NPC ship whose lading carries that good
on its next voyage takes it on, and the bonus is shared among the hands who worked her that
voyage, paid on arrival. The berth list shows it: "Long Auger · ORE CONTRACT +40%". So choosing
a ship becomes a small economic choice without owning anything.

Once you own the tug, you can take contracts yourself. The port fronts the cargo (you don't
buy it), so a new owner can't lose their savings on a bad trade; you're paid on delivery, and
a contract you abandon just goes back on the board. Speculative trading (buy low at the
exchange, sell high) is there too, for those who want it.

## Holding up with many players
- One shared economy per shard, server-stepped, atomic per sale. Every unit sold moves stock,
  so the price walks against a crowd: if a thousand hands run the same trade, the margin is
  gone in an hour and the next-best lane is better. That's the anti-bot measure too.
- Contracts are per port, first come first served, with a cap per player per day.
- Money: faucets are shift pay and contract bonuses (paid by NPC owners and ports, which have
  bottomless purses). Sinks are the tug, your ship's fuel, rations and spares, the exchange
  spread and port fees. Track faucet and sink per player-hour from day one; Space Sim's lesson
  is that a fleet propped up by created money looks healthy until you measure it.
- An owned ship running a standing route while you're away is a timetable like an NPC's, so
  its deliveries are events the fold already handles.

## From Space Sim
Take: commodities and recipes as data (`data/economy.json` with Space Sim's
inputs/outputs/facility shape); the port exchange as a standing counterparty (the spaceport
operator lesson); price floors and ceilings; the contract primitive with a per-port board;
fuel geography, with a no-stranding guarantee; upkeep that wears goods out so demand never
ends (Puzzle Pirates does the same with item decay). Leave: actor brains, order books,
migration, labour markets, money created by government work, random planet resources.

## Risks and first step
1. **Calibration.** Stocks pile up or run dry. Build a headless economy test (GDScript, run
   under `godot --headless`) that steps a simulated month with robots only, then with N
   simulated hands, and asserts every stock stays within 0.3 to 2.5 par.
2. **Invisible to hands.** If the economy only matters to ship owners, players never notice
   it. Contracts on berths and goods on crates are the fix.
3. **Paintings.** Three ports times three venues. Use the placeholder system and give
   Hoarfrost and Cinder dark social venues at first.

First step: `data/economy.json` and `core/economy.gd` (the fold), driving `Places.price` from
stock, with ladings on the ten existing ships between the existing two ports. Then the ports.
