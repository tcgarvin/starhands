class_name ShuntCurve
extends RefCounted
## Difficulty for Shunt by grade. Tim (13 Dec 2026): the prototypes got hard
## too fast. Introduce the pieces early, but raise the real difficulty slowly
## and keep a player at a grade for a while. Grade comes from the station
## rating (StationSkill), which moves a fraction of a grade per shift.
##
## What each grade asks, roughly:
##   1-3   five colours, small dark patterns (core), generous charge, slow clock
##   2     stars appear      3  bolts       5  cells (charge back)
##   4-9   cross and ring patterns join; the clock tightens a little each grade
##   9     anchors (lock a row and column until sunk)
##   10+   checker, corners, stripes and the whole board join the rotation
##   22    stones begin (one more every 5 grades, max 6)
##   30    six colours (+5 charge: Tim found an extra colour a big jump)
##   50    seven colours
## Calibrated with game/tools/shunt_sim.gd; tune again from real play.
## The clock: 12 s per push at grade 1, x0.97 a grade, never under 6 s.

const PATTERNS_BY_GRADE := [
	[1, ["core"]],
	[4, ["core", "cross", "ring"]],
	[7, ["cross", "ring", "corners"]],
	[10, ["cross", "ring", "corners", "checker", "stripes"]],
	[14, ["ring", "corners", "checker", "stripes", "all"]],
]

static func params(grade: int, s: Shunt) -> Dictionary:
	var gr := maxi(1, grade)
	var colours := 5 if gr < 30 else (6 if gr < 50 else 7)
	var allowed: Array = PATTERNS_BY_GRADE[0][1]
	for row in PATTERNS_BY_GRADE:
		if gr >= row[0]:
			allowed = row[1]
	var pattern: String = allowed[int(floor(s.rnd() * allowed.size()))] if allowed.size() > 1 else allowed[0]
	var stones := 0 if gr < 22 else mini(6, 1 + (gr - 22) / 5)
	var cells := dark_cells(pattern, s.w, s.h).count(true)
	# Charge: enough for a steady player to restore the panel with some to
	# spare at low grades; the margin shrinks slowly.
	var rate := maxf(10.0, 18.0 - 0.25 * (gr - 1))
	var charge := roundi(6 + rate * cells / float(s.w * s.h)) + 5 * (colours - 5)
	var think := maxf(6.0, snappedf(12.0 * pow(0.97, gr - 1), 0.1))
	var kinds := []
	if gr >= 2: kinds.append("star")
	if gr >= 3: kinds.append("bolt")
	if gr >= 5: kinds.append("cell")
	var anchors := gr >= 9
	var fresh := ""
	match gr:
		2: fresh = "star"
		3: fresh = "bolt"
		5: fresh = "cell"
		9: fresh = "anchor"
	var dealt := 0 if kinds.is_empty() else (1 if kinds.size() < 3 else 2)
	return {"grade": gr, "colours": colours, "pattern": pattern, "stones": stones, "charge": charge,
		"think": think, "cells": cells, "kinds": kinds, "anchors": anchors, "fresh": fresh, "dealt": dealt}

static func dark_cells(pattern: String, w: int, h: int) -> Array:
	var d := []
	d.resize(w * h)
	for r in h:
		for c in w:
			var edge := r == 0 or c == 0 or r == h - 1 or c == w - 1
			var near_x := mini(c, w - 1 - c)
			var near_y := mini(r, h - 1 - r)
			var on := true
			match pattern:
				"core": on = not edge
				"ring": on = edge
				"cross": on = (c >= (w >> 1) - 1 and c <= (w >> 1)) or (r >= (h >> 1) - 1 and r <= (h >> 1))
				"checker": on = (r + c) % 2 == 0
				"corners": on = near_x < 2 and near_y < 2
				"stripes": on = c % 2 == 0
			d[r * w + c] = on
	return d
