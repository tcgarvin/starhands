extends Node2D

# Placeholder scene: a starfield and a pixel label, to prove the pixel-perfect
# pipeline works on simulator and device.

const STAR_COUNT := 60
var _stars: Array[Vector3] = []  # x, y, speed

func _ready() -> void:
	var size := get_viewport_rect().size
	for i in STAR_COUNT:
		_stars.append(Vector3(randf() * size.x, randf() * size.y, randf_range(4.0, 20.0)))

func _process(delta: float) -> void:
	var size := get_viewport_rect().size
	for i in _stars.size():
		var s := _stars[i]
		s.y += s.z * delta
		if s.y > size.y:
			s = Vector3(randf() * size.x, 0.0, s.z)
		_stars[i] = s
	queue_redraw()

func _draw() -> void:
	for s in _stars:
		var c := Color(1, 1, 1, clampf(s.z / 20.0, 0.3, 1.0))
		draw_rect(Rect2(floorf(s.x), floorf(s.y), 1, 1), c)
