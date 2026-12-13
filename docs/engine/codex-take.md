# Build Engine next, with Critical Mass

I'd move Critical Mass out of the hypothetical Reactor station and put it straight into Engine. It already has the right fiction, a particularly good clock, and a physical objective that a player can understand by looking at the machine. It also gives Spacehands a second kind of work that immediately matters to the crew.

## 1. My shortlist

| Rank | Puzzle | Station | Why |
|---|---|---|---|
| 1 | **Critical Mass** | Engine | The approaching fuel pellet is both a clock and a preview. Dropping fuel into a hot core feels like operating machinery, and Engine already contributes to speed. |
| 2 | **Scurry** | Helm | Steering a moving ship through a course you prepare ahead of it is a wonderful fit. Tim called it a good start. I'd want to solve the abrupt dead-end failures before putting wages on it. |
| 3 | **Logjam** | Cargo | Sliding freight into complete, secured tiers makes excellent physical sense. Tim explicitly found the chains satisfying and fun, and the incoming rows supply the pace. Cargo still needs an economic purpose. |

I'd retire the assumption that Tumble gets the next slot. Tipping an entire hold is delightful, but its finite, thoughtfully dealt tray benefits from contemplation. Logjam already has a reason for the player to keep working.

Critical Mass has the strongest evidence of sustained design iteration. Tim's feedback shaped the heat display, feed line, cinders, grapple and manifold. I wouldn't mistake that for an explicit endorsement of the final version. But several of its hardest design problems have already been identified and addressed.

It also offers a good contrast with Shunt. Electrical is about displacing whole lines on a crowded, fixed surface. Engine is about building and excavating a changing landscape, watching it fall, and deliberately arranging the conditions for a burn.

There's a real ship-level reason to do this now. `ShipStats.only_built` currently gives Electrical the entire speed contribution on every ship. Opening Engine gives seven of the ten ships a genuine division of labour. On ships with both, Engine will account for roughly 54% of the available speed boost.

## 2. One shift — clear the manifold

The drive is running hot. Five coolant valves are obstructed by spent fuel. **Get all five flowing again.**

Keep the prototype's seven-column, eight-row core. Drop pellets into columns. A pellet burns when it has exactly its required number of neighbours, including diagonals. Hotter pellets need fewer additional neighbours. A solitary burn leaves a cinder, while neighbouring burns sweep cinders away. Gravity can set off further burns.

A valve latches open permanently the first time its column empties. That gives the player five unmistakable accomplishments, even on a poor shift.

I'd start testing with **36 deliveries and a 120-second working limit**, ending on whichever comes first, all five valves opening, or the core becoming unplayable. The prototype's one-move bot typically needs 29 turns and its two-move bot 17, so there's a reasonable starting point for tuning.

Keep Tim's feed line. The next pellet visibly approaches the loader over eight seconds. Tap to drop, or hold and slide to inspect the landing, then release. When the feed catches up, the pellet drops in the aimed column, or a seeded legal column if unattended. The feed and working clock stop during reactions. A covered pause stops both.

For settlement, use:

- **Progress:** valves opened divided by five.
- **Clear:** all five flowing.
- **Spare:** the smaller of the fractions of deliveries and working time remaining.

Those values go directly into `ShipStats.quality` and `StationSkill`. Three valves earns meaningful credit. A fast, economical clear earns more. There's no separate arcade score competing with the job.

The console is a chunky mustard-enamel casting with a black ceramic well, a visible brass feed rail and five mechanical valve indicators. Use the Spacehands 96 heat ramps, with distinct pellet silhouettes and surface markings for readability. Above it, each opened valve sends a pulse of cyan coolant through a corresponding pipe. The uneven orange light on the engineer's face settles into a steady glow. The fifth valve brings the drive into a smooth, deep idle.

## 3. Let people get good at it

| Grade | Proposed tuning |
|---|---|
| 1–3 | Mostly 2s and 3s, shallow core, generous opening arrangements, eight-second feed. Teach cinders immediately. |
| 4–6 | Introduce 4s, occasional announced casks and the grapple. |
| 7–10 | Introduce 5s and the remaining tools. Hold the feed at eight seconds. |
| 11–18 | Full rules. Gradually deepen the initial load toward the prototype's 26 blocks. |
| 19–25 | Increase cask frequency slowly toward one every three deliveries. Feed approaches seven seconds. |
| 26–30+ | Gradually reduce tool frequency and approach a six-second feed. Hold there until human results justify going further. |

Keep the 36 deliveries throughout initially. Remove the prototype's within-level escalation. Use the existing fractional rating changes, so a tight clear advances only a quarter grade and four valves holds the rating steady.

## 4. Replay

Add `ShiftRules.replay_engine(seed, grade, log)` and dispatch by the authority's stored station. Log integer active milliseconds and committed actions, for example `["drop", 2340, 4]`, `["pull", 6180, 2, 6]`, and `["timeout", 14180, 3]`.

Replay regenerates the core, feed, tools and casks from the seed, checks deadlines and legality, and resolves every reaction in a fixed order. Ignore animation frames. Validate active duration against authority elapsed time. Derive all settlement values from the replay.

## 5. The biggest risk

**Players may enjoy the fireworks without understanding what they caused.** Tim already encountered incidental combos in earlier versions. A clock could make that worse.

I'd test ten first-time players on real phones, alternating generous and timed feeds on comparable seeded cores. After three shifts, ask each to point to a pellet they can deliberately burn and explain how they'd reach a particular valve.

My shipping threshold would be eight of ten succeeding, with typical shifts lasting 60–150 seconds. If they can't do it, improve the aiming feedback and opening deals before touching the difficulty curve. The pleasure worth protecting is seeing a clogged valve, making a plan, and hearing that particular pipe come alive.