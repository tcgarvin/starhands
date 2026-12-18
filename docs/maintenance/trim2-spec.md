# Trim 2, "Learn the machine": agreed spec (Fable + Codex, 18 Dec 2026)

Fable reconciled trim2-fable.md with trim2-codex.md. Build as proto/trim2.html in the shared shell (proto-spec.md). Codex has not yet signed off on this merge.

**The satisfying moment:** three needles are wrong. You remember that lifting the second tick raises the fourth needle and lowers the first. One deliberate stroke brings all three into green and the rattle stops.

## Core
- Each shift generates one hidden map and keeps it for all six settles. Settle 1 is discovery; by settle 6 you are playing a machine you know.
- Every control moves its own needle and some others: one-way, either sign, skipping neighbours.
- Each knock shifts the hidden balance of one or two controls, so every needle that control touches moves at once. The puzzle is reading that pattern and picking the control that owns it.

## Simulation
```js
// M: rows = gauges, columns = controls. u = controls, s = hidden balanced setting.
target = M * (u - s) + drift
needle += (target - needle) * (1 - exp(-dt / tau))
```
- Controls and display both ±50; needles pin at the edges. `target` is never drawn.
- Shift start: u = 0; two entries of s set to ±(16-24), the rest 0. Reject starts with fewer than two needles outside green or any beyond ±38.
- After a settle: 0.7 s wind-up, then change K entries of s by ±(18-26), keeping s within ±28. Controls stay put. Resample until at least two targets leave green.
- Drift: independent sine per needle, random phase.

## Two marks
- **Needle:** thick white stroke, green inside the shared stripe.
- **Control:** thin amber tick from the right edge, follows the finger at once.
- Drag anywhere in a column, relative, full height = 100 units, multi-touch.
- Nothing else in the column: no fader block, no ghost, no pipes, no per-gauge lamps.

## Reveal
- When a control has moved 4 units, the background of every other gauge it is wired to brightens for 220 ms; retrigger every further 8 units. No arrows, no direction, no strength. Drift never flashes.
- The end-of-shift banner draws the true map as a small grid of ▲ ▼, so Tim can check what he inferred.

## Layout at 360 px
Max 5 columns. 16 px margins and 14 px panel padding each side leave 300 px: **60 px minimum column**, whole column touchable. Six-lamp settle meter above; button row (44 px) below.

## Numbers
| | G1 | G10 | G30 |
|---|---|---|---|
| Columns | 3 | 4 | 5 |
| Own response | 1.0 | 0.8-1.0 | 0.6-1.0 |
| Extra directed links | 2 | 4 | 8 |
| Link magnitude | 0.60 | 0.50-0.85 | 0.45-1.10 |
| Negative links | 1 | 1 | 3 |
| Green | ±10 | ±8 | ±6 |
| Tau | 0.30 s | 0.40 s | 0.50 s |
| Drift amp | 3 | 5 | 7 |
| Drift period | 14-18 s | 11-15 s | 9-13 s |
| Settle hold | 1.5 s | 1.8 s | 2.0 s |
| Controls knocked (K) | 1 | 1-2 | 2 |

Column 4 arrives at grade 6, column 5 at grade 16. Other values interpolate linearly; round counts.

**Generation:** sample distinct off-diagonal entries of M without replacement; assign signs to match the table. Require: every column linked to at least one other; at least one one-way pair; at least one skip-a-neighbour link; from grade 10 one control reaching three needles including its own. Reject condition number above 6.

## Rules
- All green fills the six lamps over the settle hold; otherwise it drains at 0.5x.
- Red beyond ±42 builds strain 20 %/s, recovers 12 %/s. Full strain = TRIP: controls snap back to the last settled positions, map and knock unchanged. Three trips end the shift.
- No round timer and no "running hot"; experimenting must be safe.
- Score per settle: `100 + max(0, 100 - 4 x seconds)`, wind-up excluded. Settle 1 takes no time penalty.
- Clean settle = no trip and under 30 s. Five clean promote one grade; six clean with 900+ promote two.
- Moves (a grab that changes a control by 3+) are counted and shown per settle in the banner, unscored.

## First wheel (scripted, first-ever shift)
```
A raises A and lowers C by 60%.
B raises B and raises A by 60%.
C raises C alone.
s = [20, 0, 0]  ->  A reads -20, C reads +12.
```
1. "Lift the first tick a little. Watch the other needles."
2. After 8 units: "See the last one fall? Keep lifting." Both enter green together.
3. Knock B by 22: "Two needles moved. Can one tick fix both?"
4. Knock A again: "Remember what the first tick does?"
5. Remaining settles: no coaching. No forced gestures or pauses.

