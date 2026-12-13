class_name Card
extends Control
## A tappable two-line card on navy enamel (job postings, crew rows).

signal pressed

var title := ""
var sub := ""
var right := ""
var accent := Pal.BONE
var tappable := true
var _held := false

func _init(t := "", s := "", r := "", a := Pal.BONE) -> void:
	title = t
	sub = s
	right = r
	accent = a
	custom_minimum_size = Vector2(0, 19)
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
	draw_string(f, Vector2(4, 3 + PixelFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, w - 8, PixelFont.SIZE, accent)
	draw_string(f, Vector2(4, 11 + PixelFont.ASCENT), sub, HORIZONTAL_ALIGNMENT_LEFT, w - 8, PixelFont.SIZE, Pal.MIST)
	if right != "":
		var rw := f.get_string_size(right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_string(f, Vector2(w - 4 - rw, 3 + PixelFont.ASCENT), right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)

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
