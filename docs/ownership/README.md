# Ship ownership

15 Dec 2026. Steps 1 (the economy, docs/economy/README.md, "Prices and upkeep"), 2 (own her), 3 (command) and 4 (choose cargo) are built; hiring is design. The design, with diagrams and Tim's open decisions at the end:
https://claude.ai/artifact/7TEF5nKBkazMmuoo3i55v2 (that doc is the current version; this is a summary).

- **First ship** (settled): a second-hand Foundry Dray, 7,500 CR, at Brassmoor's Exchange. One ship per hand.
- **Income**: trade only. No mail money, no world-paid wages on player ships (Tim, 15 Dec). The math is in `trade-math.md`.
- **Hands' pay**: the owner pays all of it, quoted before the shift, never more than the shift is worth to the ship.
- **Orders**: see "Captaining her" below.
- **Screens**: MY SHIP opens NAV, SHIP and DECK from afar with the owner's controls unlocked.
- **State**: split into world, ship and hand records; hands keyed by id; routes as segments by voyage number.
- **Build order**: rework the economy, own, command, choose cargo, hire.

Settled 15 Dec: boosts keep the five-minute fade; no robot pay, upkeep is parts and fuel; world ships pay 20 plus or minus 6 CR; everyone
loads in port, no Cargo seat. Tim said to go ahead with the idle income and losing-trip numbers as they stood.

## What step 2 built (16 Dec 2026)
- **One kind of ship.** `World.SHIPS` is the world's ships (`WORLD_SHIPS`) plus the ones hands own (`commission`, saved under `ships`). World
  ships only add `on_time` and `backed`. The normal price book counts world ships only, so buying a ship never moves it.
- **Her robot captain**, in idle mode (`Economy._sails`): docked, he looks down every lane (`Economy.lanes`) at what a round trip clears after
  fuel and parts on the cargo her purse buys. He keeps to the lane she's on while it pays, else takes the best that does. If none does he moves
  on toward a port with a run that pays (`Economy.move_on`: up to 3 crossings, paid back within 3 round trips there). Failing that he waits an
  hour (`fleet[id].wait`) and looks again. Before move_on he sat 5 to 11 days at Sunstead, Milkglass, Bramblewick or Last Post.
  A waiting ship has no
  loading to pay anyone for.
- **Her books** (`Economy.books`): goods, fuel and parts settle when she docks, into her purse. Hands' wages and collect teleports come out of
  it. Working your own ship pays you nothing. TAKE moves the purse to your pocket.
- **Screens**: the Exchange's Dray strip opens the buying sheet; MY SHIP on the Docks opens NAV, SHIP and DECK from afar; the dispatch slip
  counts her crossings.
- **Away**: up to five weeks are replayed in full; beyond that the extra time is paid once at her average.
- **Tests**: `test_ownership.gd`, with the month away and two hands on one ship.

## Captaining her (16 Dec 2026)
Tim: "When you buy the ship, you just buy the ship... on the ship is where you decide what to do." "The gameplay is the captaining."
- **Orders** are one field on the ship's record: `orders` is "hold" (you're her captain, how every ship starts) or "route" (a robot captain).
  In "hold" she lies in port (`Economy.HELD`) until `Game.cast_off(port)`, then waits again where she docks.
- **Multi-leg courses** (Tim, 17 Dec: "we need multi-leg jumps"): `cast_off` takes any port. `World.reroute` gives her the shortest
  chain of lanes there as her `via`, like an express: one voyage, the ports between passed without docking or trading, fuel and parts for
  the whole chain. SET COURSE lists every port nearest first with its legs and time; CHART plots the pick in gold. On the chart, with her
  lying in port under your orders, tapping a port plots the course there and its sheet has SET HER COURSE HERE. A long course can need more
  than a locker holds: full lockers will do and the rest comes from her purse on the way (`courses()` `extra`, warned when the purse is short).
  Stops: on a course past the next port, SET COURSE has a chip for each port she'd pass; lit, she docks there so you can trade.
  `cast_off(to, stops)` sails for the first and keeps the rest as her `plan` (`Game.plan()`); SET COURSE picks it up again where she
  docks. A robot captain taking over, or STAY IN PORT, drops it.
