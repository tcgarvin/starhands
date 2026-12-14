class_name ChartSheet
extends Sheet
## The chart: both ports and the lane between them, the sky landmarks
## faint at their map spots, every ship in transit
## as a moving dot (World.ship_at), ships at the dock listed by each port,
## and you marked in gold.

func _init() -> void:
	title = "CHART"

func build_body(a: Rect2) -> void:
	var c := ChartView.new()
	c.position = a.position
	c.size = a.size
	add_child(c)

class ChartView extends Control:
	var _stars: Array = []

	func _ready() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		for i in int(size.x * size.y / 120):
			_stars.append([Vector2(rng.randi_range(0, int(size.x) - 1), rng.randi_range(0, int(size.y) - 1)), rng.randf() < 0.2])

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var f := PixelFont.get_font()
		draw_rect(Rect2(Vector2.ZERO, size), Pal.VOID)
		for s in _stars:
			draw_rect(Rect2(s[0], Vector2.ONE), Pal.STEEL if not s[1] else Pal.MIST)
		var t := Game.now()
		var loc := Game.location()
		var ports := {"brassmoor": Vector2(46, 40), "kettle": Vector2(46, int(h) - 40)}
		_landmarks(ports.brassmoor, (ports.kettle.y - ports.brassmoor.y) / 10.0)
		var a: Vector2 = ports.brassmoor
		var b: Vector2 = ports.kettle
		# the lane: a dotted line of beacons
		for y in range(int(a.y) + 16, int(b.y) - 12, 4):
			draw_rect(Rect2(a.x, y, 1, 1), Pal.SLATE)
		# ships in transit: a dot on the lane, a leader out to its name on the
		# right; names stack so they never overlap
		var moving := []
		for id in World.SHIPS:
			var s := World.ship_at(id, t)
			if s.state == "transit":
				moving.append([ports.get(s.from, a).lerp(ports.get(s.to, b), s.progress).round(), id, s])
		moving.sort_custom(func(x, y): return x[0].y < y[0].y)
		# label rows: as near each dot as they can be, 10 px apart, inside the lane
		var ys := []
		var lo := a.y + 26
		var hi := b.y - 22
		for m in moving:
			ys.append(maxf(m[0].y - 4, lo if ys.is_empty() else ys[-1] + 10))
		for i in range(ys.size() - 1, -1, -1):
			ys[i] = minf(ys[i], hi if i == ys.size() - 1 else ys[i + 1] - 10)
		var mi := 0
		for m in moving:
			var p: Vector2 = m[0]
			var id: String = m[1]
			var s: Dictionary = m[2]
			var mine: bool = loc.kind == "ship" and loc.ship == id
			var col := Pal.GOLD if mine else (Pal.CYAN if s.to == "kettle" else Pal.BRASS)
			draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 3)), Pal.VOID)
			draw_rect(Rect2(p, Vector2.ONE), col)
			draw_rect(Rect2(p + Vector2(0, -1 if s.to == "brassmoor" else 1), Vector2.ONE), col)
			var ly: float = ys[mi]
			mi += 1
			var lx := 72
			for x in range(int(p.x) + 3, lx - 2, 2):
				draw_rect(Rect2(x, int(p.y), 1, 1), Pal.SLATE)
			for yy in range(int(minf(p.y, ly + 4)), int(maxf(p.y, ly + 4)) + 1):
				draw_rect(Rect2(lx - 3, yy, 1, 1), Pal.SLATE)
			draw_string(f, Vector2(lx, ly + PixelFont.ASCENT), World.SHIPS[id].name, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD if mine else Pal.PALE)
			var eta := Fmt.dur(s.arrive - t)
			var ew := f.get_string_size(eta, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
			draw_string(f, Vector2(w - 2 - ew, ly + PixelFont.ASCENT), eta, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, col)
		for port in ports:
			_port(f, port, ports[port], t, loc)

	## The sky landmarks, faint, at their map spots (Landmarks), so the sky and the
	## chart teach each other. The chart runs the trunk down the page: map +x
	## is down, sunward (map -y) is right. Ones off the page sit at its edge,
	## on the line from the middle of the trunk towards them.
	func _landmarks(origin: Vector2, s: float) -> void:
		var mid := origin + Vector2(0, 5.0 * s)
		var box := Rect2(Vector2(8, 8), size - Vector2(16, 16))
		for id in Landmarks.ORDER:
			var tex := _mark(id)
			if tex == null:
				continue
			var m: Vector2 = Landmarks.LANDMARKS[id].at
			var p := origin + Vector2(-m.y, m.x) * s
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

	func _port(f: Font, port: String, c: Vector2, t: int, loc: Dictionary) -> void:
		var hub := port == "brassmoor"
		# a ring station or a small station: concentric pixel rings
		var r := 12 if hub else 8
		for k in range(-r, r + 1):
			for j in range(-r, r + 1):
				var d := sqrt(k * k + j * j)
				if d <= r and d > r - 2:
					draw_rect(Rect2(c.x + k, c.y + j, 1, 1), Pal.BRASS if hub else Pal.SEAFOAM)
				elif d <= r - 5:
					draw_rect(Rect2(c.x + k, c.y + j, 1, 1), Pal.RUST if hub else Pal.OXIDE)
		var here: bool = loc.kind == "port" and loc.port == port
		var name := World.port_name(port).to_upper()
		var hf := HeadingFont.get_font()
		var nx := c.x + r + 6
		var ny := c.y - r if hub else c.y - 4
		if not hub:
			ny = c.y - r - 2
		draw_string(hf, Vector2(nx, ny + HeadingFont.ASCENT), name, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.GOLD if here else Pal.MIST)
		var nw := hf.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x
		if here:
			draw_string(f, Vector2(nx + nw + 4, ny + 1 + PixelFont.ASCENT), "YOU", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)
		var docked := World.ships_at_port(port, t)
		var names := docked.map(func(d): return World.SHIPS[d].name)
		var two := CommsSheet._split("At dock: " + (", ".join(names) if not names.is_empty() else "none"), int(size.x - nx - 2))
		for i in 2:
			draw_string(f, Vector2(nx, ny + 12 + i * 10 + PixelFont.ASCENT), two[i], HORIZONTAL_ALIGNMENT_LEFT, size.x - nx - 2, PixelFont.SIZE, Pal.HAZE)
