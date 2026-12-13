class_name RoutePlate
extends Control
## A brass route plate: the ship's name, a line between two ports with a
## little ship marker moving along it, the status and the berth wage.

var ship := ""
var from := ""
var to := ""
var status := ""
var wage := 0
var progress := 0.0

func _init() -> void:
	custom_minimum_size = Vector2(0, 50)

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
	draw_string(HeadingFont.get_font(), Vector2(9, 6 + HeadingFont.ASCENT), ship.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.GOLD)
	var wt := "%d CR" % wage
	var ww := f.get_string_size(wt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
	draw_string(f, Vector2(w - 9 - ww, 7 + PixelFont.ASCENT), wt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.CREAM)
	# the route line, port dots at either end, the ship somewhere between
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
	# ship marker: a tiny hull with a lit engine
	draw_rect(Rect2(done - 3, y - 2, 6, 3), Pal.MIST)
	draw_rect(Rect2(done - 3, y - 2, 6, 1), Pal.BONE)
	draw_rect(Rect2(done + 3, y - 1, 1, 1), Pal.MIST)
	draw_rect(Rect2(done - 5, y - 1, 2, 1), Pal.CYAN)
	draw_string(f, Vector2(9, 25 + PixelFont.ASCENT), "%s to %s" % [from, to], HORIZONTAL_ALIGNMENT_LEFT, w - 18, PixelFont.SIZE, Pal.MIST)
	draw_string(f, Vector2(9, 35 + PixelFont.ASCENT), status, HORIZONTAL_ALIGNMENT_LEFT, w - 18, PixelFont.SIZE, Pal.PALE)
