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
	var w := int(size.x)
	var h := int(size.y)
	var fill := Pal.DUSK if _held else Pal.SLATE
	if not tappable:
		fill = Pal.NIGHT
	draw_rect(Rect2(1, 0, w - 2, h), Pal.VOID)
	draw_rect(Rect2(0, 1, w, h - 2), Pal.VOID)
	draw_rect(Rect2(1, 1, w - 2, h - 2), fill)
	if tappable and not _held:
		draw_rect(Rect2(2, 1, w - 4, 1), Pal.STEEL)
	var f := PixelFont.get_font()
	draw_string(f, Vector2(5, 3 + PixelFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, w - 10, PixelFont.SIZE, accent)
	for i in lines.size():
		draw_string(f, Vector2(5, 3 + LINE * (i + 1) + PixelFont.ASCENT), lines[i], HORIZONTAL_ALIGNMENT_LEFT, w - 10, PixelFont.SIZE, Pal.MIST)
	if right != "":
		var rw := f.get_string_size(right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_string(f, Vector2(w - 5 - rw, 3 + PixelFont.ASCENT), right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)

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
