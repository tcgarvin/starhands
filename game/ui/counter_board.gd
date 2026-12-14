class_name CounterBoard
extends Control
## Shared drawing for the counters under the picture aboard (NAV orders,
## SHIP's papers, DECK's crew roster): pixel text, 1-bit stamps, a dark
## well with a section title. Subclasses set their height from what they
## hold, so a big ship's longer lists simply make a taller counter.

const LINE := 9
const TITLE := 11

var ship := ""
var voyage := 0
var _t := 1.0

func _process(d: float) -> void:
	_t += d
	if _t >= 1.0 and ship != "" and is_visible_in_tree():
		_t = 0.0
		refresh()

func refresh() -> void:
	queue_redraw()

func _text(t: String, x: float, y: float, c: Color, max_w := -1.0) -> float:
	var f := PixelFont.get_font()
	draw_string(f, Vector2(x, y + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, max_w, PixelFont.SIZE, c)
	return x + f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x

func _text_w(t: String) -> float:
	return PixelFont.get_font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x

func _text_r(t: String, right: float, y: float, c: Color) -> void:
	_text(t, right - _text_w(t), y, c)

func _stamp(rows: Array, x: int, y: int, c: Color) -> void:
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			if r[i] == "#":
				draw_rect(Rect2(x + i, y + j, 1, 1), c)

## A dark well from y, h tall, with a small caps title on a tab; returns
## the y its contents start at.
func _well(y: float, h: float, title: String, note := "") -> float:
	var w := size.x
	draw_rect(Rect2(0, y, w, h), Pal.VOID)
	draw_rect(Rect2(1, y + 1, w - 2, h - 2), Pal.NIGHT)
	draw_rect(Rect2(1, y + 1, w - 2, 1), Pal.DUSK)
	if title != "":
		var tw := _text_w(title)
		draw_rect(Rect2(3, y + 2, tw + 4, TITLE - 2), Pal.DUSK)
		_text(title, 5, y + 3, Pal.GOLD)
		if note != "":
			_text_r(note, w - 4, y + 3, Pal.SLATE)
		return y + TITLE + 2
	return y + 3

## Segments for a 0..1 level.
func _bar(x: float, y: float, n: int, level: float, on: Color, off := Pal.DUSK, seg := 3) -> void:
	var lit := roundi(clampf(level, 0.0, 1.0) * n)
	for k in n:
		draw_rect(Rect2(x + k * (seg + 1), y, seg, 3), on if k < lit else off)
