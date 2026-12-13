class_name UiTheme
extends RefCounted
## Builds the app-wide Theme: pixel font, palette colours, flat pixel boxes.

static var _theme: Theme

static func get_theme() -> Theme:
	if _theme == null:
		_theme = _build()
	return _theme

static func box(fill: Color, border: Color, pad := 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(1)
	s.set_content_margin_all(pad)
	s.anti_aliasing = false
	return s

static func _build() -> Theme:
	var t := Theme.new()
	t.default_font = PixelFont.get_font()
	t.default_font_size = PixelFont.SIZE
	t.set_color("font_color", "Label", Pal.PALE)
	t.set_constant("line_spacing", "Label", 1)
	t.set_color("font_color", "LineEdit", Pal.BONE)
	t.set_color("caret_color", "LineEdit", Pal.GOLD)
	t.set_color("font_placeholder_color", "LineEdit", Pal.STEEL)
	t.set_color("selection_color", "LineEdit", Pal.PETROL)
	t.set_stylebox("normal", "LineEdit", box(Pal.NIGHT, Pal.STEEL))
	t.set_stylebox("focus", "LineEdit", box(Pal.NIGHT, Pal.GOLD))
	t.set_stylebox("panel", "PanelContainer", box(Pal.NIGHT, Pal.SLATE))
	return t
