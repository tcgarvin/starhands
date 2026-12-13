# Claude's take: next station = Engine, built on Scurry

Written before reading Codex's take.

## Pick
1. **Scurry -> Engine.** A pulse of drive plasma runs through the engine's conduit and never
   stops; you turn conduit sections ahead of it. Realtime is the rule, not a bolt-on, so the
   time element is native. Tim asked for this game himself (12 Dec), played it, called it "a
   good start", liked the bolted tiles, and his v2 notes are already applied. It feels nothing
   like Shunt (tap a tile on a running clock vs. drag a line and think). Engine feeds speed at
   0.35, so a shift visibly brings the ship in sooner. "Keep the drive in balance and the heat
   down" fits: a broken run is a flame-out.
2. **Tumble -> Cargo.** The old plan's pick. Lovely fiction (tip the hold in a swell) but no
   clock: "nothing moves unless the player moves it" is its whole design, and Cargo feeds no
   stat yet. Bolting on a swell timer fights the game.
3. **Lasso -> Helm.** Realtime, can't crash, deadline on charge. Tim found it hard to read and
   called v2 "Nice"; it shares the pipe family with Scurry. Better saved for a later Helm once
   Engine proves the realtime frame.

## The shift
- One floor = one shift. The **burn**: fill the drive bar (tiles run, +crumbs = fuel cells,
  +crossings) before the plasma dead-ends. Reaching the goal = drive restored (clear).
- A dead end is a **flame-out**: the shift ends with partial credit (bar share), not a fresh
  floor. No lives. Grace 0.22 s kept.
- Time element: the plasma never stops; pace rises slowly with grade. Dash = **boost**
  (multiplier), the planner's reward.
- Partial credit = bar share, same shape as Shunt's lit share, so ShiftRules.value/pay and
  ShipStats.quality reuse cleanly (spare = how fast/clean: unused time or long boosts).
- Console: the floor sits in an engine console; the room above (engine room) glows hotter /
  the drive cone lights as the bar fills; flame-out sputters it.

## Curve (gentle)
Grade = StationSkill as Shunt. Introduce early, tighten slowly:
- 1: slow walk (0.5 t/s), long start wait, low goal, trail 24, no specials.
- 2 double bends (friendly), 4 bolts (2), 8 stones (1), more slowly after.
- Pace +1.5%/grade (cap ~1.2 t/s around grade 40), goal +2/grade, trail stays long.
Bolts/stones were the biggest killers in sims, so they come late and few.

## Replay
Fixed step (1/60 s). Log entries: ["w", steps] wait/advance, ["r", cell] rotate,
["d", 1|0] dash on/off. Authority replays create(seed, grade) and the log; identical result.

## Risk
Realtime + tracing pipe by eye on a 7x9 grid at ~22 px tiles on a phone (we are 180 px wide
logical?). Tile size and legibility is the big unknown. Test on device early: a 7x9 floor at
the console's width, and a bot in the screen for a recorded run.
