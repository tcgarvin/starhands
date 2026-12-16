class_name RowsBoard
extends Control
## A compact enamel board for the fixed-height counters: a gunmetal frame,
## soot glass, a small title and rows drawn straight from data. set_rows()
## updates it in place (no child nodes are rebuilt). Rows that don't fit
## the board's height are left off, so the counter never scrolls.
## Row: {title, line ("" for a one-line row), right, lamp (tappable), dim,
## id (row_tapped payload), colour, mid (a second column at mid_x, in
## mid_colour)}; or {head: "SECTION"}; or {text, colour}
## for plain wrapped-free text. With `scrolls` set, rows that don't fit are
## reached by dragging (or the wheel) instead of left off.

signal row_tapped(id: String)

const TOP := 13
const PAD := 3
const LINE := 10

var title := ""
var note := ""
var rows: Array = []
var _shown: Array = []     # [y, h, row]
var _held := -1
var scrolls := false
var scroll := 0.0
var _press := Vector2.ZERO
var _from := 0.0
var _drag := false

func _init(t := "") -> void:
	title = t
	mouse_filter = Control.MOUSE_FILTER_STOP

func set_rows(r: Array) -> void:
	rows = r
	scroll = clampf(scroll, 0.0, _most())
	queue_redraw()

func _top() -> int:
	return TOP if title != "" else 3

func _bottom() -> int:
	return int(size.y) - 4 - (LINE if note != "" else 0)

## How far it can scroll: what's taller than the glass.
func _most() -> float:
	var n := 0
	for r in rows:
		n += row_h(r)
	return maxf(0.0, float(n - (_bottom() - _top() - 1)))

func scroll_to(y: float) -> void:
	scroll = clampf(y, 0.0, _most())
	queue_redraw()

static func row_h(r: Dictionary) -> int:
	if r.has("head"):
		return 11
	if r.has("text"):
		return LINE
	return LINE * 2 if str(r.get("line", "")) != "" else LINE + 1

