class_name ButtonBand
extends Control
## The location's venue buttons: three across the bottom 24 px of every
## venue painting (docs/location-screens.md). The painting reserves and
## paints the band's backing; code draws the buttons from the location's
## skin, so they match across that location's paintings. Exactly one button
## is pressed (the venue you're in). A dark slot keeps its place, unlit;
## tapping it shows a short note above the band.

signal picked(slot: String)

const H := Places.BAND
const MARGIN := 3
const GAP := 2

var port := "brassmoor"
var current := "ships"
var draw_backing := false     # placeholder paintings don't reserve the band
var note := ""
var _note_t := 0.0
var _held := ""
var _skin := {}

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(0, H)

func setup(p: String, cur: String) -> void:
	port = p
	current = cur
	_skin = Places.skin(p)
	queue_redraw()

func _rects() -> Array:
	var w := (size.x - MARGIN * 2 - GAP * 2) / 3.0
	var out := []
	for i in 3:
		out.append(Rect2i(int(MARGIN + i * (w + GAP)), 2, int(w), H - 3))
	return out

func _process(d: float) -> void:
	if _note_t > 0.0:
		_note_t -= d
		if _note_t <= 0.0:
			note = ""
			queue_redraw()

func _draw() -> void:
	if _skin.is_empty():
		_skin = Places.skin(port)
	var w := int(size.x)
	if draw_backing:
		var b: Array = _skin.backing
		draw_rect(Rect2(0, 0, w, H), b[1])
		draw_rect(Rect2(0, 0, w, 1), b[0])
		draw_rect(Rect2(0, 1, w, 1), b[2])
		draw_rect(Rect2(0, H - 1, w, 1), b[0])
	var rs := _rects()
	for i in 3:
		var slot: String = Places.SLOTS[i]
		var state := "normal"
		if Places.is_dark(port, slot):
			state = "dark"
		elif slot == current:
			state = "pressed"
		_button(rs[i], Places.venue_name(port, slot), state, _held == slot and state == "normal")
	if note != "":
		_note()

## One button: edge, a lit top, a face and a 2 px underside; pressed sits
## 1 px lower with the underside gone, lit by the skin's pressed colours.
func _button(r: Rect2i, text: String, state: String, held: bool) -> void:
	var c: Dictionary = _skin[state]
	var sink := 1 if (state == "pressed" or held) else 0
	var x := r.position.x
	var y := r.position.y
	var bw := r.size.x
	var bh := r.size.y - 2
	# underside (raised buttons only), then the body with clipped corners
	if sink == 0:
		draw_rect(Rect2(x + 1, y + bh, bw - 2, 2), c.shade)
		draw_rect(Rect2(x + 1, y + bh + 1, bw - 2, 1), c.edge)
	draw_rect(Rect2(x + 1, y + sink, bw - 2, bh), c.edge)
	draw_rect(Rect2(x, y + sink + 1, bw, bh - 2), c.edge)
	draw_rect(Rect2(x + 1, y + sink + 1, bw - 2, bh - 2), c.face)
	draw_rect(Rect2(x + 2, y + sink + 1, bw - 4, 1), c.light)
	var lines := _wrap(text.to_upper(), bw - 4)
	var f := PixelFont.get_font()
	var lh := PixelFont.ASCENT + 1
	var th := lines.size() * lh - 1
	var ty := y + sink + floori((bh - th) / 2.0)
	for i in lines.size():
		var tw := f.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_string(f, Vector2(x + floori((bw - tw) / 2.0), ty + i * lh + PixelFont.ASCENT), lines[i],
			HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, c.text)

## One line if it fits, else split at the space nearest the middle.
static func _wrap(t: String, w: int) -> Array:
	var f := PixelFont.get_font()
	if f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x <= w or not t.contains(" "):
		return [t]
	var best := -1
	for i in t.length():
		if t[i] == " " and (best < 0 or absi(i - t.length() / 2) < absi(best - t.length() / 2)):
			best = i
	return [t.left(best), t.substr(best + 1)]

func _note() -> void:
	var f := PixelFont.get_font()
	var tw := int(f.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	var nw := tw + 10
	var x := floori((size.x - nw) / 2.0)
	var y := -15
	draw_rect(Rect2(x, y, nw, 13), Pal.VOID)
	draw_rect(Rect2(x + 1, y + 1, nw - 2, 11), Pal.NIGHT)
	draw_rect(Rect2(x + 1, y + 1, nw - 2, 1), Pal.DUSK)
	draw_string(f, Vector2(x + 5, y + 3 + PixelFont.ASCENT), note, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MIST)

func _at(p: Vector2) -> String:
	var rs := _rects()
	for i in 3:
		var r: Rect2i = rs[i]
		if p.x >= r.position.x - GAP and p.x < r.end.x + GAP:
			return Places.SLOTS[i]
	return ""

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_held = _at(e.position)
		else:
			var s := _at(e.position)
			if s != "" and s == _held:
				tap(s)
			_held = ""
		queue_redraw()
		accept_event()

## Tap a slot (also the test hook).
func tap(slot: String) -> void:
	if Places.is_dark(port, slot):
		note = Places.dark_note(port, slot)
		_note_t = 2.5
		queue_redraw()
		return
	if slot != current:
		picked.emit(slot)
