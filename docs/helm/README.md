# Helm station: Sweep

14 Dec 2026. The third duty station. Tim's Hunch prototype (knowledge/claude/hunch-*),
reframed as the bridge's scanner: plot a course through drift by reading the scanner's
sweeps and marking the contacts. Code: game/puzzles/sweep/, game/screens/helm.gd.

## Why this one
Claude and Codex each wrote a take without seeing the other (claude-take.md, codex-take.md).
- Claude first: Lasso -> Helm (realtime, can never crash, Tim said "Nice"), flagging that it is
  the same family as Burn (a thing moves, you change the board ahead of it).
- Codex: Hunch -> Helm, as "Sweep". Lasso is too close to Burn, which just shipped, and Tim
  struggled to predict what a Lasso tap would do. Hunch is a third kind of thinking: Shunt is
  manipulating a crowded board, Burn keeping up with a moving one, Sweep deciding on
  incomplete information. Radar is a natural helm fiction, the per-sweep clock is built into
  the rules, input is one tap, and Hunch is Tim's own idea, iterated through eight versions.
- Claude agreed with Codex and built Sweep. Both put Logjam -> Cargo second (it needs Cargo to
  feed a stat first).
- Helm is the last speed station (0.35 of speed), on 7 of 10 ships, and the tug has a painted
  bridge. The Foundry tug (Bucket of Bolts) now has a helm seat, since its rooms include one.

## A shift
- One scope (6x6, 7x7 from grade 16). The scanner has N contacts; find the goal number.
- Each sweep shows readings (Minesweeper numbers), clear sectors (zero, opening one step),
  fog (safe, reading hidden) and 1+ (fog touching a picked zero). All Hunch v8 rules.
  Clear sectors show a gentle starfield (open space) and fog is plain, so the two never
  look alike (Tim, 14 Dec: clearings were rare and he could not tell them from fog).
- Every sweep: mark at least one contact and LOCK. Nothing is checked until the end. Every
  mark beyond the first buys two more readings next sweep.
- The working pace is the sweep clock, drawn as the green arm going round the scope (one turn
  a sweep) and a bar beside the sweep counter: 40 s at grade 1, 1% shorter a grade, floor
  18 s, the last sweep 1.75x. When it comes round the marks lock as they stand; with nothing
  marked, one contact is lost to the scan (Codex: the scanner shouldn't guess for you; Hunch
  placed a random flag). On the last sweep every mark left goes down.
- The reveal: marks turn gold (a lump of drift) or red in the order they were locked, missed
  contacts show grey, and if the goal is met a dotted course is drawn through the clear
  sectors, bottom to top. The helm monitor in the bridge painting shows the arm, a blip per
  locked mark, and the course.
- Settlement: share = found / goal; cleared = goal met; spare = 0.2 per sweep to spare (max
  two) + 0.3 x contacts past the goal. Log: [["s", n], ["m", cell], ["l"]], replayed by
  ShiftRules.replay_sweep.

## Dropped from Hunch
Lives, the streak, the hunch double payout, lanterns and recalls (Codex: no arcade score
competing with the job). Recall may come back if people want somewhere for a deduction to go.

## Curve (SweepCurve)
Grades 1-3: 5 contacts, find 4, 5 sweeps, 4 readings a sweep, the opening always gives one
away and the readings pin the field by the 4th sweep. 4: six contacts. 7: the opening may only
offer a 66% bet. 9: six sweeps. 11: 3 readings. 16: 7x7, 8 contacts, 4 readings again. 23: 3
readings, pinned later. 31: 9 contacts; 41: 10. Bots (game/tools/sweep_sim.gd): perfect logic
clears everything through grade 31 (people won't); a first-timer bot clears ~100% to grade 9,
~80% at 11, ~87% at 23, and its spare slows from 40% (grade 1) to under 20% (grade 23), so the
rating climbs quickly at first and settles. Hunch's level 1 is about grade 4 here.

## Codex's open risk
Does delayed feedback feel like piloting or like an exam? If Tim spends sweeps reluctantly
placing the minimum, Codex would switch Helm to something else and give Logjam to Cargo.
