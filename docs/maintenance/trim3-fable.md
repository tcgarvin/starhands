# Trim 3, banks: Fable's answer (18 Dec 2026)

## First, why a plain on/off switch would fail too
Trim 2's model is `target = M * (u - s)`. The trimmed position is `u = s` whatever M is, so any switch that only edits M (Reverse, or links off/on with needles springing back) leaves the answer unchanged. Worse, with every link off each tick moves only its own needle, you land on `u = s` trivially, and switching on changes nothing. The switch has to change what is reachable, so it needs memory.

**Proposal: off means HOLD, and what a held gauge missed stays missed.** That is Tim's "the side effects don't apply to them", taken literally.

**The satisfying moment:** one gauge is out and has no tick of its own. You wind it home with a neighbour's tick, which wrecks the neighbour. Flip the bank to hold, wind the neighbour back, flip on. Click, all green. It is a ratchet.

## 1. Bank and switch
- A bank is a group of **gauges** (columns), not links. Every gauge is in exactly one bank. G12-23: two banks of adjacent columns.
- Switch off: that bank's needles freeze, dim, and stop drifting. No tick moves them, including their own. Their ticks still work on gauges in other banks.
- Switch on: needles resume from where they are. No jump.
- One gauge per machine is a **follower**: needle, no tick. It moves only through links. This is what makes switches necessary (below).

## 2. Why you can't ignore them
Win = every switch on, every needle green. With n gauges and n-1 ticks, all-on cannot reach every needle pattern. Two kinds of knock:
- **Knock** (as Trim 2): pushed through one control's links. One right stroke, all on, fixes it. Don't touch the switches.
- **Slip**: one gauge moves alone. No all-on setting fixes it. You must hold something.

Telling them apart is the read.

**Worked example** (checked by script). Columns A B C D, D is the follower. Banks ● = A,B and ▲ = C,D. Map: A raises A, lowers C 50%. B raises B, raises D 80%. C raises C. Slip: D reads -24.
- All on: only B moves D, and B's needle goes with it. Best compromise leaves B and D both 13 out (green is ±8).
- Solve: lift B 30 (D reaches 0, B reads +30). Switch ▲ off. Drop B 30 (B reads 0, D held). Switch ▲ on. Two strokes, two flips.
- Harder variant: driver in the same bank as the follower (C raises D). Wind D with C, hold ●, pull C back with A (A lowers C; A's needle is held), release. You must know who else moves C.

Brute force is not available: a held gauge cannot be moved at all, and a live bank of 2-3 gauges is still a coupled little machine.

## 3. Flipping back on
Nothing jumps; the cost of a hold is that the lamp cannot fill while anything is off. Held needles build no strain. A trip restores ticks, needles and switches to the post-knock snapshot.

Help toggle **Off: hold / mask** (mask = needles spring back on switch-on and can strain) so Tim can feel the brief's version. I expect it to play as "ignore the switches".

## 4. Reveal
- Wiggle flash unchanged, but held gauges never flash.
- Flipping a switch flashes its bank's gauges once (matters when ganged).
- Switches become the clean probe: hold one bank, wiggle, and only the other bank's wiring lights. The follower flashing under a tick is how you find its driver.

## 5. Growth
| Grade | Columns | Banks | Follower drivers | Slips in 5 knocks |
|---|---|---|---|---|
| 1-11 | Trim 2 unchanged | none | none | 0 |
| 12-15 | 4 | 2+2 | 1, in the other bank | 2 |
| 16-23 | 5 | 2+3 | 1, either bank | 2-3 |
| 24+ | 5 | 2+2+1 | 1-2 | 3 |

G24+ "set of banks": switch 2 toggles banks 1 and 2, switch 3 toggles 2 and 3. All eight states stay reachable, but the hold you want takes a planned order. Help toggle, off by default.

Every shift from G12 opens with a slip on the follower. Keep one plain single-control knock in settles 4-6.

## 6. Layout at 360 px
- Switches replace Reverse in the existing 44 px row under the columns. Equal widths: two at 146 px, three at 96 px, 8 px gaps. Brass rockers with a mark (● ▲ ■) and a lamp.
- An 8 px strip under each column carries its bank's mark, lit when live. Marks are shapes, not just colours.
- Held column: background darkens 40%, needle turns grey, tick stays amber. Follower column: no tick, a small rivet where the tick would rest.

## 7. First switch shift (scripted, G12 first time)
Machine: banks ● = A,B and ▲ = C,D; D follower; B raises D 80%; A lowers C 50%. D starts at -24.
1. "The last gauge has no tick. Lift the second tick and watch it."
2. When D is green: "Now the second is out. Switch ▲ off to hold the last two still."
3. With ▲ off: "Bring the second back. Held gauges don't move. Then switch on."

Later: "One needle slipped alone. No single tick fixes that." (first slip after settle 1).

## 8. Numbers and generation
State: `u[j]`, `o[i]` (gauge offset), `on[b]`.
```js
// tick j moves by d:
for (i of gauges) if (on[bank[i]]) o[i] = clamp(o[i] + M[i][j] * d, -50, 50)
// live gauge: needle eases to o[i] + drift[i]; held gauge: needle and drift frozen
// knock on control j by k (ticks stay put): o += M[:,j] * k   (all gauges; switches are all on)
// slip on gauge i: o[i] += k
```
- Tick positions no longer have a right answer; only needles count. All off lets you re-centre a tick that ran out of travel.
- M is n x (n-1). Own response, link counts and magnitudes as Trim 2's table, with follower links 0.60-0.85 and counted in the link budget.
- Knock: ±(18-26) as now. Slip: ±(22-30), on the follower at least half the time. Post-knock targets capped at ±38.
- Generation checks (rejection sampling; my script accepts 12-22% of maps with one driver, 4% with two):
  1. Connected graph; the follower has its required drivers.
  2. **Each bank is controllable alone:** rows of M for that bank have full rank, and `max|pinv(rows)| * 30 <= 45` (any slip fixed within one tick's travel).
  3. **Slips are necessary:** take n, the left null vector of M (`n * M = 0`). All-on can do no better than `k * |n[i]| / sum|n|` out on gauge i. Require this to be at least green + 6 for every slip you deal; if not, pick another gauge or a bigger k.
  4. Bot check: for each slip, hold all other banks and solve the live bank by pseudo-inverse, then release; must settle with no trip.
- Score: unchanged, but a slip settle is clean under 40 s. Banner shows strokes + flips.

## 9. Reverse
Remove it. It cannot matter while the trimmed position is fixed, and a second kind of button would muddy the switches. The Help toggle becomes **Switches: by grade / always / never**.

## Watch
Does Tim say "that one slipped" before touching anything, and hold a bank to probe wiring unprompted? If the follower feels like a gimmick, use a seized tick instead (same maths).
