class_name BurnCurve
extends RefCounted
## Difficulty for Burn (the Engine station) by grade. Same rule as Shunt
## (Tim, 13 Dec 2026): show the pieces early, raise the real difficulty
## slowly, and keep a player at a grade for a while. Grade comes from the
## station rating (StationSkill), a fraction of a grade per shift.
##
## What each grade asks, roughly:
##   1     slow burn (0.50 sections/s), a long wait to plan, short trail,
##         the first section already joined, generous grace at a dead end
##   2     double bends (a friendly new piece)
##   4     bolted sections (one, then one more every 6 grades, max 5)
##   14    slag (a dead cell; one more every 10 grades, max 3)
##   every grade: the burn ~1.2% faster (cap 1.15/s), the gauge +1, the wait
##         a little shorter, the trail a section longer every 4 grades
##   breakers: 2 a shift to grade 5, then 1. A tripped breaker forgives a
##         dead end (the burn holds in a socket you can aim) but marks the
##         shift as a pass, not a cruise, for the rating.
## Scurry's level 1 (0.62/s, goal 40, trail 18) sits at about grade 10 here.
## Calibrated with game/tools/burn_sim.gd; tune again from real play.

static func params(grade: int) -> Dictionary:
	var gr := maxi(1, grade)
	var fresh := ""
	match gr:
		2: fresh = "double"
		4: fresh = "bolt"
		14: fresh = "slag"
	return {
		"grade": gr,
		"speed": minf(1.15, snappedf(0.50 * pow(1.012, gr - 1), 0.001)),
		"goal": mini(90, 30 + (gr - 1)),
		"lead": maxf(2.5, 6.0 - 0.15 * (gr - 1)),
		"trail": mini(26, 12 + (gr - 1) / 4),
		"grace": maxf(0.22, 0.45 - 0.02 * (gr - 1)),
		"w_d": 0.12 if gr >= 2 else 0.0,
		"bolts": 0 if gr < 4 else mini(5, 1 + (gr - 4) / 6),
		"stones": 0 if gr < 14 else mini(3, 1 + (gr - 14) / 10),
		"joined": 1 if gr < 6 else 0,
		"breakers": 2 if gr < 6 else 1,
		"hold": 4.0 if gr < 10 else 3.0,
		"fresh": fresh,
	}
