class_name PixelButton
extends Control
## A pixel button drawn from palette rects. Presses on release inside,
## sinks 1px while held. Variants: "primary" (amber), "plain", "ghost".

signal pressed

@export var text := "":
	set(v):
		text = v
		queue_redraw()
@export var variant := "plain":
	set(v):
		variant = v
		queue_redraw()
@export var disabled := false:
	set(v):
		disabled = v
		queue_redraw()

var _held := false

func _init(t := "", v := "plain") -> void:
	text = t
	variant = v
	custom_minimum_size = Vector2(0, 13)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE

func _colors() -> Array:
	if disabled:
		return [Pal.NIGHT, Pal.DUSK, Pal.STEEL, Pal.NIGHT]
	match variant:
		"primary":
			return [Pal.BRASS, Pal.GOLD, Pal.UMBER, Pal.RUST] if not _held else [Pal.COPPER, Pal.BRASS, Pal.UMBER, Pal.RUST]
		"ghost":
			return [Pal.VOID, Pal.STEEL, Pal.MIST, Pal.VOID] if not _held else [Pal.NIGHT, Pal.HAZE, Pal.PALE, Pal.VOID]
		_:
			return [Pal.SLATE, Pal.HAZE, Pal.BONE, Pal.DUSK] if not _held else [Pal.DUSK, Pal.STEEL, Pal.PALE, Pal.NIGHT]

func _draw() -> void:
	var c := _colors()   # fill, top-light, text, shadow
	var w := int(size.x)
	var h := int(size.y)
	# v3 depth: a 2px underside that collapses to 1px while held
	var sink := 1 if _held else 0
	_rect(1, h - 2 + sink, w - 2, 2 - sink, c[3])
	_rect(2, h - 1, w - 4, 1, c[3])
	var bh := h - 2
	# body with clipped corners
	_rect(1, sink, w - 2, bh, c[0])
	_rect(0, sink + 1, w, bh - 2, c[0])
	# top light edge
	_rect(1, sink, w - 2, 1, c[1])
	var font := PixelFont.get_font()
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
	var tx := floori((w - tw) / 2.0)
	var ty := sink + floori((bh - PixelFont.ASCENT) / 2.0) + PixelFont.ASCENT
	draw_string(font, Vector2(tx, ty), text, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, c[2])

func _rect(x: int, y: int, w: int, h: int, col: Color) -> void:
	if w > 0 and h > 0:
		draw_rect(Rect2(x, y, w, h), col)

func _gui_input(e: InputEvent) -> void:
	if disabled:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_held = true
		else:
			var fire := _held and Rect2(Vector2.ZERO, size).has_point(e.position)
			_held = false
			if fire:
				pressed.emit()
		queue_redraw()
		accept_event()
	elif e is InputEventMouseMotion and _held:
		if not Rect2(Vector2.ZERO, size).has_point(e.position):
			_held = false
			queue_redraw()

## Test hook: press as if tapped.
func tap() -> void:
	if not disabled:
		pressed.emit()
