# Claude's take: ship ownership (before seeing Codex's)

1. **First ship**: a second-hand Foundry Dray, 7,500 CR, bought at Brassmoor's Exchange. The Docks' berth-seven tug is already her
   portrait, so no new art. You name her. One ship per hand for now.
2. **Idle income**: freight can't carry it (a fixed pool near 950 CR a day for everyone). The rest of every hold is already mail, so let
   the **Post** pay for it: 0.1 CR per crate per map unit on whatever space freight leaves empty. Sim: a Dray nets about 200 CR a
   day on the trunk and 120 to 135 elsewhere with five player ships, about 95 with a hundred. That is two or three shifts' pay a day.
   It scales with ships, not with consumption. She never earns less than zero: the port advances fuel against her next crossing.
3. **Hands' pay**: an owner can't fund 39 to 65 CR for work worth under 1 CR to her. So the **scale** (today's shift pay) stays world-funded on
   every ship, and the owner sets a multiple of it, x1.0 to x1.5, the same `rate` NPC owners already have. Above x1.0 comes from her
   purse. Each shift also earns the ship a 15% cut from the world, so hands are welcome and x1.15 breaks even.
4. **Ship's purse**: earnings gather in it, costs and hands' top-ups and teleports come out of it, the owner collects. Strangers can
   never drain your wallet. Empty purse: pay falls back to x1.0 and no collect teleports.
5. **Orders** take effect at the next docking, so a hand's destination never changes underfoot. Route becomes a list of segments by voyage number.
   Hold is a voyage with no departure until SAIL. Hands step ashore free.
6. **Trading**: manual, from her hold, only while she's docked; crates you buy displace mail. "Sell on arrival" as a toggle.
7. **Screens**: MY SHIP on the Docks opens the same NAV, SHIP, DECK from afar with the locks off. No new management screen.
8. **Multiplayer**: split the save into world, ships and hands; berths keyed by seat and hand id. Prove with two hands in one headless world.
9. **Single player**: hide pay terms until someone else can take them; build the rule and test it.
10. **Order**: buy and own, then orders, then trading, then hands' terms with the server.
