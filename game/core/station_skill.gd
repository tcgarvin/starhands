class_name StationSkill
extends RefCounted
## A hand's rating at a station. Grade = floor(rating). It moves a fraction
## of a grade per shift, so players stay at a grade for a while (Tim, 13 Dec):
## an easy, comfortable restore nudges it up; a big margin (clearly too easy)
## moves it a whole grade; a poor shift eases it back down a little.
##
##   restored, >= half the charge left   +1.0   ("clearly beating it")
##   restored, >= a quarter left         +0.5
##   restored, tight                     +0.25
##   not restored, >= 75% lit            +0.0
##   not restored, >= 50% lit            -0.15
##   not restored, less                  -0.35
## Never below 1.

static func delta(cleared: bool, lit_share: float, spare_share: float) -> float:
	if cleared:
		if spare_share >= 0.5:
			return 1.0
		if spare_share >= 0.25:
			return 0.5
		return 0.25
	if lit_share >= 0.75:
		return 0.0
	if lit_share >= 0.5:
		return -0.15
	return -0.35

static func apply(rating: float, cleared: bool, lit_share: float, spare_share: float) -> float:
	return maxf(1.0, rating + delta(cleared, lit_share, spare_share))

static func grade(rating: float) -> int:
	return maxi(1, int(floor(rating)))
