class_name SpriteView
extends Control
## Shows a microsprite at a whole-number scale, blinking now and then.

var look := {}
var scale_i := 1
var _t := 0.0
var _blink := false
var _next := 2.5

func _init(l := {}, s := 1) -> void:
	look = l
	scale_i = s
	custom_minimum_size = Vector2(Microsprite.W * s, Microsprite.H * s)
	_next = randf_range(1.5, 4.0)

func _process(d: float) -> void:
	_t += d
	if not _blink and _t > _next:
		_blink = true
		_t = 0.0
		queue_redraw()
	elif _blink and _t > 0.12:
		_blink = false
		_t = 0.0
		_next = randf_range(2.0, 5.0)
		queue_redraw()

func _draw() -> void:
	var tex := Microsprite.texture(look, 1 if _blink else 0)
	var w := Microsprite.W * scale_i
	var h := Microsprite.H * scale_i
	var o := Vector2(floori((size.x - w) / 2.0), floori(size.y - h))
	draw_texture_rect(tex, Rect2(o, Vector2(w, h)), false)
