class_name Card
extends Control
## A tappable card on navy enamel: a title, a few lines under it, and a
## figure on the right (job postings).

signal pressed

var title := ""
var lines: Array = []
var right := ""
var accent := Pal.BONE
var tappable := true
var dim := false        # shown but out of reach (e.g. grade too low)
var _held := false

const LINE := 10

func _init(t := "", l: Array = [], r := "", a := Pal.BONE) -> void:
	title = t
	lines = l
	right = r
	accent = a
	custom_minimum_size = Vector2(0, 5 + LINE * (1 + lines.size()))
	mouse_filter = Control.MOUSE_FILTER_STOP

func _draw() -> void:
	# a departures-board row: no box, a lamp, cream text, brass price, a rule
	var w := int(size.x)
	var h := int(size.y)
	if _held:
		draw_rect(Rect2(0, 0, w, h - 1), Pal.NIGHT)
	var f := PixelFont.get_font()
	var lamp := tappable and not dim
	draw_rect(Rect2(1, 4, 3, 3), Pal.ORANGE if lamp else Pal.GUNMETAL)
	draw_rect(Rect2(1, 4, 1, 1), Pal.CREAM if lamp else Pal.GUNMETAL)
	draw_string(f, Vector2(7, 3 + PixelFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, w - 10, PixelFont.SIZE, Pal.STEEL if dim else accent)
	for i in lines.size():
		var lc := Pal.STEEL if dim else (Pal.MIST if i == 0 else Pal.HAZE)
		draw_string(f, Vector2(7, 3 + LINE * (i + 1) + PixelFont.ASCENT), lines[i], HORIZONTAL_ALIGNMENT_LEFT, w - 16, PixelFont.SIZE, lc)
	if right != "":
		var rw := f.get_string_size(right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_string(f, Vector2(w - 2 - rw, 3 + PixelFont.ASCENT), right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.STEEL if dim else Pal.GOLD)
	if lamp:
		# a chevron: tap me
		var cy := h / 2 + 3
		for i in 3:
			draw_rect(Rect2(w - 4 + i - 2, cy - 2 + i, 1, 1), Pal.BRASS)
			draw_rect(Rect2(w - 4 + i - 2, cy + 2 - i, 1, 1), Pal.BRASS)
	draw_rect(Rect2(0, h - 1, w, 1), Pal.GUNMETAL)

func _gui_input(e: InputEvent) -> void:
	if not tappable:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_held = true
		else:
			if _held and Rect2(Vector2.ZERO, size).has_point(e.position):
				pressed.emit()
			_held = false
		queue_redraw()
		accept_event()

func tap() -> void:
	pressed.emit()
