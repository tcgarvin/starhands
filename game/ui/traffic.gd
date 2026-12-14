class_name Traffic
extends Control
## Real ships seen through a painting's windows (docs/animation.md): the
## port's actual departures and arrivals, sampled by World.sightings_port so
## everyone at the port sees the same ship. A ship crosses the window behind
## anything in it that isn't open space: the painting's notes say which
## colours are sky ("windows": [{"rect": [x, y, w, h], "sky": ["VOID"]}]),
## and every other pixel of the window is laid back over the ship.
## Lives inside a RoomView, which says where the painting sits.

var room: RoomView
var port := ""
var _wins: Array = []        # {rect: Rect2i, over: Texture2D}
var _clock := 0.0
var _seen: Array = []
var _next := 0.0
var _tex := {}

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func setup(r: RoomView, port_id: String, painting: Texture2D, windows: Array) -> void:
	room = r
	port = port_id
	var img := painting.get_image()
	for w in windows:
		var rc: Array = w.rect
		var rect := Rect2i(int(rc[0]), int(rc[1]), int(rc[2]), int(rc[3]))
		var sky := {}
		for n in w.get("sky", ["VOID"]):
			sky[Pal.named(str(n)).to_html(false)] = true
		var over := Image.create(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
		for y in rect.size.y:
			for x in rect.size.x:
				var c := img.get_pixel(rect.position.x + x, rect.position.y + y)
				if not sky.has(c.to_html(false)):
					over.set_pixel(x, y, c)
		_wins.append({"rect": rect, "over": ImageTexture.create_from_image(over)})
	_clock = float(Game.now())

func _sprite(id: String, flip: bool) -> Texture2D:
	var k := "%s:%s" % [id, flip]
	if not _tex.has(k):
		var hull := World.hull_art(id)
		var t: Texture2D = null
		for n in ["far", "nav"]:
			var p := "res://art/ships/%s/%s.png" % [hull, n]
			if ResourceLoader.exists(p):
				t = load(p)
				break
		if t and flip:
			var im := t.get_image()
			im.flip_x()
			t = ImageTexture.create_from_image(im)
		_tex[k] = t
	return _tex[k]

func _process(d: float) -> void:
	var g := float(Game.now())
	# follow the galaxy clock smoothly (a movie run keeps its own time)
	var movie := Engine.get_write_movie_path() != ""
	_clock = g if absf(_clock - g) > 1.5 and not movie else _clock + d
	_next -= d
	if _next <= 0.0:
		_next = 1.0
		_seen = World.sightings_port(port, int(_clock))
	if not _seen.is_empty() or _was_drawing:
		queue_redraw()

var _was_drawing := false

func _draw() -> void:
	_was_drawing = false
	if room == null or _wins.is_empty():
		return
	var o := room.origin()
	for w in _wins:
		var rect: Rect2i = w.rect
		var any := false
		for s in _seen:
			var u := (_clock - (float(s.mid) - float(s.secs) / 2.0)) / float(s.secs)
			if u < 0.0 or u > 1.0:
				continue
			var t := _sprite(s.ship, int(s.facing) < 0)
			if t == null:
				continue
			var sw := t.get_width()
			var sh := t.get_height()
			var x0 := float(rect.position.x - sw)
			var x1 := float(rect.end.x)
			var x := lerpf(x0, x1, u) if int(s.dir) > 0 else lerpf(x1, x0, u)
			var y := rect.position.y + int(float(s.lane) * maxf(0.0, rect.size.y - sh))
			# clip to the window
			var dst := Rect2i(int(x), y, sw, sh).intersection(rect)
			if dst.size.x <= 0 or dst.size.y <= 0:
				continue
			var src := Rect2i(dst.position - Vector2i(int(x), y), dst.size)
			draw_texture_rect_region(t, Rect2(Vector2(o + dst.position), Vector2(dst.size)), Rect2(src))
			any = true
		if any:
			draw_texture(w.over, Vector2(o + rect.position))
			_was_drawing = true
