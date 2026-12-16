# Ship ownership

15 Dec 2026. Step 1, the economy, is built (docs/economy/README.md, "Prices and upkeep"); the rest is design. The design, with diagrams and Tim's open decisions at the end:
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

`round1/` holds the first version's takes and sim (mail income and world-paid wages, both rejected).