Other coach lines: "A needle can move without its own tick. Find who moved it." (first knock where the owning needle stays green), "Strained. Back to the last good setting." (trip).

## One later mechanism in the build: Reverse button (grade 12+)
A latching brass button under one control. It flips the sign of that control's extra links; its own response is unchanged. Affected gauges flash on press. Generation checks the condition number in both states. Free to press. Coach: "The button turns that tick's side effects around."

## Toggles (Help)
- Reveal: flash (default) / flash + recall arrows (▲ ▼ on already-seen gauges while holding) / none.
- Map: per shift (default) / new every settle.
- Drift: sine / off.
- Button: by grade / always / never.

## Later, not built
Seized valve (one control locked, fix its needle through others), clutch (hold to isolate a control from its links, 2 s per settle), crossed lines (two controls swapped), delayed link (0.8 s late), reseat (one link changes after settle 3), shared drift (two needles on one oscillator).

## Where we differed
| Point | Codex | Fable | Picked |
|---|---|---|---|
| Model | `M * (u - s)`, own response below 1 | control + links + offsets, own = 1 | Codex: one stroke of the right control undoes a knock |
| Control travel | ±50 | ±75 | ±50, tick and needle share one scale |
| Max columns | 5 at 60 px | 6 at 52 px | 5; denser map instead of more columns |
| Links G1/10/30 | 2/5/9 | 1/3/7 | 2/4/8 |
| Reveal | Flash only | Lamp, then ▲ ▼ recall on hold | Flash; recall arrows behind a toggle |
| End banner | Score | Shows true map | Shows true map |
| Move par | None | Par, 40 points | Count and show, unscored |
| Round timer | None, score decays | 20-25 s, ROUGH/LOST | None |
| Trip | Controls back to last settle | Round scores 0 | Codex's |
| Settle drain | 0.5x | 1x | 0.5x |
| Tau | 0.30-0.50 s | 0.35-0.60 s | Codex's; snappy probes read better |
| Button | Reverse one control's side effects | Reroute or flip one link, counts as a move | Codex's, free to press |
| First wheel | Three ticks, two links, one stroke fixes two | One link, "which first?" | Codex's |

## Watch
Does Tim predict aloud, touch a column whose needle is already green, and solve settle 6 faster than settle 2? If rounds feel solved too early, flip Map to new every settle.

## Codex review of this merge

**Agree, with six changes before building.**

- **Generation:** Require a connected graph ignoring direction. Allow controls with zero outgoing links. Otherwise G1 needs three links with a budget of two, and G10 needs five with four. The scripted C already demonstrates why a solo control is useful.
- **Drift:** Change amplitudes from 3/5/7 to **2/3/4**. At G30, independent ±7 drift against ±6 green can punish a perfectly solved machine. Keep the satisfaction of finding the right setting.
- **Knocks:** Cap post-knock targets at **±38**, just like starts. Otherwise two overlapping knocks can put you straight into strain. Guarantee at least **one single-control knock among settles 4–6**, even at G30, for that satisfying recognition stroke.
- **Settle meter:** Give each completed settle one permanent lamp. Fill only the next lamp during the hold. Reset its progress to zero after each knock.
- **Reverse:** Choose a control with **at least two outgoing links**. Otherwise the button risks feeling trivial. Restore its previous state on trip alongside the controls.
- **Phone:** Five columns at 60 px works with **zero gaps**. Draw separators inside columns. Keep **300 px minimum playable height**, 44 px button targets, and test at 360×640 with coaching visible.

Keep the fixed map for all six settles. Learning the machine is the fun.
## Built (18 Dec 2026)
- proto/trim2.html, replacing the Trim artifact https://claude.ai/artifact/WdumoUeswKVpFFgG9Js5on (old version stays as proto/trim.html).
- All six of Codex's review changes are in: connected-graph rule (controls may have no outgoing links), drift 2/3/4, knocks capped at ±38 with one single-control knock in settles 4-6, one lamp per settle (the next lamp fills during the hold and resets on a knock), Reverse on a control with two or more outgoing links and restored on a trip, 360 x 640 checked.
- Builder's choices: the first-ever shift runs the scripted A/B/C wheel (picking a grade in Help skips it); a soft ping sounds when wired gauges flash; the end banner shows the map as a ▲/▼ grid.
- Bot check (knows the hidden setting, eases the ticks to it): 6 settles and no trips at the tutorial and at grades 10, 20 and 30.
