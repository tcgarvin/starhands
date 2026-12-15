class_name ChartSheet
extends Sheet
## The chart: the four ports at their map positions and the five lanes
## between them (World.PORTS, World.LANES), the sky landmarks faint at their
## map spots (so the sky and the chart teach each other), every ship in
## transit as a moving dot (World.ship_at), you marked in gold, and below the
## map who's underway and who's at the dock.
##
## Orientation: the trunk runs down the page, Brassmoor at the top and
## Kettle Reach below it; sunward (map -y) is to the right, so Sunstead sits
## right of the trunk and Cinder Cut left.
##
## Tap a port for what you can do about it (PortSheet): from a dock, teleport
## there for Game.TELEPORT_FARE.

func _init() -> void:
	title = "CHART"

func build_body(a: Rect2) -> void:
	var c := ChartView.new()
	c.position = a.position
	c.size = a.size
	c.port_tapped.connect(open_port)
	add_child(c)

## The options for one port, over the chart.
func open_port(port: String) -> Sheet:
	return Sheet.open_on(self, PortSheet.new(port))

class ChartView extends Control:
	signal port_tapped(port: String)

	const TAP_R := 16   # generous: a fingertip on a 7 px ring
	var _stars: Array = []
	var _s := 14.0           # pixels per map unit
	var _o := Vector2.ZERO   # page position of map (0, 0)
	var _map_h := 0.0

	const PORT_STYLE := {
		"HUB": {"r": 10, "ring": "BRASS", "core": "RUST"},
		"FRONTIER": {"r": 7, "ring": "SEAFOAM", "core": "OXIDE"},
		"FARM": {"r": 7, "ring": "LEAF", "core": "PINE"},
		"MINE": {"r": 7, "ring": "ROSE", "core": "MAHOGANY"},
	}

	func _ready() -> void:
		# the map takes the top of the page; the lists below it
		var span := Vector2(12.0, 10.0)   # map y -6..6 across, x 0..10 down
		_s = floorf(minf((size.x - 40.0) / span.x, (size.y * 0.6 - 44.0) / span.y))
		_o = Vector2(roundf(size.x / 2.0), 22.0)
		_map_h = _o.y + span.y * _s + 24.0
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		for i in int(size.x * _map_h / 120):
			_stars.append([Vector2(rng.randi_range(0, int(size.x) - 1), rng.randi_range(0, int(_map_h) - 1)), rng.randf() < 0.2])

	func _process(_d: float) -> void:
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
			var best := ""
			var bd := float(TAP_R)
			for port in World.PORTS:
				var d := page(World.port_at(port)).distance_to(e.position)
				if d <= bd:
					best = port
					bd = d
			if best != "":
				port_tapped.emit(best)
				accept_event()

	## Page position of a map position.
	func page(m: Vector2) -> Vector2:
		return (_o + Vector2(-m.y, m.x) * _s).round()

	func _draw() -> void:
		var w := size.x
		var f := PixelFont.get_font()
		draw_rect(Rect2(Vector2.ZERO, size), Pal.VOID)
		for s in _stars:
			draw_rect(Rect2(s[0], Vector2.ONE), Pal.STEEL if not s[1] else Pal.MIST)
		draw_rect(Rect2(0, _map_h, w, 1), Pal.DUSK)
		var t := Game.now()
		var loc := Game.location()
		_landmarks()
		# the lanes: dotted lines of beacons
		for l in World.LANES:
			var a := page(World.port_at(l[0]))
			var b := page(World.port_at(l[1]))
			var n := int(a.distance_to(b) / 4.0)
			for i in range(3, n - 2):
				draw_rect(Rect2(a.lerp(b, float(i) / n).round(), Vector2.ONE), Pal.SLATE)
		# ships in flight: a dot on the lane; yours gold
		var moving := []
		for id in World.SHIPS:
			var s := World.ship_at(id, t)
			if s.state != "transit":
				continue
			moving.append([s.arrive - t, id, s])
			var p := page(World.port_at(s.from)).lerp(page(World.port_at(s.to)), s.progress).round()
			var mine: bool = loc.kind == "ship" and loc.ship == id
			var col := Pal.GOLD if mine else Pal.CYAN
			draw_rect(Rect2(p - Vector2(1, 1), Vector2(4, 4)), Pal.VOID)
			draw_rect(Rect2(p, Vector2(2, 2)), col)
			if mine:
				draw_string(f, p + Vector2(4, -2 + PixelFont.ASCENT - 4), "YOU", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)
		for port in World.PORTS:
			_port(f, port, t, loc)
		_lists(f, t, loc, moving)

	## The landmarks, faint, at their map spots; ones off the map sit at its
	## edge, on the line from the middle of the map towards them.
	func _landmarks() -> void:
		var mid := page(Vector2(5, 0))
		var box := Rect2(Vector2(8, 4), Vector2(size.x - 16, _map_h - 10))
		for id in Landmarks.ORDER:
			var tex := _mark(id)
			if tex == null:
				continue
			var p := page(Landmarks.LANDMARKS[id].at)
			if not box.has_point(p):
				var d := p - mid
				var k := 1.0
				if d.x != 0.0:
					k = minf(k, absf(((box.end.x if d.x > 0 else box.position.x) - mid.x) / d.x))
				if d.y != 0.0:
					k = minf(k, absf(((box.end.y if d.y > 0 else box.position.y) - mid.y) / d.y))
				p = mid + d * k
			draw_texture(tex, (p - tex.get_size() / 2.0).round())

	var _marks := {}
	func _mark(id: String) -> Texture2D:
		if not _marks.has(id):
			var path := "res://art/space/sky_chart_%s.png" % id
			_marks[id] = load(path) if ResourceLoader.exists(path) else null
		return _marks[id]

	## A port: pixel rings in its kind's colours, its name under it (gold if
	## you're there) and how many ships are at its dock.
	func _port(f: Font, port: String, t: int, loc: Dictionary) -> void:
		var c := page(World.port_at(port))
		var st: Dictionary = PORT_STYLE.get(World.PORTS[port].kind, PORT_STYLE.FRONTIER)
		var r: int = st.r
		var ring := Pal.named(st.ring)
		var core := Pal.named(st.core)
		for k in range(-r, r + 1):
			for j in range(-r, r + 1):
				var d := sqrt(k * k + j * j)
				if d <= r and d > r - 2:
					draw_rect(Rect2(c.x + k, c.y + j, 1, 1), ring)
				elif d <= r - 4:
					draw_rect(Rect2(c.x + k, c.y + j, 1, 1), core)
		var here: bool = loc.kind == "port" and loc.port == port
		var name := World.port_name(port).to_upper()
		var hf := HeadingFont.get_font()
		var nw := hf.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x
		var nx := clampf(c.x - nw / 2.0, 2.0, size.x - nw - 2.0)
		var ny := c.y + r + 3
		if port == "brassmoor":
			ny = c.y - r - 3 - HeadingFont.H     # the top of the trunk: name above
		draw_string(hf, Vector2(roundf(nx), ny + HeadingFont.ASCENT), name, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.GOLD if here else Pal.MIST)
		if here:
			draw_string(f, Vector2(roundf(nx + nw + 3), ny + 1 + PixelFont.ASCENT), "YOU", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)

	## Under the map: ships underway (soonest in first) and who's at each dock.
	func _lists(f: Font, t: int, loc: Dictionary, moving: Array) -> void:
		var w := size.x
		var y := _map_h + 4
		moving.sort()
		_head(f, "UNDERWAY", y)
		y += 11
		for m in moving:
			if y > size.y - 50:
				break
			var id: String = m[1]
			var s: Dictionary = m[2]
			var mine: bool = loc.kind == "ship" and loc.ship == id
			var col := Pal.GOLD if mine else Pal.PALE
			draw_string(f, Vector2(4, y + PixelFont.ASCENT), World.SHIPS[id].name, HORIZONTAL_ALIGNMENT_LEFT, 92, PixelFont.SIZE, col)
			draw_string(f, Vector2(98, y + PixelFont.ASCENT), "> " + World.port_name(s.to), HORIZONTAL_ALIGNMENT_LEFT, w - 140, PixelFont.SIZE, Pal.CYAN if not mine else Pal.GOLD)
			var eta := Fmt.dur(int(m[0]))
			var ew := f.get_string_size(eta, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
			draw_string(f, Vector2(w - 3 - ew, y + PixelFont.ASCENT), eta, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.HAZE)
			y += 10
		y += 3
		_head(f, "AT THE DOCK", y)
		y += 11
		for port in World.PORTS:
			if y > size.y - 10:
				break
			var names := World.ships_at_port(port, t).map(func(d): return World.SHIPS[d].name)
			var two := CommsSheet._split(", ".join(names) if not names.is_empty() else "none", int(w - 74))
			draw_string(f, Vector2(4, y + PixelFont.ASCENT), World.port_name(port), HORIZONTAL_ALIGNMENT_LEFT, 66, PixelFont.SIZE, Pal.MIST)
			for i in 2:
				if two[i] != "":
					draw_string(f, Vector2(72, y + PixelFont.ASCENT), two[i], HORIZONTAL_ALIGNMENT_LEFT, w - 74, PixelFont.SIZE, Pal.HAZE)
					y += 10
			if two[0] == "":
				y += 10

	func _head(f: Font, text: String, y: float) -> void:
		draw_string(f, Vector2(4, y + PixelFont.ASCENT), text, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)
		var tw := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		for x in range(int(tw) + 8, int(size.x) - 4, 2):
			draw_rect(Rect2(x, y + 3, 1, 1), Pal.DUSK)
