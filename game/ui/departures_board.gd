class_name DeparturesBoard
extends Container
## The port's departures board (art direction v2): one manufactured object,
## dark enamel backing behind glass, a cast header plate, cream lettering,
## brass prices, an amber lamp beside each offer and thin rules between
## rows. Children (Card rows) stack inside it.

var title := "DEPARTURES"
var note := ""
const PAD := 5
const HEAD := 18

func _get_minimum_size() -> Vector2:
	var h := HEAD + PAD * 2
	for c in get_children():
		if c is Control and c.visible:
			h += int(c.get_combined_minimum_size().y)
	if note != "":
		h += 13
	return Vector2(0, h)

func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		var y := HEAD + PAD
		for c in get_children():
			if c is Control and c.visible:
				var m: Vector2 = c.get_combined_minimum_size()
				fit_child_in_rect(c, Rect2(PAD, y, size.x - PAD * 2, m.y))
				y += int(m.y)
		queue_redraw()

func _draw() -> void:
	var w := int(size.x)
	var h := int(size.y)
	# housing: gunmetal frame, soot glass, rivets
	draw_rect(Rect2(0, 0, w, h), Pal.VOID)
	draw_rect(Rect2(1, 1, w - 2, h - 2), Pal.GUNMETAL)
	draw_rect(Rect2(1, 1, w - 2, 1), Pal.STEEL)
	draw_rect(Rect2(1, h - 2, w - 2, 1), Pal.SOOT)
	draw_rect(Rect2(3, HEAD, w - 6, h - HEAD - 3), Pal.VOID)
	draw_rect(Rect2(4, HEAD + 1, w - 8, h - HEAD - 5), Pal.SOOT)
	for p in [Vector2(3, 3), Vector2(w - 5, 3), Vector2(3, h - 5), Vector2(w - 5, h - 5)]:
		draw_rect(Rect2(p, Vector2(2, 2)), Pal.HAZE)
		draw_rect(Rect2(p + Vector2(1, 1), Vector2(1, 1)), Pal.SOOT)
	# header plate
	var f := PixelFont.get_font()
	var hf := HeadingFont.get_font()
	var tw := hf.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x
	draw_rect(Rect2(8, 3, tw + 10, 13), Pal.SOOT)
	draw_string(hf, Vector2(13, 5 + HeadingFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.GOLD)
	# a little departures clock face on the header
	var cx := w - 14
	draw_rect(Rect2(cx - 5, 4, 11, 11), Pal.SOOT)
	draw_rect(Rect2(cx - 4, 5, 9, 9), Pal.BONE)
	draw_rect(Rect2(cx, 6, 1, 4), Pal.VOID)
	draw_rect(Rect2(cx, 9, 3, 1), Pal.VOID)
	if note != "":
		draw_string(f, Vector2(PAD + 2, h - PAD - 3), note, HORIZONTAL_ALIGNMENT_LEFT, w - PAD * 2 - 6, PixelFont.SIZE, Pal.HAZE)
