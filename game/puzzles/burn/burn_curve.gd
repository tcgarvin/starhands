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
##   4     bolted sections (one, then one more every 8 grades, max 5)
##   9     the swap: a token on the floor; run the burn through it and you
##         hold one swap of any two cold sections (bolted ones too). One
##         held at a time; a new token is dealt 10 sections after you use
##         it (Tim, 17 Dec 2026: a way out of a pickle the layout won't let
##         you escape, between the bolts and the slag)
##   14    slag (a dead cell; one more every 14 grades, max 3)
##   1     straights on the rim (not the corners), so the burn can run along
##         the hull: 12% of rim sections at grade 1, rising to 20% by 17
##   every grade: the burn ~1.2% faster (cap 1.15/s), the gauge +0.6, the
##         wait (9 s at grade 1, 3.75 s at the floor) a little shorter, the trail a section longer every 6 grades
##   breakers: 2 a shift to grade 5, then 1. A tripped breaker forgives a
##         dead end (the burn holds in a socket you can aim) but marks the
##         shift as a pass, not a cruise, for the rating.
##   the exhaust port: dealt at least 4 sections from the start at grade 1,
##         one further every 10 grades (max 7). Its run out made every
##         shift harder, so the gauge, slag, bolts and trail were eased.
## Scurry's level 1 (0.62/s, goal 40, trail 18) sits at about grade 10 here.
## Calibrated with game/tools/burn_sim.gd; tune again from real play.

static func params(grade: int) -> Dictionary:
	var gr := maxi(1, grade)
	var fresh := ""
	match gr:
		2: fresh = "double"
		4: fresh = "bolt"
		9: fresh = "swap"
		14: fresh = "slag"
	return {
		"grade": gr,
		"speed": minf(1.15, snappedf(0.50 * pow(1.012, gr - 1), 0.001)),
		"goal": mini(70, 28 + (gr - 1) * 3 / 5),   # less than before the port: the run out is part of the job
		"lead": 1.5 * maxf(2.5, 6.0 - 0.15 * (gr - 1)),   # the opening wait half as fast again (Tim, 17 Dec 2026)
		"trail": mini(21, 11 + (gr - 1) / 6),   # 7x7 floor: a little shorter than on 7x8
		"grace": maxf(0.22, 0.45 - 0.01 * (gr - 1)),
		"w_d": 0.12 if gr >= 2 else 0.0,
		"rim_i": minf(0.2, 0.12 + 0.005 * (gr - 1)),   # straights along the hull (Tim, 14 Dec 2026)
		"bolts": 0 if gr < 4 else mini(5, 1 + (gr - 4) / 8),
		"swaps": 1 if gr >= 9 else 0,
		"stones": 0 if gr < 14 else mini(3, 1 + (gr - 14) / 14),
		"joined": 1 if gr < 6 else 0,
		"breakers": 2 if gr < 6 else 1,
		"hold": 4.0 if gr < 10 else 3.0,
		"port_far": mini(7, 4 + (gr - 1) / 10),   # how far the port is dealt from the start
		"fresh": fresh,
	}
