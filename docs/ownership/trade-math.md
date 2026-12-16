# Trade math (15 Dec 2026; rules 1 to 5, 7 and 8 and world pay are in the game)

Tim's answer to round 1: no mail money for empty holds, no world-paid base pay on player ships. A pure trading ship must profit,
capacity should grow through supply and demand, idle margins thin, active labour a net positive as a rule. That evening he added: keep the
five-minute fade (one player shouldn't quite max a ship alone), cutting pay is fine, and the margin should match the risk of failed trades.

Later that evening he asked for: no robot pay (upkeep is a few parts, covering ship and robots), cheaper goods, a higher speed cap, and slower
robots. This version does that. Older versions are in git history.

## The rules
1. **Upkeep is real goods.** One crate of parts per 5 hours under way (`wear`=0.2 an hour) and 0.06 fuel per unit of distance, taken off the shelf at
   the port she leaves. No robot pay, no dues, no robots' cut. Waiting and handling cost nothing.
2. **Normal prices are cost-plus.** Ore 55, crops 35, fuel 65 at the source. Elsewhere: the maker's price plus a robot Dray's upkeep for the haul at
   a 60% full hold. Made goods: inputs landed, plus 25 (rations) or 75 (parts). Parts come out at about 320 to 390 (48 today).
3. **Price follows stock**: normal x (1 +/- 0.15), linear from empty to twice the target (10 days of flow). 1% spread each way.
4. **The captain checks the round trip** at today's prices and sails only if it covers upkeep. Otherwise she waits, and looks for a better lane about
   twice a day. Cargo sells at the price on arrival, so trips can lose. The Exchange pays for goods up front.
5. **Speed**: robots alone at half today's pace (`slow`=2); full boost is 80x that (`mult`), which is 40x today's robots (10x today). 300 s half-life
   kept, leftovers carry over. Brassmoor to Kettle: robots 6 h, one player 30 min, two 18, four 12 (today 3 h, 86, 53, 30).
6. **World ships pay 20 plus or minus 6 rested**, half tired (Tim; first drafted as 32). A rested shift saves about 38 CR of parts at Helm or Engine, 33 at Electrical. Pay is quoted first and capped at 90%
   of that. Fares and teleports halve. Cargo shifts already shorten the 20 min handling in the game.
7. **Output and use bend with price at once, and grow or shrink over weeks**: at most +10% and -4% a day, on prices smoothed over a day.
   Nothing counts player ships.
8. NPC freighters fly at the slower pace too, buy the same upkeep, and carry goods only when the gap covers 95% of a robot's haul cost.
   (In the game since 16 Dec they load by the same rule as a hand's ship, without the 95%.)

## Results
`trade_model.py` (ten ports, 13 lanes, works and NPC ships read from the game), `trade_scenarios.py`, `trade_results.txt`, `risk.py`.
- A shift is worth 27 to 50 CR, 41 on average, in 24 cases against 32 pay. Two fall below pay, both a ship alone in the world.
- Idle owner income a day (five seeds): 510 to 680 alone, 380 to 450 with 20 ships, about 130 in a world growing 3% a day to 187.
- Margin on voyage cost 36%, 29%, 11%. Losing round trips 1%, 2%, 15%, by 105, 190 and 120 CR on a trip that costs about 780.
- Holding out for a 10% margin (`edge`=.1) in the growing world: 7% lose, same income, but 55% of the time at berth instead of 32%.
- Worked nonstop by tired hands (`full_time.py`, growing world, margin on upkeep plus wages): idle 11%, owner alone about 340%, owner plus one hired
  hand 80%, owner plus three 45%, hired hands only 16 to 17%. The owner is left about 5, 320, 265, 250 and 85 to 115 CR an hour.
- Pay range (`pay_range.py`, hired hands nonstop): the owner's sensible ceiling for a rested shift is about 36 CR in the growing world and 40 with 20
  ships, half that tired, whatever the team size. By 44 robots do as well. World ships' pay is the floor: at 20, an owner's range is about 20 to 36.
- Everyone loading in port (`loading.py`, Tim's idea, 4 robot minutes a shift as in the game, pay 12 tired, growing world), owner's CR an hour with
  and without: alone 418 / 316, plus one hired 499 / 313, plus three 724 / 334, two hired only 233 / 186, four hired only 463 / 248.
- If voyages could fail and lose the cargo, each 1-in-100 chance per crossing needs about 6 points of margin.
- 100 ships at once: waiting falls from 83% to 2% by day 100. With growth off it stays near 88%.

## Limits
- Every shift saves the same average time; seats, fatigue and timing aren't simulated. `shift_worth.py` is from the earlier cost rules.
- 1,000 ships in one day still wait 76% of the time after two months. Size the ports before a public launch.
- A lone ship that never changes lane earns under 50 a day on 8 of 13 lanes. With changes allowed, 390 to 810 from any.
- In one of eight runs a lone ship flown very hard (8 shifts a crossing) got stuck waiting 96% of the time.
- Earnings swing by half or more over a few months.

Codex's attack (`brief-2.md`, `codex-attack-2.md`) was on an earlier version: 20% owner share plus 10 points a shift, no pay cap, no carry-over.
