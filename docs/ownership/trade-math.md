# Trade math (15 Dec 2026, design only)

Tim's answer to round 1: no mail money for empty holds, no world-paid base pay on player ships. A pure trading ship must profit,
capacity should grow through supply and demand, idle margins thin, active labour a net positive as a rule.

## The rules
1. **Time is the cost.** A robot-run Dray costs 11.5 CR a minute under way or handling cargo (robots, fuel and parts at normal
   prices, dues). Waiting at berth is free.
2. **Normal prices are cost-plus.** Raw goods are fixed (ore 110, crops 70, fuel 130). Elsewhere: the maker's price plus a robot Dray's
   haul cost at 12 CR a minute and a 60% full hold. Made goods: inputs landed, plus 50 (rations) or 150 (parts). That is roughly
   10 to 40 times today's prices. Shift pay (39 to 65) and the 7,500 CR Dray stay. Only the ratio matters.
3. **Price follows stock**: normal x (1 +/- 0.35), linear from empty to twice the target (5 days of flow). 1% spread each way.
4. **The captain books the round trip** at prices fixed on departure, and sails only if both legs cover the running cost. Otherwise she
   waits, and looks for a better lane about twice a day. The Exchange pays for the goods up front. A losing trip is written off.
5. **Robots keep 90% of the profit** on the part of the trip they fly. The part of the voyage time hands saved is the owner's in full.
6. **Boosts**: half-life 300 s to 600 s, and what is left on arrival carries over to the next crossing. A rested grade 1 clear then saves
   465 s at Helm or Engine (89 CR), 398 s at Electrical (76 CR). See `shift_worth.py`.
7. **Pay is quoted before the shift**: the normal scale, capped at 85% of the expected saving (owner may go up to 100%, or lower).
   A fully boosted seat isn't hiring. Cargo shifts should shorten handling time by as much (not modelled).
8. **Output and use bend with price at once, and grow or shrink over weeks**: at most +10% and -4% a day, on prices smoothed over a
   day, and only when works run above 80% and towns are over 80% served (that gate never bound in the runs). Nothing counts player ships.
9. NPC freighters carry goods only when the gap covers 95% of a robot's haul cost, so they step back when players come.

## Results
`trade_model.py` (ten ports, 13 lanes, works and NPC ships read from the game), `trade_scenarios.py`, `trade_results.txt`.
- A shift is worth 82 to 113 CR to the owner in all 24 cases, 1 to 100 ships, against 65 CR pay.
- Idle owner income a day, 100-day average: 480 alone, 280 with 20 ships, 80 in a world growing 3% a day to 187 ships.
- 100 ships at once: waiting falls from 90% to 21% as towns grow elevenfold. With growth off it stays at 98%.
- Growth caps of 3% and 5% a day fell behind a world growing 3% a day.

## Limits
- The model subtracts a flat 440 s a shift; it doesn't simulate seats, fatigue or timing. `shift_worth.py` checks those separately.
- 1,000 ships in one day still wait 94% of the time after two months. Size the ports before a public launch.
- A lone ship on most Orchard and Sound lanes earns under 90 a day. Start new owners out of Brassmoor.
- The model starts at 2.5 times today's production. With few ships, earnings swing over about two months.

Codex's attack (`brief-2.md`, `codex-attack-2.md`) was on an earlier version: 20% owner share plus 10 points a shift, no pay cap, no carry-over.