func _draw() -> void:
	var w := int(size.x)
	var h := int(size.y)
	var f := PixelFont.get_font()
	draw_rect(Rect2(0, 0, w, h), Pal.VOID)
	draw_rect(Rect2(1, 1, w - 2, h - 2), Pal.GUNMETAL)
	draw_rect(Rect2(1, 1, w - 2, 1), Pal.STEEL)
	var top := TOP if title != "" else 3
	draw_rect(Rect2(2, top - 1, w - 4, h - top - 1), Pal.VOID)
	draw_rect(Rect2(3, top, w - 6, h - top - 3), Pal.SOOT)
	if title != "":
		draw_string(f, Vector2(5, 3 + PixelFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, w - 10, PixelFont.SIZE, Pal.GOLD)
		for p in [Vector2(w - 5, 4), Vector2(w - 9, 4)]:
			draw_rect(Rect2(p, Vector2(2, 2)), Pal.HAZE)
			draw_rect(Rect2(p + Vector2(1, 1), Vector2(1, 1)), Pal.SOOT)
	var y := top + 1
	var bottom := h - 4 - (LINE if note != "" else 0)
	_shown.clear()
	if scrolls:
		y -= roundi(scroll)
		for i in rows.size():
			var r: Dictionary = rows[i]
			var rh := row_h(r)
			if y + rh > top and y < bottom:
				_shown.append([y, rh, r])
				_row(f, r, 4, y, w - 8, rh, i == _held)
			y += rh
		# the frame over what runs past the glass, top and bottom
		draw_rect(Rect2(0, 0, w, top), Pal.VOID)
		draw_rect(Rect2(1, 1, w - 2, top - 1), Pal.GUNMETAL)
		draw_rect(Rect2(1, 1, w - 2, 1), Pal.STEEL)
		draw_rect(Rect2(2, top - 1, w - 4, 1), Pal.VOID)
		draw_rect(Rect2(3, bottom, w - 6, h - bottom - 3), Pal.SOOT)
		draw_rect(Rect2(2, h - 3, w - 4, 1), Pal.VOID)
		draw_rect(Rect2(1, h - 2, w - 2, 1), Pal.GUNMETAL)
		draw_rect(Rect2(0, h - 1, w, 1), Pal.VOID)
		if title != "":
			draw_string(f, Vector2(5, 3 + PixelFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, w - 10, PixelFont.SIZE, Pal.GOLD)
		var most := _most()
		if most > 0.0:
			# where you are in it: a brass thumb on the right edge
			var glass := float(bottom - top)
			var th := maxf(6.0, glass * glass / (glass + most))
			draw_rect(Rect2(w - 4, top + roundi((glass - th) * scroll / most), 1, roundi(th)), Pal.BRASS)
	else:
		for i in rows.size():
			var r: Dictionary = rows[i]
			var rh := row_h(r)
			if y + rh > bottom:
				break
			_shown.append([y, rh, r])
			_row(f, r, 4, y, w - 8, rh, i == _held)
			y += rh
	if note != "":
		draw_string(f, Vector2(6, h - 4 - LINE + 1 + PixelFont.ASCENT), note, HORIZONTAL_ALIGNMENT_LEFT, w - 12, PixelFont.SIZE, Pal.HAZE)

func _row(f: Font, r: Dictionary, x: int, y: int, w: int, rh: int, held: bool) -> void:
	if r.has("head"):
		draw_string(f, Vector2(x + 2, y + 2 + PixelFont.ASCENT), r.head, HORIZONTAL_ALIGNMENT_LEFT, w - 4, PixelFont.SIZE, r.get("colour", Pal.BRASS))
		return
	if r.has("text"):
		draw_string(f, Vector2(x + 2, y + 1 + PixelFont.ASCENT), r.text, HORIZONTAL_ALIGNMENT_LEFT, w - 4, PixelFont.SIZE, r.get("colour", Pal.MIST))
		return
	var lamp: bool = r.get("lamp", false)
	var dim: bool = r.get("dim", false)
	if held and lamp:
		draw_rect(Rect2(x, y, w, rh - 1), Pal.NIGHT)
	if lamp:
		# tappable: a lit lamp at the left and a chevron at the right edge
		draw_rect(Rect2(x + 1, y + 3, 3, 3), Pal.ORANGE if not dim else Pal.GUNMETAL)
		draw_rect(Rect2(x + 1, y + 3, 1, 1), Pal.CREAM if not dim else Pal.GUNMETAL)
	var right := str(r.get("right", ""))
	var rw := 0
	if lamp and not dim:
		var cy := y + rh / 2 + (3 if rh >= LINE * 2 else 0)
		for i in 3:
			draw_rect(Rect2(x + w - 3 + i - 2, cy - 2 + i, 1, 1), Pal.BRASS)
			draw_rect(Rect2(x + w - 3 + i - 2, cy + 2 - i, 1, 1), Pal.BRASS)
	if right != "":
		rw = int(f.get_string_size(right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
		if lamp and not dim and rh < LINE * 2:
			rw += 5   # a one-line row: clear of the chevron
		draw_string(f, Vector2(x + w - 1 - rw, y + 1 + PixelFont.ASCENT), right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.STEEL if dim else r.get("right_colour", Pal.GOLD))
	var mid := str(r.get("mid", ""))
	var mx := int(r.get("mid_x", 50))
	draw_string(f, Vector2(x + 7, y + 1 + PixelFont.ASCENT), str(r.get("title", "")), HORIZONTAL_ALIGNMENT_LEFT, (mx - 9) if mid != "" else w - 10 - rw, PixelFont.SIZE, Pal.STEEL if dim else r.get("colour", Pal.BONE))
	if mid != "":
		draw_string(f, Vector2(x + mx, y + 1 + PixelFont.ASCENT), mid, HORIZONTAL_ALIGNMENT_LEFT, w - mx - rw - 4, PixelFont.SIZE, Pal.STEEL if dim else r.get("mid_colour", Pal.MIST))
	var line := str(r.get("line", ""))
	if line != "":
		draw_string(f, Vector2(x + 7, y + 1 + LINE + PixelFont.ASCENT), line, HORIZONTAL_ALIGNMENT_LEFT, w - 9, PixelFont.SIZE, Pal.STEEL if dim else Pal.MIST)
	if rh >= LINE * 2:
		draw_rect(Rect2(x, y + rh - 1, w, 1), Pal.NIGHT)

func _index_at(p: Vector2) -> int:
	for i in _shown.size():
		var s: Array = _shown[i]
		if p.y >= s[0] and p.y < s[0] + s[1] and s[2].get("lamp", false):
			return rows.find(s[2])
	return -1

func _gui_input(e: InputEvent) -> void:
	if scrolls and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		scroll_to(scroll + (LINE * 2 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -LINE * 2))
		accept_event()
		return
	if scrolls and e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT):
		if _drag or absf(e.position.y - _press.y) > 4.0:
			_drag = true
			_held = -1
			scroll_to(_from - (e.position.y - _press.y))
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_press = e.position
			_from = scroll
			_drag = false
			_held = _index_at(e.position)
		else:
			var i := _index_at(e.position)
			if i >= 0 and i == _held and not _drag:
				row_tapped.emit(str(rows[i].get("id", "")))
			_held = -1
			_drag = false
		queue_redraw()

func tap_row(id: String) -> void:
	row_tapped.emit(id)
