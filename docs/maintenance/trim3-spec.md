# Trim 3, "Banks": merged spec (Fable + Codex, 18 Dec 2026)

Fable reconciled trim3-fable.md with trim3-codex.md. Build as proto/trim3.html from trim2.html. Codex has not yet signed off on this merge.

Both answers found the same flaw: in Trim 2 the trimmed position is `u = s` in every switch state, so a switch that only turns links on and off is as ignorable as Reverse. We fixed it two ways that have to be felt, not read. **Ship both behind one Help toggle, Switches: hold (default) / clutch.** They share the rocker row, the flashes and one target formula.

- **Hold (Fable):** a bank is a group of *gauges*. Off freezes them; what they missed stays missed. Closest to "while they're off, the side effects don't apply to them".
- **Clutch (Codex):** a bank is one *control's* outgoing links. Engaged, that tick is locked. Released, it moves but its side effects are cut; re-engaging puts them back. Closest to "need them all to be on and in the right spot".

**The satisfying moment, hold:** one gauge is out and has no tick. You wind it home with a neighbour's tick, hold the bank, wind the neighbour back, release. A ratchet.
**The satisfying moment, clutch:** you switch a bank off, two needles relax, you fix the tick that was pulling them, switch on, and they stay green. You knew they would.

## Model (both modes)
```js
// e[j] = u[j] - s[j] (control error). h[i] = gauge offset (hold mode only, else 0).
target[i] = own[i]*e[i] + sum(j != i, live[j] * M[i][j] * e[j]) + h[i] + drift[i]
needle += (target - needle) * (1 - exp(-dt / tau))
```
Knock: `s[j]` changes by ±k with ticks still and all switches on (as Trim 2).

**Hold rules**
- `live[j] = 1` always. Each gauge is in one bank; `held[i] = !on[bank[i]]`.
- When tick j moves by d, for every held gauge i: `h[i] -= M[i][j] * d` (own response included), so its target does not change. Held needles and their drift freeze; they build no strain.
- Switching on: no jump.
- One gauge is a **follower**: no tick drawn, `e` fixed at 0, moved only through links.
- **Slip** (second knock type): `h[i] += k` on one gauge. No all-on setting fixes it.
- Ticks have no right position; only needles count.

**Clutch rules**
- `h = 0`, no follower, no slips. `live[j] = on[bank of j]`; controls without a bank are always live and always draggable.
- A bank-owned tick is draggable only while its switch is off. Dragging a locked tick pulses its switch.
- Switching changes targets at once; needles follow with tau. Re-engaging a badly set bank kicks its destination needles and can strain.

**Common**
- Win: every switch on and every needle green for the settle hold. Opening any switch clears the filling lamp; finished lamps stay.
- Strain and trip as Trim 2. A trip restores the post-knock snapshot (ticks, `h`) with all switches on.
- Flips are free. Banner shows the map with bank marks and strokes + flips. A switch-essential settle is clean under 40 s.
- Wiring and banks are fixed for the shift.

## Why the switches are necessary
- **Hold:** n gauges, n-1 ticks, so a slip leaves the patterns all-on can reach. In the scripted machine below (script-checked), all on leaves B and D both 13 out at best (green ±8). Solve: lift B 30, ▲ off, drop B 30, ▲ on.
- **Clutch:** A raises B 80% and lowers C 80%; A's balance is knocked 20. A's tick is locked, so nothing fixes A or its pattern until bank 1 is released. Release, lift A 20, engage. Lift only 10 and engaging kicks B and C by 8: the kick measures what is still wrong.

## Switches and reveal
- On any flip: gauges in that bank (hold) or that control's destinations (clutch) flash 220 ms, the owned tick pulses amber in clutch, and a clunk plays (lower for off).
- Drag flash as Trim 2 (4 units, then every 8), live links only: held gauges never flash, a released tick flashes nothing.
- Switches are the clean probe: hold one bank and only the other's wiring lights; release a clutch and watch which needles relax.

## Layout at 360 px
- One rocker row replaces Reverse under the columns. Rockers **96 x 48 px**, 6 px gaps, one or two centred, three fill the 300 px.
- Each rocker shows its mark (● ▲ ■) and ON/OFF with a lever that visibly moves: warm brass on, dark with amber rim off.
- An 8 px strip under each column carries the mark of its bank (hold: every column; clutch: owned columns only), lit when on. Shapes, not only colours.
- Held column: background 40% darker, needle grey. Follower: no tick, a rivet where it would rest. Locked tick (clutch): tick drawn with a small stop.
- Five 60 px columns, 300 px playable height, tested at 360 x 640 with coaching visible.

## Grades
Grades 1-11 are Trim 2 unchanged in hold mode; clutch starts earlier because it adds no new gauge type.

| Grade | Hold | Clutch |
|---|---|---|
| 6-11 | none | 1 switch, 1 control |
| 12-15 | 4 columns, banks 2+2, follower driven from the other bank, 2 slips in 5 knocks | 2 switches |
| 16-17 | 5 columns, banks 2+3, driver in either bank, 2-3 slips | 2 switches |
| 18-23 | same | 2 switches, two banks share a destination with opposite signs |
| 24-27 | banks 2+2+1, 3 switches, 1-2 drivers, 3 slips | 3 switches |
| 28-30 | same, switches ganged (2 toggles banks 1+2, 3 toggles 2+3) | 3 switches, one releases two controls |

