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
@export var accent := Pal.GOLD
@export var brass := false   # the one dominant brass-framed panel per screen
@export var pad := 4
@export var gap := 3

func _init(t := "", is_brass := false) -> void:
	title = t
	brass = is_brass
	if brass:
		pad = 7
		fill = Pal.DUSK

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
	if brass:
		_brass(w, h)
	else:
		# navy enamel (v3 depth): 2px clipped corners, a lit top edge and a
		# 1px underside so the panel sits proud of what's behind it
		draw_rect(Rect2(2, 0, w - 4, h), border)
		draw_rect(Rect2(1, 1, w - 2, h - 2), border)
		draw_rect(Rect2(0, 2, w, h - 4), border)
		draw_rect(Rect2(2, 1, w - 4, h - 3), fill)
		draw_rect(Rect2(1, 2, w - 2, h - 5), fill)
		draw_rect(Rect2(2, 0, w - 4, 1), Pal.STEEL if border == Pal.SLATE else border)
		draw_rect(Rect2(2, 1, w - 4, 1), Pal.DUSK if fill == Pal.NIGHT else Pal.SLATE)
		draw_rect(Rect2(2, h - 1, w - 4, 1), Pal.VOID)
		draw_rect(Rect2(1, h - 2, 1, 1), Pal.VOID)
		draw_rect(Rect2(w - 2, h - 2, 1, 1), Pal.VOID)
	if title != "":
		var font := PixelFont.get_font()
		draw_string(font, Vector2(pad, pad + PixelFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, accent)
		var ly := pad + PixelFont.ASCENT + 2
		draw_rect(Rect2(pad, ly, w - pad * 2, 1), Pal.SLATE if brass else Pal.DUSK)

## The brass instrument cabinet: VOID, GOLD, BRASS, RUST top/left; COPPER,
## BRASS, RUST, VOID bottom/right; stepped corners and a cream glint.
func _brass(w: int, h: int) -> void:
	draw_rect(Rect2(1, 0, w - 2, h), Pal.VOID)
	draw_rect(Rect2(0, 1, w, h - 2), Pal.VOID)
	draw_rect(Rect2(1, 1, w - 2, h - 2), Pal.BRASS)
	draw_rect(Rect2(2, 1, w - 4, 1), Pal.GOLD)
	draw_rect(Rect2(1, 2, 1, h - 4), Pal.GOLD)
	draw_rect(Rect2(2, h - 2, w - 4, 1), Pal.RUST)
	draw_rect(Rect2(w - 2, 2, 1, h - 4), Pal.RUST)
	draw_rect(Rect2(3, 3, w - 6, h - 6), Pal.RUST)
	draw_rect(Rect2(4, 4, w - 7, h - 7), Pal.COPPER)
	draw_rect(Rect2(4, 4, w - 8, h - 8), fill)
	# stepped corner guards
	for c in [Vector2i(1, 1), Vector2i(w - 6, 1), Vector2i(1, h - 6), Vector2i(w - 6, h - 6)]:
		draw_rect(Rect2(c.x, c.y, 5, 5), Pal.BRASS)
		draw_rect(Rect2(c.x + 1, c.y + 1, 3, 3), Pal.GOLD)
		draw_rect(Rect2(c.x + 2, c.y + 2, 1, 1), Pal.RUST)
	draw_rect(Rect2(3, 1, 3, 1), Pal.CREAM)
