class_name PixelBar
extends Control
## A meter that fills in whole pixels. Optional notches every N pixels.

@export var value := 0.0:
	set(v):
		value = clampf(v, 0.0, 1.0)
		queue_redraw()
@export var fill_color := Pal.PETROL
@export var light_color := Pal.CYAN
@export var notch_every := 0

func _init(fill := Pal.PETROL, light := Pal.CYAN) -> void:
	fill_color = fill
	light_color = light
	custom_minimum_size = Vector2(0, 5)

func _draw() -> void:
	var w := int(size.x)
	var h := int(size.y)
	draw_rect(Rect2(0, 0, w, h), Pal.VOID)
	draw_rect(Rect2(0, 0, w, 1), Pal.DUSK)
	draw_rect(Rect2(0, h - 1, w, 1), Pal.DUSK)
	var inner := w - 2
	var filled := floori(inner * value)
	if filled > 0:
		draw_rect(Rect2(1, 1, filled, h - 2), fill_color)
		draw_rect(Rect2(1, 1, filled, 1), light_color)
	if notch_every > 0:
		var x := notch_every
		while x < inner:
			draw_rect(Rect2(1 + x, 1, 1, h - 2), Pal.VOID)
			x += notch_every
