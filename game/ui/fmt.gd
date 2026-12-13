class_name Fmt
extends RefCounted
## Text formatting for the pixel UI (all caps; the font has no lowercase).

static func dur(seconds: int) -> String:
	var s := maxi(0, seconds)
	if s < 60:
		return "%dS" % s
	var m := s / 60
	if m < 60:
		return "%dM" % m
	return "%dH %02dM" % [m / 60, m % 60]

static func cr(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out + " CR"

static func rested_word(r: float) -> String:
	if r >= 0.99:
		return "WELL RESTED"
	if r >= 0.5:
		return "A LITTLE TIRED"
	if r > 0.0:
		return "TIRED"
	return "WORN OUT"
