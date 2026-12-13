class_name PixelPanel
extends Container
## A framed panel with clipped corners and an optional title tab.
## Lays its children out vertically inside a padded content area.

@export var title := "":
	set(v):
		title = v
		queue_sort()
		queue_redraw()
@export var fill := Pal.NIGHT
@export var border := Pal.SLATE
@export var accent := Pal.AMBER
@export var pad := 4
@export var gap := 3

func _init(t := "") -> void:
	title = t

func _top() -> int:
	return pad + (PixelFont.ASCENT + 4 if title != "" else 0)

func _get_minimum_size() -> Vector2:
	var h := _top() + pad
	var w := 0.0
	var n := 0
	for c in get_children():
		if c is Control and c.visible:
			var m: Vector2 = c.get_combined_minimum_size()
			h += m.y
			w = maxf(w, m.x)
			n += 1
	h += maxi(0, n - 1) * gap
	return Vector2(w + pad * 2, h)

func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		var y := _top()
		for c in get_children():
			if c is Control and c.visible:
				var m: Vector2 = c.get_combined_minimum_size()
				fit_child_in_rect(c, Rect2(pad, y, size.x - pad * 2, m.y))
				y += int(m.y) + gap

func _draw() -> void:
	var w := int(size.x)
	var h := int(size.y)
	draw_rect(Rect2(1, 0, w - 2, h), border)
	draw_rect(Rect2(0, 1, w, h - 2), border)
	draw_rect(Rect2(1, 1, w - 2, h - 2), fill)
	if title != "":
		var font := PixelFont.get_font()
		draw_string(font, Vector2(pad, pad + PixelFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, accent)
		var ly := pad + PixelFont.ASCENT + 2
		draw_rect(Rect2(pad, ly, w - pad * 2, 1), Pal.DUSK)
