class_name Fmt
extends RefCounted
## Text formatting for the pixel UI (all caps; the font has no lowercase).

static func dur(seconds: int) -> String:
	var s := maxi(0, seconds)
	if s < 60:
		return "%ds" % s
	var m := s / 60
	if m < 60:
		return "%dm" % m
	return "%dh %02dm" % [m / 60, m % 60]

## A ship's speed against her robots alone: "x1.0", "x3.4", "x43".
static func speed(mult: float) -> String:
	return "x%.1f" % mult if mult < 9.95 else "x%d" % roundi(mult)

## A 0..1 station level as a percentage.
static func pct(v: float) -> String:
	return "%d%%" % roundi(100.0 * v)

static func cr(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out + " CR"

static func rested_word(r: float) -> String:
	if r >= 0.99:
		return "well rested"
	if r >= 0.5:
		return "a little tired"
	if r > 0.0:
		return "tired"
	return "worn out"
