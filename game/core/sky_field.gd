class_name SkyField
## The sky as one texture over the whole map (Tim, 16 Dec 2026): not a
## landmark per region but quiet background, like a skybox. Two layers, both
## pure functions of where she is on the map (no state, a fixed seed), so the
## same stretch of space always looks the same and new ports simply sit
## inside it:
## - the tint: the sky's own colour drifts slowly across the map (navy here,
##   red-black there, violet-black, moss-black), blending as she crosses;
## - the pieces: Astra's generic background art (wisps, haze, a dust blot, a
##   far smudge, an asteroid field, the edge of a dark planet) scattered over
##   the map, each seen only near its spot. Usually one in view, sometimes
##   none, rarely two.
## Art: tools/art_src/space/field/, exported to res://art/space/field/<piece>.png.
## Drawn by ShipView (NAV, and the tint behind SHIP).

const SEED := 16122026

## Sky tints: the darkest palette colours, each a step off VOID in its own
## hue (navy, iron, red-black, violet-black, moss-black, soot-brown).
const TINTS := [Pal.NIGHT, Pal.SOOT, Pal.SABLE, Pal.GRAPE, Pal.BOG, Pal.CHAR]
## Map units between tint anchors: a hue holds for about one lane.
const TINT_CELL := 11.0
## Map units between piece slots, and how likely a slot holds a piece.
const CELL := 7.0
const FILL := 0.6

## The pieces and how often each turns up. "rocks" is an asteroid field (many
## small rocks, nearer than the stars), "limb" rises from the bottom edge,
## "opaque" ones hide the stars behind them.
const PIECES := {
	"wisp_a": {"w": 3}, "wisp_b": {"w": 3}, "wisp_c": {"w": 3},
	"haze_a": {"w": 3}, "haze_b": {"w": 2}, "haze_c": {"w": 2},
	"dark_a": {"w": 2, "opaque": true},
	"lane_a": {"w": 2},
	"cluster_a": {"w": 2}, "smudge_a": {"w": 2}, "smudge_b": {"w": 2},
	"limb_a": {"w": 1, "opaque": true, "edge": 1},
	"rocks": {"w": 3},
}
const ROCKS := ["rock_1", "rock_2", "rock_3", "rock_4", "rock_5", "rock_6"]

## A stable random number in [0, 1) for integers (a, b) and a salt.
static func _h(a: int, b: int, salt: int) -> float:
	var x := hash([SEED, a, b, salt])
	return float(x & 0xffffff) / float(0x1000000)

static func _smooth(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

## The sky's colour here, like a skybox (Tim: "literally the skybox might be a
## different color"): {hues: [[Color, share], ...]}. Each anchor of a coarse
## grid picks one of TINTS (or plain VOID); the sky is VOID with each nearby
## hue dithered in at its share (they add to at most MAX), so crossing from
## one hue to the next is a slow blend, never a jump.
const MAX := 0.5
static func tint(pos: Vector2) -> Dictionary:
	var gx := pos.x / TINT_CELL
	var gy := pos.y / TINT_CELL
	var ix := int(floor(gx))
	var iy := int(floor(gy))
	var fx := _smooth(gx - ix)
	var fy := _smooth(gy - iy)
	var weight := {}
	for c in [[0, 0, (1 - fx) * (1 - fy)], [1, 0, fx * (1 - fy)], [0, 1, (1 - fx) * fy], [1, 1, fx * fy]]:
		var hue := hue_at(ix + c[0], iy + c[1])
		weight[hue] = weight.get(hue, 0.0) + float(c[2])
	var keys := weight.keys()
	keys.sort()
	var out := []
	for k in keys:
		if k >= 0 and float(weight[k]) > 0.0:
			out.append([TINTS[k], MAX * float(weight[k])])
	return {"hues": out}

## The hue of tint anchor (i, j): an index into TINTS, or -1 for plain VOID.
static func hue_at(i: int, j: int) -> int:
	return -1 if _h(i, j, 1) < 0.2 else int(_h(i, j, 2) * TINTS.size())

## The piece in grid slot (i, j), or {} if the slot is empty.
static func slot(i: int, j: int) -> Dictionary:
	if _h(i, j, 10) >= FILL:
		return {}
	var at := Vector2((i + 0.15 + 0.7 * _h(i, j, 11)) * CELL, (j + 0.15 + 0.7 * _h(i, j, 12)) * CELL)
	var total := 0
	for k in PIECES:
		total += int(PIECES[k].w)
	var pick := _h(i, j, 13) * total
	var piece := ""
	for k in PIECES:
		pick -= int(PIECES[k].w)
		if pick < 0.0:
			piece = k
			break
	return {"piece": piece, "at": at, "radius": 2.6 + 1.6 * _h(i, j, 14),
		"seed": hash([SEED, i, j, 15]) & 0xffff}

## What's in view: at most two pieces, nearest first. Each has its piece, x
## (0 left .. 1 right: ahead at the right, abeam in the middle, behind at the
## left, as she passes), side (-1 above her lane, +1 below; "edge" pieces
## always below), near (1 at its spot .. 0 at the edge of where it's seen:
## NAV slides it off the top or bottom edge as near falls to 0, so nothing pops
## in) and seed (for rocks).
static func view(pos: Vector2, heading: Vector2) -> Array:
	var hd := heading.normalized() if heading.length() > 0.0001 else Vector2.RIGHT
	var found := []
	var ci := int(floor(pos.x / CELL))
	var cj := int(floor(pos.y / CELL))
	for i in range(ci - 1, ci + 2):
		for j in range(cj - 1, cj + 2):
			var s := slot(i, j)
			if s.is_empty():
				continue
			var d: Vector2 = s.at - pos
			var dist := d.length()
			if dist >= float(s.radius):
				continue
			var a := absf(hd.angle_to(d))
			var cross := hd.x * d.y - hd.y * d.x
			var side := -1 if cross <= 0.0 else 1
			side = int(PIECES[s.piece].get("edge", side))
			found.append({"piece": s.piece, "x": 0.93 - 0.86 * a / PI, "side": side,
				"near": 1.0 - dist / float(s.radius), "seed": s.seed,
				"opaque": PIECES[s.piece].get("opaque", false)})
	found.sort_custom(func(p, q): return p.near > q.near)
	return found.slice(0, 2)
