class_name RoutePlate
extends Control
## A brass route plate: the ship's name, a line between two ports with a
## little ship marker moving along it, the status and the berth wage.
## Tap it for her chart (a CHART tag in the corner says so): ChartSheet
## with her as its focus, her run lit, or where she lies.

signal tapped
## A tap on her name, when it carries the fleet's ▾ (docs/fleet: you own two).
signal fleet_tapped

var ship := ""
var from := ""
var to := ""
var status := ""
var wage := 0
## Your own ship: she pays you nothing, and the plate says so.
var mine := false
var progress := 0.0
## An express: the ports she passes without docking, [[name, share of the run]].
var passes: Array = []
## In port with no course set: no line to anywhere.
var idle := false
## You own more than one ship: her name gets a ▾ and opens your fleet.
var fleet := false
var _name_w := 0

func _init() -> void:
	custom_minimum_size = Vector2(0, 50)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
		if fleet and e.position.y < 18 and e.position.x < _name_w + 16:
			fleet_tapped.emit()
		else:
			tapped.emit()
		accept_event()

## The CHART tag, bottom right inside the brass, and how wide it is.
func _tag(f: Font, w: int, h: int) -> int:
	var tw := int(f.get_string_size("CHART", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	var r := Rect2(w - 9 - tw - 10, h - 17, tw + 10, 11)
	draw_rect(r, Pal.BRASS)
	draw_rect(r.grow(-1), Pal.UMBER)
	# a little folded map: three panels, the middle one dark
	var m := r.position + Vector2(3, 3)
	draw_rect(Rect2(m, Vector2(1, 5)), Pal.CREAM)
	draw_rect(Rect2(m + Vector2(1, 1), Vector2(1, 5)), Pal.COPPER)
	draw_rect(Rect2(m + Vector2(2, 0), Vector2(1, 5)), Pal.CREAM)
	draw_string(f, Vector2(r.position.x + 8, r.position.y + 2 + PixelFont.ASCENT), "CHART", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.CREAM)
	return int(r.size.x) + 4

func _draw() -> void:
	var w := int(size.x)
	var h := 50
	# brass plate: one dominant brass object on this screen
	draw_rect(Rect2(0, 0, w, h), Pal.VOID)
	draw_rect(Rect2(1, 1, w - 2, h - 2), Pal.BRASS)
	draw_rect(Rect2(1, 1, w - 2, 1), Pal.CREAM)
	draw_rect(Rect2(1, 1, 1, h - 2), Pal.GOLD)
	draw_rect(Rect2(1, h - 2, w - 2, 1), Pal.RUST)
	draw_rect(Rect2(w - 2, 1, 1, h - 2), Pal.COPPER)
	draw_rect(Rect2(4, 4, w - 8, h - 8), Pal.UMBER)
	draw_rect(Rect2(5, 5, w - 10, h - 10), Pal.SOOT)
	for p in [Vector2(2, 2), Vector2(w - 4, 2), Vector2(2, h - 4), Vector2(w - 4, h - 4)]:
		draw_rect(Rect2(p, Vector2(2, 2)), Pal.CREAM)
		draw_rect(Rect2(p + Vector2(1, 1), Vector2(1, 1)), Pal.COPPER)
	var f := PixelFont.get_font()
	var tag := _tag(f, w, h)
	var hf := HeadingFont.get_font()
	draw_string(hf, Vector2(9, 6 + HeadingFont.ASCENT), ship.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.GOLD)
	_name_w = int(hf.get_string_size(ship.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x)
	if fleet:
		# the ▾: a little gold wedge after her name (the font has none)
		var ax := 9 + _name_w + 4
		var ay := 6 + HeadingFont.ASCENT - 5
		for k in 4:
			draw_rect(Rect2(ax + k, ay + k, 7 - 2 * k, 1), Pal.GOLD)
	var wt := "YOURS" if mine else "%d CR" % wage
	var ww := f.get_string_size(wt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
	draw_string(f, Vector2(w - 9 - ww, 7 + PixelFont.ASCENT), wt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.CREAM)
	# the route line, port dots at either end, the ship somewhere between
	if idle:
		draw_string(f, Vector2(9, 18 + PixelFont.ASCENT), "In port at %s" % from, HORIZONTAL_ALIGNMENT_LEFT, w - 18, PixelFont.SIZE, Pal.CREAM)
		draw_string(f, Vector2(9, 31 + PixelFont.ASCENT), status, HORIZONTAL_ALIGNMENT_LEFT, w - 18 - tag, PixelFont.SIZE, Pal.PALE)
		return
	var x0 := 12
	var x1 := w - 12
	var y := 21
	for x in range(x0, x1, 2):
		draw_rect(Rect2(x, y, 1, 1), Pal.GUNMETAL)
	var done := x0 + roundi((x1 - x0) * clampf(progress, 0.0, 1.0))
	draw_rect(Rect2(x0, y, done - x0, 1), Pal.GOLD)
	draw_rect(Rect2(x0 - 2, y - 2, 5, 5), Pal.BRASS)
	draw_rect(Rect2(x0 - 1, y - 1, 3, 3), Pal.CREAM)
	draw_rect(Rect2(x1 - 2, y - 2, 5, 5), Pal.BRASS)
	draw_rect(Rect2(x1 - 1, y - 1, 3, 3), Pal.SOOT)
	# ports she passes without docking: small hollow diamonds on the line
	for m in passes:
		var px := x0 + roundi((x1 - x0) * float(m[1]))
		var c := Pal.GOLD if px <= done else Pal.STEEL
		for k in [[0, -2], [-1, -1], [1, -1], [-2, 0], [2, 0], [-1, 1], [1, 1], [0, 2]]:
			draw_rect(Rect2(px + k[0], y + k[1], 1, 1), c)
	# ship marker: a tiny hull with a lit engine
	draw_rect(Rect2(done - 3, y - 2, 6, 3), Pal.MIST)
	draw_rect(Rect2(done - 3, y - 2, 6, 1), Pal.BONE)
	draw_rect(Rect2(done + 3, y - 1, 1, 1), Pal.MIST)
	draw_rect(Rect2(done - 5, y - 1, 2, 1), Pal.CYAN)
	var line := "%s to %s" % [from, to]
	if not passes.is_empty():
		var full := line + " via " + ", ".join(passes.map(func(m): return m[0]))
		if f.get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x <= w - 18:
			line = full
	draw_string(f, Vector2(9, 25 + PixelFont.ASCENT), line, HORIZONTAL_ALIGNMENT_LEFT, w - 18, PixelFont.SIZE, Pal.MIST)
	draw_string(f, Vector2(9, 35 + PixelFont.ASCENT), status, HORIZONTAL_ALIGNMENT_LEFT, w - 18 - tag, PixelFont.SIZE, Pal.PALE)
