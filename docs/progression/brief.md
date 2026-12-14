# Brief: making progress feel real at the duty stations

Spacehands (this repo). Three duty puzzles are live: Electrical = Shunt, Engine = Burn,
Helm = Sweep (docs/helm/README.md, docs/engine/README.md). Difficulty is a long, slow grade
curve on purpose (game/core/station_skill.gd: a fractional rating moves +1/+0.5/+0.25 per
cleared shift, eases down on poor ones; curves in game/puzzles/*/*_curve.gd, each with a
"fresh" key naming what's new at a grade, which nothing shows yet). The shift chit
(game/screens/report.gd) says "Grade 3, up from 2". The station sheet says "Your grade: 3".
Ships ask a grade to join underway (World.SHIPS grade); pay scales with grade
(ShiftRules.pay); ShipStats.quality rises 8% per grade.

Tim played Sweep: "plays great. I played 4 or 5 rounds perfectly and didn't get the sense it
was going to get harder." Then: "I do still want slower grade, but I wonder if there are
things we could introduce to make it feel like progression is being made."

Constraints: cozy, MMO-shaped (a player's grade is a fact the world can use: crew postings,
ships, other players later), attention-bounded (rested bonus, no grind pressure), 16-bit
pixel art, phone portrait. Ideally ideas that work for every station, not only Helm.

Give your own independent take (500-800 words): your top 5 ideas ranked, each with what the
player sees, why it makes progress felt without speeding the curve, rough cost, and which you
would build first. Say which common ideas you would avoid and why.
