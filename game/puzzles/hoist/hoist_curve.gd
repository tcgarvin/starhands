class_name HoistCurve
extends RefCounted
## Difficulty for Hoist (the Cargo station) by grade. Same rule as the other
## stations (Tim, 13 Dec 2026): show the ideas early, raise the real
## difficulty slowly, keep a player at a grade a while.
##
## Logjam's level ramp, stretched (Claude + Codex, docs/cargo/README.md):
##   1      3 batches of 3 gold crates, 3 tiers dealt, the lift clock 20 s,
##          short crates common, long ones rare. 4 tiers dealt from 3,
##          4 crates a batch from 4
##   2      slings (Logjam's kegs) start, common, thinning to 5% by ~grade 40
##   5      ballast (snags): one at a time, two from 15, three from 25, four 35
##   10     5 gold crates a batch; 4 tiers stay when the lift clears down
##   20     6 a batch;  30: 7 and 5 tiers stay;  40: 8
##   every grade: the clock 2% shorter (floor 8 s); one-bay crates get
##   rarer and four-bay ones commoner (Logjam's main structural ramp), at a
##   quarter of Logjam's pace per grade.
## Calibrated with game/tools/hoist_sim.gd; tune again from real play.

static func params(grade: int) -> Dictionary:
	var g := maxi(1, grade)
	var lf := 1.0 + 0.25 * (g - 1)          # Logjam's level, as a fraction
	var one := maxf(0.3, 4.0 - 0.3 * (lf - 1.0))
	var four := minf(5.0, 1.0 + 0.15 * (lf - 1.0))
	var d := {"grade": g, "keys": 3 if g < 4 else 4, "batches": 3, "keep": 3, "start_rows": 3 if g < 3 else 4,
		"len_w": {1: one, 2: 4.0, 3: 3.0, 4: four},
		"gap_w": {1: 2.0 + 0.12 * (lf - 1.0), 2: 4.0, 3: maxf(1.0, 3.0 - 0.12 * (lf - 1.0))},
		"sling": 0.0, "ballast": 0.0, "ballast_max": 0, "fresh": ""}
	if g >= 2:
		d.sling = maxf(0.05, 0.16 - 0.003 * (g - 2))
	if g >= 5:
		d.ballast = minf(0.35, 0.12 + 0.01 * (g - 5))
		d.ballast_max = mini(4, 1 + (g - 5) / 10)
	if g >= 10:
		d.keys = 5
		d.keep = 4
	if g >= 20:
		d.keys = 6
	if g >= 30:
		d.keys = 7
		d.keep = 5
	if g >= 40:
		d.keys = 8
	match g:
		2: d.fresh = "sling"
		5: d.fresh = "ballast"
		10: d.fresh = "five"
		20: d.fresh = "six"
	d["think"] = snappedf(maxf(8.0, 20.0 * pow(0.98, g - 1)), 0.1)
	return d
