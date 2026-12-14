class_name BridgeFx
extends Control
## The bridge reacts to the scope (art direction v2: the room reacts to the
## puzzle). The helm monitor in Astra's painting shows the sweep arm going
## round with a blip for each locked mark, pings on each new sweep, and
## shows the plotted course when the shift is cleared.

## The helm monitor's glass in deck_helm.png (216 x 104).
const SCREEN := Rect2i(156, 34, 20, 9)

var room: RoomView
var s: Sweep
var plotted := false
var share := 0.0
var _ping := 0.0
var _t := 0.0

func ping() -> void:
	_ping = 0.5

func _process(d: float) -> void:
	_t += d
	_ping = maxf(0.0, _ping - d)
	queue_redraw()

func _draw() -> void:
	if room == null or s == null:
		return
	var o := room.origin() + SCREEN.position
	var r := Rect2(Vector2(o), Vector2(SCREEN.size))
	draw_rect(r, Pal.PETROL if not plotted else Pal.PINE)
	if _ping > 0.0:
		draw_rect(r, Color(Pal.MINT, _ping))
	var c := r.position + r.size / 2.0
	if plotted:
		# the course: a dotted line nose to tail across the glass
		for x in range(0, SCREEN.size.x, 2):
			var y := int(sin((x + _t * 8.0) * 0.5) * 1.5)
			draw_rect(Rect2(o.x + x, int(c.y) + y, 1, 1), Pal.YELLOW)
		return
	# the arm, one turn per sweep
	var a := TAU * (1.0 - s.clock_share()) - PI / 2.0 if s.live() else _t * 2.0
	for k in 6:
		var p := c + Vector2(cos(a), sin(a)) * k
		if r.has_point(p):
			draw_rect(Rect2(int(p.x), int(p.y), 1, 1), Pal.MINT)
	# a blip for each mark locked so far, scattered by where it is on the scope
	for k in s.locked:
		if int(k.i) < 0:
			continue
		var gx := float(int(k.i) % s.w) / maxf(1, s.w - 1)
		var gy := float(int(k.i) / s.w) / maxf(1, s.h - 1)
		draw_rect(Rect2(o.x + 1 + int(gx * (SCREEN.size.x - 3)), o.y + 1 + int(gy * (SCREEN.size.y - 3)), 1, 1), Pal.ORANGE)
