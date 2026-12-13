class_name Specks
extends Control
## Crowd specks (docs/location-screens.md): people in big views drawn as
## 3x6 figures from their look's skin, hair, outfit and trouser colours,
## with a two-frame walk. Not meant to be identifiable; your own speck
## carries a gold pip overhead. They stroll along the painting's lanes
## ([x0, x1, y] in painting pixels), stopping now and then.
## Lives inside a RoomView, which says where the painting sits.

const W := 3
const H := 6
const ANCHOR := Vector2i(1, 5)   # feet: bottom middle

var room: RoomView
var _people: Array = []          # {cols, lane, x, dir, speed, walk, pause, me}
var _t := 0.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## looks: [player look (with me_first), others...]; lanes from the painting's notes.
func setup(looks: Array, lanes: Array, seed: int, me_first := false) -> void:
	_people.clear()
	if lanes.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in looks.size():
		var lane: Array = lanes[i % lanes.size()]
		var x0 := float(lane[0])
		var x1 := float(lane[1])
		_people.append({"cols": colours(looks[i]), "lane": lane, "x": rng.randf_range(x0, x1),
			"dir": 1 if rng.randf() < 0.5 else -1, "speed": rng.randf_range(5.0, 11.0),
			"walk": rng.randf() < 0.7, "pause": rng.randf_range(1.0, 6.0), "me": me_first and i == 0})
	queue_redraw()

## How many specks the lanes hold: one per 10 px of lane.
static func capacity(lanes: Array) -> int:
	var n := 0
	for l in lanes:
		n += maxi(1, (int(l[1]) - int(l[0])) / 10)
	return n

## [hair or hat, skin, outfit, outfit shade, trousers] from a look.
static func colours(look: Dictionary) -> Array:
	var d := Crew.data()
	var l := Crew.normalize(look)
	var top: String = d.hairs[int(l.hair) % d.hairs.size()][2]
	var hi: int = d.hat_order.find(l.hat)
	if hi > 0 and l.hat != "goggles" and l.hat != "headset":
		top = d.hats_ramp[hi][2]
	if l.style == "bald" and hi <= 0:
		top = d.skins[int(l.skin) % d.skins.size()][2]
	var torso: Array = d.colours[int(l.colour) % d.colours.size()]
	var legs: Array = d.trousers[int(l.trousers) % d.trousers.size()]
	if l.outfit == "overalls" or l.outfit == "jumpsuit":
		legs = torso
	return [Pal.named(top), Pal.named(d.skins[int(l.skin) % d.skins.size()][3]),
		Pal.named(torso[3]), Pal.named(torso[2]), Pal.named(legs[2])]

func _process(d: float) -> void:
	_t += d
	for p in _people:
		if p.walk:
			p.x += p.dir * p.speed * d
			var lane: Array = p.lane
			if p.x < float(lane[0]) or p.x > float(lane[1]):
				p.x = clampf(p.x, float(lane[0]), float(lane[1]))
				p.dir = -p.dir
		p.pause -= d
		if p.pause <= 0.0:
			p.walk = not p.walk if randf() < 0.6 else p.walk
			if randf() < 0.3:
				p.dir = -p.dir
			p.pause = randf_range(1.5, 6.0)
	queue_redraw()

func _draw() -> void:
	if room == null:
		return
	var o := room.origin()
	var step := int(_t / 0.22) % 2
	for p in _people:
		var lane: Array = p.lane
		var at := o + Vector2i(roundi(p.x), int(lane[2])) - ANCHOR
		_speck(at, p.cols, step if p.walk else 0, p.me)

func _speck(at: Vector2i, c: Array, frame: int, me: bool) -> void:
	var x := at.x
	var y := at.y
	# a floor shadow, then head, body, legs
	_px(x - 1, y + 6, 5, 1, Pal.VOID)
	_px(x + 1, y, 1, 1, c[0])
	_px(x + 1, y + 1, 1, 1, c[1])
	_px(x, y + 2, 3, 1, c[2])
	_px(x + 1, y + 3, 1, 1, c[3])
	_px(x, y + 3, 1, 1, c[1])
	_px(x + 2, y + 3, 1, 1, c[1])
	if frame == 0:
		_px(x, y + 4, 1, 2, c[4])
		_px(x + 2, y + 4, 1, 2, c[4])
	else:
		_px(x + 1, y + 4, 1, 2, c[4])
	if me:
		_px(x + 1, y - 3, 1, 1, Pal.GOLD)
		_px(x, y - 4, 3, 1, Pal.GOLD)

func _px(x: int, y: int, w: int, h: int, col: Color) -> void:
	draw_rect(Rect2(x, y, w, h), col)
