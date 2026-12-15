# Ship ownership (design, awaiting Tim)

15 Dec 2026. Nothing is built. The design for Tim, with his four decisions at the end:
https://claude.ai/artifact/7TEF5nKBkazMmuoo3i55v2 (that doc is the current version; this is a summary).

- **First ship**: a second-hand Foundry Dray, 7,500 CR, at Brassmoor's Exchange. One ship per hand.
- **Income**: the Post pays 0.1 CR per empty crate space per map unit, plus contract fees. Upkeep by distance. A crossing's
  costs are capped at what it earned. Earnings sit in the ship's purse until the owner collects.
- **Hands' pay**: the normal scale is world-funded on every ship; the owner sets x1.0 to x1.5 (`rate`), paying the part above
  x1.0 from the purse. The purse gets a 15% ship's share of each shift another hand clears. Collect teleports: 10 CR.
- **Orders**: Change Course and Hold apply at the next port, or at once if docked with no other hand signed on.
- **Trading**: own crates displace freight and mail; REPEAT THIS RUN makes a trade a standing order.
- **Screens**: MY SHIP opens NAV, SHIP and DECK from afar with the owner's controls unlocked.
- **State**: split into world, ship and hand records; hands keyed by id; routes as segments by voyage number.
- **Build order**: own, command, trade, hire.

## Sim (30 days, robots only, a copy of the game; `ownership_sim.gd.txt`)
Net CR per ship per day for Drays at pace 1080, with the Post at 0.1, fuel and parts at port prices:

| Player ships | Trunk | Other lanes | Average |
|---|---:|---:|---:|
| 5 | 192 | 118 to 136 | 139 |
| 20 | 163 | 99 to 108 (lanes 2 to 5) | 116 |
| 100 | 127 | 81 to 88 (lanes 2 to 5) | 94 |

All ten NPC freighters together earn about 950 CR a day in fees, and 20 more ships don't raise the total. The sim doesn't
model upkeep by distance, the cost cap, or the fuel shortage that a hundred extra ships would cause.

Takes: `brief.md`, `claude-take.md`, `codex-take.md`, `codex-rebuttal.md`.
