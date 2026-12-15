# Brief, round 2: attack the trade math

Spacehands (this repo), ship ownership, design only. Tim rejected round 1's mail income and world-paid wages. His words:
"I want a pure trading ship to be profitable. My sense is that we either need to lower the base pay for labor, or increase the
margin for trade. ... the simulation needs to grow capacity in response to more player ships, and my hope is that the supply
demand curves help with that. more demand equals higher price equals more supply equals more buying of ingredients to make the
supply, etc. ... The margins per unit time while a user is offline need to be pretty thin, and active labor should be a net
positive as a rule."

Read `docs/ownership/trade-math.md` (the rules), `docs/ownership/trade_model.py` (the model), `docs/ownership/trade_results.txt`
(results), and `game/core/economy.gd`, `game/core/ship_stats.gd`, `game/core/shift_rules.gd`, `game/data/economy.json` as needed.

Attack it. Where is the math wrong, gamed, or true only because of a modelling choice? In particular: exploits (parking, hand swaps,
alts, splitting voyages, owner working her own ship), whether "a shift is worth more than its pay" really holds in every state of
the world, whether the growth loop is really supply and demand or just a knob, runaway money, what happens with one player, what
breaks with thousands, and which rules are too complicated for a cozy phone game. You may run small python checks by reading the model.
Then say what you'd change, with numbers. Under 900 words, most serious first. End with: what you'd keep exactly as it is.
