class_name ViewBand
extends HBoxContainer
## DECK · SHIP · CONN (Tim, 19 Dec: nav renamed conn, deck first): the one-line band under the picture aboard
## (docs: ship views). No pinch to zoom; this is the only way between views.

signal picked(view: String)

const H := 14
const VIEWS := ["deck", "ship", "nav"]
## What each view is called on screen: "nav" is the conn (Tim, 19 Dec).
const LABELS := {"deck": "DECK", "ship": "SHIP", "nav": "CONN"}

var current := "deck"
var _buttons := {}

func _init() -> void:
	custom_minimum_size = Vector2(0, H)
	add_theme_constant_override("separation", 2)
	for v in VIEWS:
		var b := PixelButton.new(LABELS[v], "ghost")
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
