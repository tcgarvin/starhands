class_name Screen
extends Control
## Base for full-screen screens. Build UI in build(); it runs once the
## screen is in the tree, so size and autoloads are available.

var params := {}

func _ready() -> void:
	build()

func build() -> void:
	pass

## A vertical stack filling the screen with a margin, for simple layouts.
func column(margin := 6, gap := 4) -> VBoxContainer:
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, margin)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	m.add_child(v)
	return v

func label(text: String, color := Pal.PALE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func spacer() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c

## The briefing's line on how rested you are (it sets the shift's bonus).
func rested_line(r: float) -> Array:
	return ["You're %s.%s" % [Fmt.rested_word(r), "" if r >= 0.99 else " Less rested bonus this shift."], Pal.HAZE]
