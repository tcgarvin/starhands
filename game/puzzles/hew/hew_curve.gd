class_name HewCurve
extends RefCounted
## Difficulty for Hew (the Mining station) by grade. Same rule as the other
## stations (Tim, 13 Dec 2026): show the ideas early, raise the real
## difficulty slowly, keep a player at a grade a while.
##
## Tumble's level ramp (build/knowledge/tumble-design.md), stretched. The
## hopper is a share of what the dealer's own line made on that rock, so
## every rock can be filled; the share is the real difficulty and climbs
## about a point a grade. New kinds of rock change the feel, not the pass
## rate (Tumble's finding), so they come early:
##   1      4 ores, the hopper at 30% of the dealer's line, 75 s a rock
##   3      bolts (Tumble's pegs): fixed in the rock, nothing slides past
##   5      a geode (the wild block): counts as any ore
##   8      a fifth ore
##   11     slag (stones): slides, never cuts, breaks when a cut goes beside it
##   20     a sixth ore
##   every grade: the hopper a point higher (to 75% at 46),
##   the grapple clock 1% shorter (floor 45 s). More bolts every 8 grades,
##   a second geode from 15, more slag every 8 grades from 11.
## Calibrated with game/tools/hew_sim.gd (moves of 2.5 to 7.5 s): the
## first-timer bot settles about grade 5, steady about 15 to 20, keen about
## 30. A rock you don't fill still gives its full marks, so a slow hand
## still cuts 20 to 28 scoops a shift. Tune again from real play.

static func params(grade: int) -> Dictionary:
	var g := maxi(1, grade)
	var d := {"grade": g, "rocks": 3, "tips": 3, "tip_at": 10, "max_tips": 5,
		"colours": 4, "pegs": 0, "wilds": 0, "stones": 0, "fresh": "",
		"ratio": minf(0.75, 0.30 + 0.01 * (g - 1)),
		"think": snappedf(maxf(45.0, 75.0 * pow(0.99, g - 1)), 0.1)}
	if g >= 8:
		d.colours = 5
	if g >= 20:
		d.colours = 6
	if g >= 3:
		d.pegs = mini(4, 1 + (g - 3) / 8)
	if g >= 5:
		d.wilds = 2 if g >= 15 else 1
	if g >= 11:
		d.stones = mini(6, 2 + (g - 11) / 8)
	match g:
		3: d.fresh = "bolt"
		5: d.fresh = "geode"
		8: d.fresh = "five"
		11: d.fresh = "slag"
		20: d.fresh = "six"
	return d
