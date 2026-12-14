class_name HelpTap
extends Control
## The station nameplate as a button: tap it for the puzzle's help book
## (Tim, 14 Dec 2026). Sits over the plate every machine draws at (9, 5);
## the plate lights while pressed.

var station := ""
var grade := 1
var _down := false

## Put a HelpTap over `machine`'s nameplate. The book opens over `screen`.
static func attach(machine: Control, title: String, station_: String, grade_: int) -> HelpTap:
	var t := HelpTap.new()
	t.station = station_
	t.grade = grade_
	var hf := HeadingFont.get_font()
	var tw := int(hf.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x)
	t.position = Vector2(9, 5)
	t.size = Vector2(tw + 12, 15)
	machine.add_child(t)
	# dev: open the book at once (snapshots): --help-book[=page] [--help-grade=n]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--help-grade="):
			t.grade = int(a.get_slice("=", 1))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--help-book"):
			t.call_deferred("open", int(a.get_slice("=", 1)) - 1 if "=" in a else 0)
	return t

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_down = true
		elif _down:
			_down = false
			if Rect2(Vector2.ZERO, size).grow(4).has_point(e.position):
				open()
		queue_redraw()
		accept_event()

func open(page := 0) -> void:
	var screen := get_parent().get_parent()
	for c in screen.get_children():
		if c is HelpBook:
			return
	screen.add_child(HelpBook.new(station, grade, page))

func _draw() -> void:
	if _down:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(Pal.CREAM, 0.25))
		draw_rect(r, Pal.GOLD, false, 1.0)
