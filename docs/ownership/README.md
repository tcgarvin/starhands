# Ship ownership

15 Dec 2026. Steps 1 (the economy, docs/economy/README.md, "Prices and upkeep") and 2 (own her) are built; the rest is design. The design, with diagrams and Tim's open decisions at the end:
https://claude.ai/artifact/7TEF5nKBkazMmuoo3i55v2 (that doc is the current version; this is a summary).

- **First ship** (settled): a second-hand Foundry Dray, 7,500 CR, at Brassmoor's Exchange. One ship per hand.
- **Income**: trade only. No mail money, no world-paid wages on player ships (Tim, 15 Dec). The math is in `trade-math.md`.
- **Hands' pay**: the owner pays all of it, quoted before the shift, never more than the shift is worth to the ship.
- **Orders**: Change Course and Hold apply at the next port, or at once if docked with no other hand signed on.
- **Screens**: MY SHIP opens NAV, SHIP and DECK from afar with the owner's controls unlocked.
- **State**: split into world, ship and hand records; hands keyed by id; routes as segments by voyage number.
- **Build order**: rework the economy, own, command, choose cargo, hire.

Settled 15 Dec: boosts keep the five-minute fade; no robot pay, upkeep is parts and fuel; world ships pay 20 plus or minus 6 CR; everyone
loads in port, no Cargo seat. Tim said to go ahead with the idle income and losing-trip numbers as they stood.

## What step 2 built (16 Dec 2026)
- **One kind of ship.** `World.SHIPS` is the world's ships (`WORLD_SHIPS`) plus the ones hands own (`commission`, saved under `ships`). World
  ships only add `on_time` and `backed`. The normal price book counts world ships only, so buying a ship never moves it.
- **Her captain** (`Economy._sails`): docked, she sails if the round trip covers upkeep at today's prices, or if a hand is signed on. Otherwise
  she waits an hour (`fleet[id].wait`), and about one waited hour in six takes the best lane out (`World.reroute`). A waiting ship has no
  loading to pay anyone for. 1,000 CR in debt, she stays in port.
- **Her books** (`Economy.books`): goods, fuel and parts settle when she docks, into her purse. Hands' wages and collect teleports come out of
  it. Working your own ship pays you nothing. TAKE moves the purse to your pocket.
- **Screens**: the Exchange's Dray strip opens the buying sheet; MY SHIP on the Docks opens NAV, SHIP and DECK from afar; the dispatch slip
  counts her crossings.
- **Away**: up to five weeks are replayed in full; beyond that the extra time is paid once at her average.
- **Tests**: `test_ownership.gd`, with the month away and two hands on one ship.

`round1/` holds the first version's takes and sim (mail income and world-paid wages, both rejected).