Every switch shift opens with a switch-essential settle and has at least three; one plain single-control knock in settles 4-6, so "nothing needs switching" stays a read.

## Generation and checks
Trim 2's table for columns, magnitudes, green, tau, drift, knock size ±(18-26), ±38 cap. Rejection-sample; never accept a failed last attempt.

**Hold**
1. Follower links 0.60-0.85, inside the link budget. Connected graph.
2. Each bank controllable alone: its rows of M have full rank and `max|pinv(rows)| * 30 <= 45`.
3. Slip ±(22-30), on the follower at least half the time. Necessity: with n the left null vector of M (`n * M = 0`), all-on leaves gauge i at least `k * |n[i]| / sum|n|` out. Require green + 6 or more.
4. Bot: hold the other banks, solve the live bank by pseudo-inverse, release; no trip. (Fable's script accepts 12-22% of one-driver maps, 4% with two.)

**Clutch**
1. Owners are controls with outgoing links; the first has at least two. Link budget at least bankCount + 1. Keep at least one ordinary control.
2. Condition number 6 or less in every switch configuration (at most eight).
3. Necessity: freeze owned ticks, least-squares the ordinary ticks against the all-on targets; require `norm(residual) / sqrt(n) > green + driftAmp`.
4. Bot: release all, move ticks to `s`, engage together; no trip.

## Scripted first switch shift
**Hold** (banks ● = A,B and ▲ = C,D; D follower; B raises D 80%; A lowers C 50%; D starts at -24):
1. "The last gauge has no tick. Lift the second tick and watch it."
2. "Now the second is out. Switch ▲ off to hold the last two still."
3. "Bring the second back. Held gauges don't move. Then switch on."

**Clutch** (the example above plus an ordinary D linked to C; A knocked 20):
1. "The first tick is locked. Switch 1 off and watch the other needles."
2. "Those two were being pulled by the first tick. Lift it into green."
3. "Switch 1 back on. If they stay green, you've got it."

Then one plain knock, one switch knock, the rest uncoached. One-off in hold: "One needle slipped alone. No single tick fixes that."

## Toggles (Help)
- **Switches: hold (default) / clutch / never**, and **by grade / always**.
- Ganged switches (hold, G28+): off by default.
- Reveal, Map, Drift as Trim 2. Reverse is removed.

## Where we differed
| Point | Codex | Fable | Picked |
|---|---|---|---|
| A bank is | One control's outgoing links | A group of gauges | Both, by toggle |
| Off does | Unlocks the tick, cuts its side effects | Freezes the gauges; missed moves stay missed | Both |
| Switching back on | Links return, needles kick, can strain | No jump | Each mode's own; it is the main thing to feel |
| Necessity | Engaged ticks are locked | Tickless follower + slips | Each mode's own |
| Default | Clutch | Hold | Hold: the solve is a plan, not one recipe. Clutch is always release, fix own needle, engage. |
| Model | `M * (u - s)` | Path-dependent offsets | Codex's plus `h[i]` |
| First switches | Grade 6 | Grade 12 | Per mode |
| Sets of banks | One switch, two controls at G28 | Ganged switches at G24 | G28 in both; hold's behind a toggle |
| Rockers, feedback | 96 x 48, numbered, lever, pulse and clunk; open switch clears the lamp | Equal-width, shape marks, flash only | Codex's, with shape marks |
| Necessity check | Linear feasibility | Null-vector margin | Null vector for hold; a least-squares bound for clutch (no LP solver in the page) |

## Watch
Hold: does Tim say "that one slipped" before touching anything? Clutch: can he name the switch he needs and predict the kick? Whichever he narrates aloud is the keeper.

## Codex review
See trim3-codex-review.md: signed off on the design with six changes, all applied in the build.

## Built (18 Dec 2026)
- proto/trim3.html replaces the Trim artifact https://claude.ai/artifact/WdumoUeswKVpFFgG9Js5on (trim2.html stays in the repo). Reverse is gone.
- Help: Switches hold (default) / clutch / never, When by grade / always, Ganged (hold, G28+) off by default.
- Codex's changes: holding a bank adds `needle - target` (drift included) to `h` and freezes drift phase, so a needle caught in green stays caught; the hold tutorial's -24 opener is exempt from the slip margin and generated slips test `|n . h| / sum|n|` with accumulated offsets; hold travel is checked by solving each bank against the actual residual (|move| <= 45, ticks may be re-centred with everything held); clutch necessity uses a near-minimax (reweighted least squares) per-gauge check, the tutorial exempt; clutch gives +25 "light touch" for flipping only the switches the knock needed; generators are bounded and fall back.
- Bot check (knows the map; hold steers one bank at a time with the others held, clutch releases all, sets every tick, engages): 6 settles, 0 trips at grades 12, 14, 16, 20, 24, 28, 30 in both modes and both scripted first shifts. Slip margins came out 12.3-16.7 against band + 6 of 12.0-13.8.
- Real pointer check at 360 x 640: the hold tutorial ratchet (lift B, ▲ off, drop B, ▲ on) went all green and coached each step; dragging a locked clutch tick pulses its switch.
