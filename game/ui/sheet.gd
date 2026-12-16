class_name Sheet
extends Control
## Base for the venue sheets (All Work, Chart, Comms, Locker, Goals, Fleet,
## join terms). "full" sheets cover the screen with a title plate on top
## and CLOSE at the bottom; "panel" sheets rise from the bottom over the
## venue, which stays visible behind a soot dither (palette-safe). Subclasses
## fill build_body(area) and may update in place in tick() (every 0.5 s).

signal closed

var title := ""
var panel := false
var panel_h := 150
var close_text := "CLOSE"
var area := Rect2()
var _shade: ImageTexture
var _t := 0.0

static func open_on(parent: Control, s: Sheet) -> Sheet:
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(s)
	return s

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var vp := get_viewport_rect().size
	var sa := Safe.insets(self)
	var bottom := maxi(4, int(sa.bottom))
	var img := Image.create_empty(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.set_pixel(0, 0, Pal.VOID)
	img.set_pixel(1, 1, Pal.VOID)
	_shade = ImageTexture.create_from_image(img)
	var close := PixelButton.new(close_text, "plain")
	close.size = Vector2(vp.x - 8, 15)
	close.position = Vector2(4, vp.y - bottom - 15)
	close.pressed.connect(close_sheet)
	add_child(close)
	if panel:
		var top := vp.y - bottom - 19 - panel_h
		area = Rect2(6, top + 16, vp.x - 12, panel_h - 18)
	else:
		var top := maxi(2, int(sa.top)) + 20
		area = Rect2(4, top, vp.x - 8, vp.y - bottom - 19 - top - 2)
	build_body(area)

func build_body(_a: Rect2) -> void:
	pass

func tick() -> void:
	pass

func _process(d: float) -> void:
	_t += d
	if _t >= 0.5:
		_t = 0.0
		tick()

func close_sheet() -> void:
	closed.emit()
	queue_free()

func _draw() -> void:
	var vp := size
	var hf := HeadingFont.get_font()
	if panel:
		draw_texture_rect(_shade, Rect2(Vector2.ZERO, vp), true)
		var r := Rect2(2, area.position.y - 16, vp.x - 4, area.size.y + 18)
		draw_rect(r, Pal.VOID)
		draw_rect(r.grow(-1), Pal.GUNMETAL)
		draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(r.size.x - 2, 1)), Pal.STEEL)
		draw_rect(Rect2(r.position.x + 2, area.position.y - 2, r.size.x - 4, r.size.y - 16), Pal.SOOT)
		draw_string(hf, Vector2(r.position.x + 5, r.position.y + 3 + HeadingFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.GOLD)
		# the strip under CLOSE
		draw_rect(Rect2(0, vp.y - maxi(4, int(Safe.insets(self).bottom)) - 18, vp.x, vp.y), Pal.VOID)
		return
	draw_rect(Rect2(Vector2.ZERO, vp), Pal.VOID)
	var ty := area.position.y - 18
	draw_rect(Rect2(0, 0, vp.x, ty + 15), Pal.NIGHT)
	draw_rect(Rect2(0, ty + 15, vp.x, 1), Pal.DUSK)
	draw_string(hf, Vector2(6, ty + 3 + HeadingFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.GOLD)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if panel and e.position.y < area.position.y - 16:
			close_sheet()
		accept_event()

## A text label inside the body.
func text(t: String, pos: Vector2, w: float, col := Pal.MIST) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART    # before the text, or the text sets the width
	l.text = t
	l.position = pos
	l.size = Vector2(w, 0)
	l.add_theme_color_override("font_color", col)
	add_child(l)
	return l
