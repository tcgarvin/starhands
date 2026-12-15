# Electrical (Shunt): stars that match, and the arc

15 Dec 2026, from Tim's play on the phone.

## Stars match their colour

A star used to match nothing; the only way to fire it was to push it out of
the far end, which took two or three of the panel's precious pushes. Tim kept
treating the purple star as a purple part anyway. Now it is one: a star is a
part of its colour (`c = sc`) and groups like any other. When a group with a
star pops, every other part of that colour pops with it and lights its socket.
Pushing a star out of the far end still fires it the same way. A fresh star
never arrives as a pop (`Shunt._settle_star`). The bolt still passes over stars.

## The arc (late-panel drought)

Tim: late in a panel it is often clear you can't finish, and the game goes
dull. Is it the design, or not making enough combos?

Measured with `tools/shunt_endgame.gd` (200 panels a cell). "sighted" picks
the push whose first pop lights most, roughly what a person can read off the
board; keen sees the whole chain and chases chains and charge. "tail" is
pushes spent with four or fewer dark cells left (median/p90 over panels that
got there); "late useful" is the share of legal pushes whose first pop lights
something once the panel is 75% lit; "3-dry" counts runs of three pushes in a
row that light nothing in the second half of a panel.

Before (stars already matching, no arc):

| grade | bot | clear% | tail med/p90 | late useful | 3-dry | charge back |
|---|---|---|---|---|---|---|
| 3 | casual | 62 | 5/9 | 6% | 0.65 | 5.3 |
| 3 | sighted | 89 | 4/9 | 6% | 0.34 | 4.2 |
| 3 | keen | 98 | 4/9 | 6% | 0.30 | 7.4 |
| 8 | casual | 34 | 7/14 | 4% | 0.78 | 7.5 |
| 8 | sighted | 85 | 6/13 | 5% | 0.66 | 8.6 |
| 8 | keen | 96 | 7/16 | 5% | 0.94 | 16.2 |
| 16 | casual | 30 | 9/16 | 4% | 1.01 | 8.3 |
| 16 | sighted | 76 | 7/15 | 5% | 0.84 | 9.2 |
| 16 | keen | 89 | 9/19 | 4% | 1.03 | 16.6 |

**Answer: it is mostly the design.** Every bot, the chain-chaser included,
lights 4 to 6 cells a push early and under 1 once the panel is 75% lit, then
spends a long tail hunting the last few scattered sockets. Combos do matter:
keen earns about twice the charge back and clears more. But they don't fix the
tail; keen's tail is as long as anyone's.

The fix (Claude, agreed by Codex, see codex-take.md): **the arc**. Once the
panel is 75% lit, decided at the start of each push, a pop also lights the dark
sockets edge to edge with any popped part. The dead sockets show a gold rim
with sparks stepping round it while the arc is live, so you can aim at them.
Chain surges (diagonals, growing reach from the third pop) are unchanged, so
combos stay the big way to finish. Help page "THE ARC" from grade 1.

After (arc from 75%):

| grade | bot | clear% | tail med/p90 | late useful | 3-dry | charge back |
|---|---|---|---|---|---|---|
| 3 | casual | 76 | 3/6 | 13% | 0.46 | 4.6 |
| 3 | sighted | 96 | 2/4 | 14% | 0.13 | 3.3 |
| 3 | keen | 99 | 2/4 | 14% | 0.10 | 5.4 |
| 8 | casual | 52 | 4/10 | 11% | 0.53 | 6.5 |
| 8 | sighted | 92 | 3/7 | 12% | 0.28 | 6.3 |
| 8 | keen | 98 | 3/9 | 10% | 0.42 | 10.9 |
| 16 | casual | 51 | 5/11 | 9% | 0.64 | 7.1 |
| 16 | sighted | 86 | 3/8 | 10% | 0.39 | 6.6 |
| 16 | keen | 96 | 3/10 | 9% | 0.41 | 10.6 |

The tail halves, useful late pushes double, dry spells halve, and the gap
between casual, sighted and keen play stays. Arc from 85% was tried too: less
of the same. Panels are easier overall (casual +15 to +20 points), and the old
cliff at grade 5 (casual 65% to 28%) is now a slope (76, 77, 57, 53, 51, 46,
45 at grades 1, 3, 5, 8, 12, 16, 20 in shunt_sim). Starting charge was left
alone (Codex: cutting it makes more hopeless positions before the arc arrives);
the station rating will settle players a little higher up the curve. Grade 30
(six colours) is still a cliff, as before; not touched here.

Codex's other point, not built: measure doomed positions (one charge left and
no push that can finish or earn charge).

Usage:

    Godot --headless --path game --script res://tools/shunt_endgame.gd -- 200 casual,sighted,keen 3,8,16 0.75