- **NAV** has the orders: SET COURSE, STAY IN PORT while she's still loading, IDLE MODE, TAKE COMMAND. At sea, orders wait for the dock.
- **SHIP** has TRADE AND SUPPLIES. You buy and sell crates at the port's prices (`Economy.buy_cargo`, `sell_cargo`, kept in `economy.holds`).
  Her lockers hold five crates each of fuel and parts (`buy_supplies`, from her purse); a crossing uses them before buying at the dock, and
  she won't cast off short unless the port has none to sell. A new Dray comes with two of each.
- **Her purse** pays for cargo, supplies, upkeep and hands as they're bought, and never goes below zero (Tim, 16 Dec: "Ship should not be
  able to have a negative purse. Owner should be able to add funds as well as take to fund voyages"). REGISTER on SHIP opens `PurseSheet`.
- **Her register** (Tim, 16 Dec: "a running register of transactions with the purse", to learn how to make a profit): every move of her
  purse is a line (`Economy.note`: sale, cargo, refund, fuel, parts, wages, teleport, away, fund, take), like moves within five minutes
  merged, the last 400 kept, with running totals by kind. `Economy.statement` is her P/L since the register opened: sales less cargo,
  fuel, parts and hands, plus the change in cargo still aboard at cost; owner's money in and out is shown but isn't profit. The purse
  screen has ADD and TAKE, the register (scrolls), the P/L and RESET REGISTER (tap twice). ADD FUNDS on TRADE AND SUPPLIES and IDLE is a
  shortcut to the money part alone.
  The register resets when her robot captain takes her (idle taking effect, or START IDLE NOW: Tim, 17 Dec), so on coming back you see
  how he did.
  A robot captain keeps back a crossing's fuel and parts plus a tenth (`RESERVE`), spends the rest on cargo, and waits in port when the purse
  can't cover that. A bill the purse can't meet at the dock is charged as far as it goes. World ships still settle when they dock.
- **What she needs in it**, over 60 days with robots flying: an idle route earns nothing on 1,000 CR, 385 a day on 2,000 and 400 on 3,000 or
  more. A captain planning two crossings ahead goes broke on 1,000 and makes 479 a day on 2,000. With shifts that make her four times as
  fast, 500 is enough.
- **Loading** is only what you traded, 20 seconds a crate (`fleet[id].pend`, then `load` for the voyage). It starts at once, Cargo shifts
  hurry it, and an empty ship leaves at once.
- **You stay aboard** when she docks (`GameService._stay_aboard`). Hired hands still go ashore.
- **Idle mode is set ahead** (Tim, 16 Dec: configuring it and its taking effect are separate). `idle_after` on the ship (`World.IDLE_AFTER`, an
  hour; 0 is off) counts from `seen`: the last time you were aboard with the game open, or gave her an order. `World.idle_at` is an event in
  `Economy.advance`, so it happens at that moment even if the game was shut. Looking in doesn't take her back; TAKE COMMAND does. He sells
  whatever you had aboard. `IdleSheet` (NAV, IDLE MODE) shows what he's decided, every lane and its sums, the setting, and START IDLE NOW.
- **Does it pay?** `tools/captain_sim.gd`, 60 days, one ship, robots flying: a captain who picks only the best next crossing makes 40 CR a
  day; one who plans two crossings ahead about 540; looking in every 8 hours 381, once a day 152. An idle route over about the same 60 days makes 400.
  Shifts that double her speed make it 2,307. So SET COURSE shows the best run on from each port, not just the one there.

`round1/` holds the first version's takes and sim (mail income and world-paid wages, both rejected).
