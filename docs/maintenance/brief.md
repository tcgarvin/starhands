# Design question: a maintenance / tuning puzzle aboard ship (Spacehands)

Spacehands: mobile 16-bit pixel space puzzle MMO with idling, in the spirit of Puzzle Pirates. Read for context (repo is cwd):
docs/robot-crews-speed.md, docs/ownership/README.md, docs/economy/README.md, docs/mining/README.md, docs/electrical/README.md, docs/engine/README.md, docs/helm/README.md.

Current state, briefly:
- Stations with puzzles: Electrical=Shunt (match/chain panel), Engine=Burn (realtime pipe-turning), Helm=Sweep (Hunch-like scanner), Cargo=Hoist (Logjam, port only), Mining=Hew (SameGame, fields only). Critical Mass is reserved for a future Reactor on bigger ships.
- Every station is always manned by a robot at a floor output 0.10. A hand's shift adds a boost that fades (half-life 5 min) back to the floor. Speed = 1 + range x weighted boost; full crew about x80 the robot pace. Robots are never paid; upkeep is fuel plus parts crates (about 1 crate of parts per 5 h); Cob mining wears 0.09 parts per crate of ore cut.
- Ships idle under a robot captain when the owner has been away an hour. Rules from Tim: idle must be profitable but thin; active labour a net positive; no punishing players for being away (he hates games with no steady state). Every puzzle should have a time element and a long, gentle difficulty curve. Every ship has a seat of every station by default.
- Combat (later) will bring hull repair and shields puzzles.

Tim's question, his words: "I want to grow the number of puzzles that are on a ship and useful in general operation... I wonder if there's some physical maintenance as well. Maybe the ship is usually running at 100% capacity, but systems fail or degrade over time, and you have to repair them. The thing I'm not sure about is how would this work during idle mode? ... if you're idling, who does that for you? Or it could just be a tuning game, not a maintenance game... when a ship is damaged, maybe there would be a degraded state. But you could also play it to put a multiplier on other stations, e.g. making the Shunt station 50% more effective."

Give your own independent take, under 600 words:
1. Maintenance vs tuning (or a hybrid): which and why, given idle and the existing boost/fade model.
2. The idle answer: who maintains when nobody is aboard, and what it costs.
3. What the puzzle itself could be (a concrete mechanic, different from the five existing puzzles), with its time element. One or two candidates max.
4. How its effect plugs into the numbers (multiplier on other stations? on parts use? on degradation?), and the risks (e.g. making the other stations feel mandatory-boring, double-dipping the speed cap, a chore tax).
Be opinionated. Plain prose.
