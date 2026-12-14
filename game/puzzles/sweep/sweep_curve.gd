class_name SweepCurve
extends RefCounted
## Difficulty for Sweep (the Helm station) by grade. Same rule as Shunt and
## Burn (Tim, 13 Dec 2026): show the ideas early, raise the real difficulty
## slowly, keep a player at a grade a while. Grade comes from StationSkill.
##
## Codex's apprenticeship (docs/helm/codex-take.md), stretched:
##   1-3    6x6 scope, 5 contacts, 4 to find, 5 sweeps, 4 readings a sweep.
##          The opening always gives a contact away, and patient reading
##          pins the whole field by the 4th sweep.
##   4-8    6 contacts, 5 to find.
##   7      the opening may only offer a good bet (66%), not a sure thing
##   9-15   6 sweeps; readings thin to 3 a sweep from grade 11
##   16-22  7x7 scope, 8 contacts (6 to find), 4 readings again
##   23+    readings thin to 3; the field is pinned later (bets matter)
##   31     9 contacts, 41: 10
##   every grade: the sweep clock 1% shorter (40 s at grade 1, floor 18 s),
##   the last sweep gets 1.75x.
## Hunch's level 1 sits at about grade 4 here. Calibrated with
## game/tools/sweep_sim.gd; tune again from real play.

static func params(grade: int) -> Dictionary:
	var g := maxi(1, grade)
	var d := {"grade": g, "w": 6, "h": 6, "mines": 5, "target": 4, "waves": 5, "start": 6, "per": 4,
		"solve_by": 4, "open_odds": 1.0, "fresh": ""}
	if g >= 4:
		d.mines = 6
		d.target = 5
		d.solve_by = 5
	if g >= 7:
		d.open_odds = 0.66
	if g >= 9:
		d.waves = 6
		d.solve_by = 6
	if g >= 11:
		d.per = 3
	if g >= 16:
		d.w = 7
		d.h = 7
		d.mines = 8
		d.target = 6
		d.start = 7
		d.per = 4
		d.solve_by = 6
	if g >= 23:
		d.per = 3
		d.solve_by = 7
	if g >= 31:
		d.mines = 9
		d.target = 7
	if g >= 41:
		d.mines = 10
		d.target = 8
		d.solve_by = 8
	match g:
		4: d.fresh = "six"
		7: d.fresh = "bets"
		9: d.fresh = "sixth"
		16: d.fresh = "wide"
	d["think"] = snappedf(maxf(18.0, 40.0 * pow(0.99, g - 1)), 0.1)
	d["last_x"] = 1.75
	d["tries"] = 40 if d.open_odds >= 1.0 else 20
	return d
