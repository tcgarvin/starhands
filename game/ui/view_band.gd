class_name ViewBand
extends HBoxContainer
## NAV · SHIP · DECK: the one-line band under the picture aboard
## (docs: ship views). No pinch to zoom; this is the only way between views.

signal picked(view: String)

const H := 14
const VIEWS := ["nav", "ship", "deck"]

var current := "deck"
var _buttons := {}

func _init() -> void:
	custom_minimum_size = Vector2(0, H)
	add_theme_constant_override("separation", 2)
	for v in VIEWS:
		var b := PixelButton.new(v.to_upper(), "ghost")
		b.custom_minimum_size = Vector2(0, H)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): pick(v))
		add_child(b)
		_buttons[v] = b
	_paint()

func pick(v: String) -> void:
	current = v
	_paint()
	picked.emit(v)

func _paint() -> void:
	for v in _buttons:
		_buttons[v].variant = "primary" if v == current else "ghost"
