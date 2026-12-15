# Trade math (15 Dec 2026, design only)

Tim's answer to round 1: no mail money for empty holds, no world-paid base pay on player ships. A pure trading ship must profit,
capacity should grow through supply and demand, idle margins thin, active labour a net positive as a rule. That evening he added: keep the
five-minute fade (one player shouldn't quite max a ship alone), cutting pay is fine, and the margin should match the risk of failed trades.

## The rules
1. **Time is the cost.** A robot-run Dray costs 11.5 CR a minute under way or handling cargo (robots, fuel and parts at normal
   prices, dues). Waiting at berth is free.
2. **Normal prices are cost-plus.** Raw goods are fixed (ore 110, crops 70, fuel 130). Elsewhere: the maker's price plus a robot Dray's
   haul cost at 12 CR a minute and a 60% full hold. Made goods: inputs landed, plus 50 (rations) or 150 (parts). That is roughly
   10 to 40 times today's prices. The 7,500 CR Dray stays. Only the ratio of goods prices to pay matters.
3. **Price follows stock**: normal x (1 +/- 0.35), linear from empty to twice the target (5 days of flow). 1% spread each way.
4. **The captain checks the round trip** at today's prices and sails only if both legs cover the running cost. Otherwise she waits, and looks
   for a better lane about twice a day. Cargo sells at the price on arrival, so trips can lose. The Exchange pays for goods up front.
5. **Robots take 95% of the profit or loss** on the part of the trip they fly. The part of the voyage time hands saved is the owner's in full.
6. **Boosts** keep the 300 s half-life, and what is left on arrival carries over to the next crossing. A rested grade 1 clear saves about 232 s at
   Helm or Engine (45 CR), 199 s at Electrical (38 CR). Peaks: one player x2.8, two x4.6, four x8.2 (`shift_worth.py`, half=300).
7. **Pay halves** (32 rested, 20 tired), quoted before the shift and capped at 85% of the expected saving (owner may go up to 100%, or lower).
   A fully boosted seat isn't hiring. Fares and teleports halve too. Cargo shifts should shorten handling time by as much (not modelled).
   Pay and goods prices scale together: 16 CR a shift goes with ore 55 and parts 425, 6 CR with 22 and 170, 2 to 4 CR with today's.
8. **Output and use bend with price at once, and grow or shrink over weeks**: at most +10% and -4% a day, on prices smoothed over a
   day, and only when works run above 80% and towns are over 80% served (that gate never bound in the runs). Nothing counts player ships.
9. NPC freighters carry goods only when the gap covers 95% of a robot's haul cost, so they step back when players come.

## Results
`trade_model.py` (ten ports, 13 lanes, works and NPC ships read from the game), `trade_scenarios.py`, `trade_results.txt`.
- A shift is worth 46 to 57 CR to the owner in all 24 cases, 1 to 100 ships, against 32 CR pay.
- Idle owner income a day, 100-day average: 305 to 349 alone, about 180 with 20 ships, about 80 in a world growing 3% a day to 187 ships.
- Margin on voyage cost, after the goods: 43% alone, 25% with 20 ships, 11% in the growing world (`risk.py`, `risk_results.txt`).
- Losing round trips: under 1%, 2% and 3%, by 370, 800 and 560 CR on a trip that costs about 4,000. With sale prices fixed at departure
  (`lock=True`) losses were about 10 CR. Asking for a bigger margin before sailing cut trade and owner income and didn't cut losses.
- If voyages could fail and lose the cargo, each 1-in-100 chance would need about 4 to 5 points of margin.
- 100 ships at once: waiting falls from 88% to nothing by day 70. With growth off it stays at 98%.
- Growth caps of 3% and 5% a day fell behind a world growing 3% a day (tested on the fixed-price version).

## Limits
- The model subtracts a flat 220 s a shift; it doesn't simulate seats, fatigue or timing. `shift_worth.py` checks those separately.
- 1,000 ships in one day still wait 86% of the time after two months. Size the ports before a public launch.
- A lone ship on the lane from Bramblewick or most Sound lanes earns under 100 a day. Start new owners out of Brassmoor.
- The model starts at 2.5 times today's production. With few ships, earnings swing over about two months.

Codex's attack (`brief-2.md`, `codex-attack-2.md`) was on an earlier version: 20% owner share plus 10 points a shift, no pay cap, no carry-over.
