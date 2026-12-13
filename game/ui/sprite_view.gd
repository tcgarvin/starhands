class_name SpriteView
extends Control
## Shows a crew member (Crew, art direction v3) at a whole-number scale,
## blinking now and then and breathing. action: "idle", "walk" (four-frame
## cycle) or "work" (reaches to a panel and presses, every few seconds).
## facing: 1 faces right, -1 faces left (mirrored).

var look := {}
var scale_i := 1
var facing := 1:
	set(v):
		facing = v
		queue_redraw()
var action := "idle"
## In an unlit room: every material a step down (the eyes keep their whites).
var dim := false:
	set(v):
		if v != dim:
			dim = v
			queue_redraw()
## Stand on a little illustrated deck plate (the sign-on portrait).
var deck := false:
	set(v):
		deck = v
		custom_minimum_size = Vector2(Crew.W * scale_i + (8 if v else 0), Crew.H * scale_i + (5 if v else 0))
var _t := 0.0
var _blink := false
var _next := 2.5
var _cycle := 0.0
var _frame := "idle"

func _init(l := {}, s := 1) -> void:
	look = l
	scale_i = s
	custom_minimum_size = Vector2(Crew.W * s, Crew.H * s)
	_next = randf_range(1.5, 4.0)
	_cycle = randf_range(0.0, 6.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(d: float) -> void:
	_t += d
	_cycle += d
	if not _blink and _t > _next:
		_blink = true
		_t = 0.0
		queue_redraw()
	elif _blink and _t > 0.12:
		_blink = false
		_t = 0.0
		_next = randf_range(2.0, 5.0)
		queue_redraw()
	var f := _pick()
	if f != _frame:
		_frame = f
		queue_redraw()

func _pick() -> String:
	match action:
		"walk":
			return "walk%d" % (int(_cycle / 0.11) % 4)
		"work":
			# hold the reach, press twice, rest
			var t := fmod(_cycle, 5.0)
			if t < 1.4:
				return "press" if fmod(t, 0.7) < 0.25 else "reach"
			return "breathe" if fmod(t, 2.4) < 1.2 else "idle"
		_:
			return "breathe" if fmod(_cycle, 2.4) < 1.2 else "idle"

func _draw() -> void:
	var tex := Crew.texture(look, _frame, _blink and not _frame.begins_with("walk"), dim)
	var w := Crew.W * scale_i
	var h := Crew.H * scale_i
	var o := Vector2(floori((size.x - w) / 2.0), floori(size.y - h))
	if deck:
		# a round deck plate: lit rim, top face, front edge, contact shadow
		o.y -= 5
		var cx := floori(size.x / 2.0)
		var y := int(o.y + h - 1)
		draw_rect(Rect2(cx - 18, y - 1, 36, 3), Pal.SLATE)
		draw_rect(Rect2(cx - 20, y, 40, 2), Pal.SLATE)
		draw_rect(Rect2(cx - 16, y - 2, 32, 1), Pal.STEEL)
		draw_rect(Rect2(cx - 18, y - 1, 2, 1), Pal.STEEL)
		draw_rect(Rect2(cx - 10, y - 1, 20, 2), Pal.DUSK)
		draw_rect(Rect2(cx - 20, y + 2, 40, 2), Pal.DUSK)
		draw_rect(Rect2(cx - 18, y + 4, 36, 1), Pal.NIGHT)
		for i in 4:
			draw_rect(Rect2(cx - 15 + i * 10, y + 2, 1, 1), Pal.HAZE)
	if facing < 0:
		draw_set_transform(Vector2(o.x * 2 + w, 0), 0.0, Vector2(-1, 1))
	draw_texture_rect(tex, Rect2(o, Vector2(w, h)), false)
	draw_set_transform(Vector2.ZERO)
