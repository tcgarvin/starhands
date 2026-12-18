# Trim 2: Crosstalk (Fable, 18 Dec 2026)

Answer to trim2-brief.md. Written without reading Codex's.

## The idea
One machine per shift, with a hidden wiring map. Each column has a control and a needle; some controls also push other needles. You wiggle a control, see who follows, and then trim in the right order with the right overshoot. Old Trim trained a touch; this trains a touch plus a mental map.

Why it stops being "centre everything until it stays": links are strong (0.5-1.2, old Trim 0.12-0.30) and mostly one-way, so order matters, and moves are counted against a par. Centring blindly still finishes at low grades, but slowly and over par; at high grades loops make it chase forever.

**The satisfying moment:** round 4 of a shift. Three needles are out. You already know B drags C and D pushes A backwards, so you set D, overshoot B on purpose, touch C once, and every needle slides into green together. Three moves, no corrections, tone goes clean.

## Model
- `target_i = control_i + sum_j K[i][j] * control_j + offset_i + drift_i(t)`; needle chases target with time constant tau.
- K is fixed for the whole shift. Each round only the offsets change. Round 1 is survey, rounds 2-6 are using what you learned.
- Display ±50, control travel ±75, red beyond ±40.
- Round generated backwards: pick a solution with controls within ±60, at least two needing 20+ travel, derive offsets. Start: controls keep their positions, at least two needles out of green, none in red.

## Two marks only
- **Needle:** fat brass bar, the actual value.
- **Control:** thin tick on the column's left edge. Drag anywhere in the column, relative, multi-touch.
- No target ghost, no fader block. The gap between tick and needle is the information.

## What gets revealed
- Nothing up front. No pipes, ever.
- While you hold a control and have moved it 12+ units, any other gauge whose needle has responded by 4+ units lights its bezel amber. That link is now "logged".
- Next time you hold that control, logged gauges show a small ▲ (follows) or ▼ (opposes) on the bezel, only while held. No strength shown; you judge that by eye.
- So the map is recalled one control at a time, on touch, and only the parts you earned. From grade 20 the arrows go and only the amber lamp remains.

## Phone width
Max 6 columns. At 360 px: 12 px margins, 4 px gaps, 6 x 52 px columns = 332 px. Minimum column width 52 px. Fewer columns grow to a 76 px cap. Buttons sit in a row beneath, never beside.

## Numbers
| | G1 | G10 | G30 |
|---|---|---|---|
| Columns | 3 | 4 | 6 |
| Links | 1 | 3 | 7 |
| Link strength | 0.6 | 0.4-0.9 | 0.5-1.2 |
| Negative links | 0 | 1 | 3 |
| Skip-a-neighbour links | 0 | 1 | 3 |
| Two-way loops | 0 | 0 (1 from 14) | 2 |
| Loop product (max) | - | 0.5 | 0.8 |
| Green | ±10 | ±8 | ±6 |
| Tau | 0.35 s | 0.45 s | 0.60 s |
| Drift amp | 3 | 5 | 7 |
| Drift period | 14-18 s | 10-14 s | 7-10 s |
| Round time | 25 s | 22 s | 20 s |

Generation rules: links are directed, random source and destination; max 2 in and 2 out per column (3 out at G30); no column left wholly unlinked from grade 10; reject maps with |det(I+K)| < 0.3. Interpolate linearly as before.

## Round rules
- All needles green fills the settle bar in 1.5 s; drains 1x when not. Full bar = TRIMMED, then a 0.7 s telegraph and the next round's offsets step in.
- Red builds strain 20 %/s, recovers 12 %/s. Full = TRIP, round scores 0. Three trips end the shift.
- Timeout: ROUGH if every needle is within 2x green, else LOST.
- Round 1 gets +10 s and the clock waits for the first touch.
- Drift is per needle, sine, as now. It makes you centre properly rather than park on the edge, and it is the reason a late correction is sometimes right.

## Scoring
- A move = one grab-to-release that changes a control by 3+ units.
- Par = columns, for rounds 2-6. Round 1 par = columns + links.
- TRIMMED 100 + up to 60 time + 40 clean (minus 10 per move over par). ROUGH 40. LOST or TRIP 0.
- Shift promotion as the shared shell: 5 of 6, +2 for 6 with 900+.
- End banner draws the true map, so you can check what you inferred.

## First wheel (grade 1, scripted)
Three gauges A B C, one hidden link B to C at +0.6.
1. Round 1: only B is out (+25). Coach: "Drag B to green." C slides out as you do; its bezel lights. Coach: "B dragged C along. Now trim C."
2. Round 2: B and C both out. Coach: "B moves C. C moves nothing. Which first?" Wrong order costs a third move and the coach says so.
3. Round 3: only C is out, but by more than its own control comfortably reaches. Coach: "Wiggle a control first. Watch who follows."
4. Rounds 4-6: no coaching beyond the move count against par.

Later coach lines: "Opposes: ▼ means it goes the other way." (first negative link), "These two push each other. Move both at once." (first loop), "Over par. Probe once, then commit."

## Buttons (enter grade 12)
One brass push-button under the columns, a changeover valve. It switches one hidden link between two states: reroute (A to C becomes A to D) or flip sign. Pressing is instant and counts as a move. Needles lurch, so you see what changed. About one round in three is only reachable in the other state (the solution would need travel past ±75). Two buttons from grade 20, four combined maps. Logged arrows are kept per state.

## Other mechanisms, in the order I'd try them
1. **Seized valve (grade 15):** one control is locked for the round, drawn with a red tick. Its needle can only be brought in through other columns' links. This is the purest test of knowing the map.
2. **Crossed lines (grade 18):** one pair of controls is swapped; each drives the other's needle. Found in one wiggle, funny the first time, and it scrambles habits.
3. **Slow line (grade 22):** one link arrives 1.5 s late. You commit, wait, and trust the map instead of chasing.
4. **Reseat (grade 25):** after round 3 one link changes. The lamp for it goes dark; re-probe or be surprised.

## Toggles to keep for the playtest
Reveal (lamp + arrows / lamp only / nothing), Par (on / off), Map (per shift / new every round). If per-shift mastery makes rounds 4-6 too easy, the third toggle is the first thing to flip.

## What to watch
Does Tim wiggle before committing by round 2? Does he overshoot on purpose? Does he say which gauge he will move next and why?
