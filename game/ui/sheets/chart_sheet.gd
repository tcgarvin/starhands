class_name ChartSheet
extends Sheet
## The chart: the ten ports at their map positions and the lanes between
## them (World.PORTS, World.LANES), the sky landmarks faint at their map
## spots (so the sky and the chart teach each other), every ship in transit
## as a moving mark along her path (World.map_pos), you in gold.
##
## Orientation: the trunk runs down the page, the Orchard at the top past
## Brassmoor, Kettle Reach and the Sound below it; sunward (map -y) is to the
## right. Tim (15 Dec 2026), ten ports: "we need to see some scale on that
## chart". So it's a map at a fixed scale, the same both ways (no squeezing
## it into the phone's width), bigger than the page in both directions: you
## drag it any way you like, held to the map's bounds plus a margin, and it
## opens centred on you; ALL fits the whole network, and tapping again comes
## back to you. Port names sit under their ports, sliding in from the page's
## edge only while the port is still on it; ports off the sides get a little
## arrow at that edge, ports past the top or bottom a named one. Region names sit faint between the ports. Expresses
## are chevrons; tap a ship for her run (an express lights her whole path:
## rings where she docks, diamonds where she passes).
##
## Tap a port for what you can do about it (PortSheet): from a dock, teleport
## there for Game.TELEPORT_FARE.
##
## Mining fields (Tim, 17 Dec 2026: "I don't know where mining occurs on the
## map"): a little drift of rocks at each field's map spot, its name small
## under it, and its spur lanes to the ports nearby. Tap one for what it is
## and, if your ship can mine, SET HER COURSE HERE.
##
## PRICES (Tim, 17 Dec: "no easy way to see how much my cargo will sell for
## at any given port"): a chip beside ALL. The first tap puts under every
## port what your ship's hold would clear there today, less what it cost her
## (the best port gold); each tap after shows one good's buy/sell at every
## port, coloured by stock as on the Goods sheet; past the last good it's off.
## Today's prices: they move before she gets there, and the bottom line says so.
##
## A ship's chart (Tim, 16 Dec: "a chart available from the ship that shows
## the route that the ship is on, if any, or at least its location"): opened
## from the route plate on NAV with `focus` set. It opens centred on her, her
## run lit in gold (an idle route end to end; a single crossing she was sent
## on just that; in port with no course, only where she lies), her mark gold
## even at a dock, and the bottom line about her until you tap another ship.

## Plotting a course (Tim, 17 Dec 2026: multi-leg courses): your ship lying
## in port under your orders, tap any port and its sheet offers SET COURSE
## HERE, with the shortest chain of lanes there plotted on the chart in gold
## (diamonds where she'd pass without docking) and the whole time. CourseSheet's
## CHART opens it with that course plotted.

## The ship this chart is about, or "" for the plain chart.
var focus := ""
## A course being plotted, as ports (both ends), or []; and the ports on it
## where she'd stop (CourseSheet's stops).
var plan: Array = []
var stops: Array = []
var view: ChartView

func _init(ship := "") -> void:
	title = "CHART"
	focus = ship

func build_body(a: Rect2) -> void:
	var c := ChartView.new()
	c.focus = focus
	c.plan = plan
	c.stops = stops
	view = c
	c.position = a.position
	c.size = a.size
	c.port_tapped.connect(open_port)
	add_child(c)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--chart-port="):
			open_port.call_deferred(arg.trim_prefix("--chart-port="))    # dev: a port tapped

## The options for one port, over the chart.
func open_port(port: String) -> Sheet:
	var ps := PortSheet.new(port)
	ps.ship = focus if Game.is_mine(focus) else ""
	var was := view.plan
	var k := ps.course()
	var zoom := []
	if not k.is_empty():
		view.plan = k.path
		# the panel's top, as Sheet places it
		var top := get_viewport_rect().size.y - maxf(4, Safe.insets(self).bottom) - 19 - ps.panel_h - 16
		zoom = view.fit(k.path, top - view.global_position.y)
	ps.closed.connect(func():
		if is_instance_valid(view):
			view.plan = [] if ps.sailed else was
			if not zoom.is_empty():
				view.back(zoom))
	return Sheet.open_on(self, ps)

class ChartView extends Control:
	signal port_tapped(port: String)

	const TAP_R := 16          # generous: a fingertip on a 7 px ring
	const NEAR_S := 14.0       # pixels per map unit, close up, both ways (the map is about 770 x 270 px)
	const INFO_H := 22         # the line for what you tapped, at the bottom
	const MARGIN := 6.0        # how far past the map's bounds you can drag, in pixels
	var _stars: Array = []
	var _s := NEAR_S
	var _o := Vector2.ZERO     # page position of map (0, 0); unrounded while dragging, page() rounds
	var _lo := -23.0           # the map's extent down the page (map x): the Wishbone to the Chimes
	var _hi := 32.0
	var _sun := -10.0          # and across it (map y, sunward to the right): Milkglass and the
	var _dark := 10.0          # Wishbone to the Scree's rocks and the Ember Veil's edge, labels included
	var overview := false
	var picked := ""           # a ship you tapped
	var focus := ""            # the ship this chart is about (ChartSheet.focus)
	var plan: Array = []       # a course being plotted (ChartSheet.plan)
	var stops: Array = []      # and where on it she'd dock (ChartSheet.stops)
	var _press := Vector2.ZERO
	var _drag := false
	var _down := false
	var prices := ""           # "", "hold", or a good: what PRICES shows
	var _pr := {}              # port -> {text, colour}, refreshed now and then
	var _pr_at := -1000000

	const PORT_STYLE := {
		"HUB": {"r": 10, "ring": "BRASS", "core": "RUST"},
		"FRONTIER": {"r": 7, "ring": "SEAFOAM", "core": "OXIDE"},
		"FARM": {"r": 7, "ring": "LEAF", "core": "PINE"},
		"MINE": {"r": 7, "ring": "ROSE", "core": "MAHOGANY"},
		"MOON": {"r": 7, "ring": "SHELL", "core": "CLAY"},
		"GROVE": {"r": 7, "ring": "OLIVE", "core": "BOG"},
		"LINER": {"r": 7, "ring": "PEACH", "core": "CHESTNUT"},
		"SKY": {"r": 7, "ring": "AMETHYST", "core": "INDIGO"},
		"YARD": {"r": 7, "ring": "PINK", "core": "BERRY"},
		"DEEP": {"r": 7, "ring": "SKY", "core": "ABYSS"},
	}

	func _ready() -> void:
		clip_contents = true
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		# stars on the map itself (map units), so they scroll with it; the
		# second half only close up, so the sky's as busy at either zoom
		for i in 1400:
			_stars.append([Vector2(rng.randf_range(_lo - 4.0, _hi + 4.0), rng.randf_range(-14.0, 12.0)), rng.randf() < 0.2, i >= 700])
		var pan := Vector2.ZERO
		for a in OS.get_cmdline_user_args():
			if a == "--chart=all":
				overview = true    # dev: open on the whole map
			if a.begins_with("--chart-prices="):
				prices = a.trim_prefix("--chart-prices=")   # dev: hold, or a good
			if a.begins_with("--chart-pick="):
				picked = a.trim_prefix("--chart-pick=")   # dev: a ship tapped
			if a.begins_with("--chart-pan="):
				# dev: a drag of dx,dy page pixels after opening (clamped as a real one)
				var v := a.trim_prefix("--chart-pan=").split(",")
				if v.size() == 2:
					pan = Vector2(float(v[0]), float(v[1]))
		_layout()
		_centre_on(_you())
		if not plan.is_empty():
			fit(plan, size.y - INFO_H)
		_pan(pan)

	## Show the whole of a path in the top `h` pixels (a sheet may cover the
	## rest), as close as it fits up to the near scale; like ALL, a tap on the
	## chip comes back. Returns what to give back() to undo it.
	func fit(path: Array, h: float) -> Array:
		var was := [overview, _s, _o]
		var lo := World.port_at(path[0])
		var hi := lo
		for p in path:
			lo = lo.min(World.port_at(p))
			hi = hi.max(World.port_at(p))
		overview = true
		_s = clampf(floorf(minf((h - 34.0) / maxf(hi.x - lo.x, 0.1), (size.x - 40.0) / maxf(hi.y - lo.y, 0.1))), 3.0, NEAR_S)
		var m := (lo + hi) / 2.0
		_o = Vector2(size.x / 2.0, h / 2.0) - Vector2(-m.y, m.x) * _s
		return was

	func back(was: Array) -> void:
		overview = was[0]
		_s = was[1]
		_o = was[2]

	## Scale and the left-right placement for the current zoom.
	func _layout() -> void:
		if overview:
			_s = maxf(3.0, floorf(minf((size.y - INFO_H - 16.0) / (_hi - _lo), (size.x - 16.0) / (_dark - _sun))))
			# sunward of the map's middle line (y = -1) to the right of centre
			_o = Vector2(roundf(size.x / 2.0 - 1.0 * _s), roundf(8.0 - _lo * _s))
		else:
			_s = NEAR_S

	## Scroll so a map position is in the middle of the page.
	func _centre_on(m: Vector2) -> void:
		if overview:
			return
		_o = Vector2(size.x / 2.0 + m.y * _s, (size.y - INFO_H) / 2.0 - m.x * _s)
		_clamp()

	## A drag: the map follows your finger, both ways.
	func _pan(d: Vector2) -> void:
		if overview:
			return
		_o += d
		_clamp()

	## Hold the map to its bounds plus MARGIN: no dragging it off into empty
	## sky. A way it's smaller than the page (never, close up) it's centred.
	func _clamp() -> void:
		if overview:
			return
		var view := Vector2(size.x, size.y - INFO_H)
		# page x of map y is _o.x - y * _s, so the dark side (+y) is the left edge
		_o.x = _clamp_axis(_o.x, -_dark * _s, -_sun * _s, view.x)
		_o.y = _clamp_axis(_o.y, _lo * _s, _hi * _s, view.y)

	## One axis: the map spans [a, b] past the origin; keep it covering [0, n].
	func _clamp_axis(o: float, a: float, b: float, n: float) -> float:
		var lo := n - MARGIN - b    # its far end at the page's far edge
		var hi := MARGIN - a        # its near end at the page's near edge
		if lo > hi:
			return (lo + hi) / 2.0
		return clampf(o, lo, hi)

	## Where you are on the map: your port, or your ship along her path; on
	## a ship's chart, where she is.
	func _you() -> Vector2:
		if focus != "" and World.SHIPS.has(focus):
			return World.map_pos(focus, Game.now())
		var loc := Game.location()
		if loc.kind == "ship" and World.SHIPS.has(loc.ship):
			return World.map_pos(loc.ship, Game.now())
		if loc.kind == "port":
			return World.port_at(loc.port)
		return World.port_at("brassmoor")

	func _process(_d: float) -> void:
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_press = e.position
				_down = true
				_drag = false
			else:
				_down = false
				if not _drag:
					_tap(e.position)
				_drag = false
			accept_event()
		elif e is InputEventMouseMotion and _down:
			if _drag or e.position.distance_to(_press) > 4.0:
				_drag = true
				_pan(e.relative)
			accept_event()

	## The corner chip: ALL to see the whole map, YOU to come back.
	func _chip() -> Rect2:
		return Rect2(size.x - 30, 2, 28, 11)

	## PRICES, just left of it.
	func _price_chip() -> Rect2:
		return Rect2(size.x - 72, 2, 40, 11)

	## What PRICES steps through: your hold (when there's cargo aboard your
	## ship), then each good, then off.
	func _modes() -> Array:
		return (["hold"] if not Game.hold_prices(focus if Game.is_mine(focus) else "").is_empty() else []) + Economy.goods()

	func _next_prices() -> void:
		var m := _modes()
		var i := m.find(prices)
		prices = m[0] if prices == "" else (m[i + 1] if i >= 0 and i + 1 < m.size() else "")
		_pr_at = -1000000

	## The figure under each port, worked out at most once a second.
	func _price_tags() -> Dictionary:
		if prices == "":
			return {}
		if Time.get_ticks_msec() - _pr_at < 1000:
			return _pr
		_pr_at = Time.get_ticks_msec()
		_pr = {}
		if prices == "hold":
			var hp := Game.hold_prices(focus if Game.is_mine(focus) else "")
			if hp.is_empty():
				prices = ""
				return _pr
			var best := ""
			for p in hp:
				if best == "" or int(hp[p].net) > int(hp[best].net):
					best = p
			for p in hp:
				var n := int(hp[p].net)
				_pr[p] = {"text": ("+" if n >= 0 else "") + str(n) + ("" if hp[p].all else "*"),
					"colour": Pal.GOLD if p == best else (Pal.GREEN if n >= 0 else Pal.RED)}
			return _pr
		var gi := Economy.goods().find(prices)
		for p in World.PORTS:
			var q: Dictionary = Game.quotes(p)[gi]
			_pr[p] = {"text": "%d/%d" % [int(q.buy), int(q.sell)],
				"colour": Pal.RED if q.word in ["scarce", "short"] else (Pal.GREEN if q.word in ["plenty", "glut"] else Pal.GOLD)}
		return _pr

	func _tap(at: Vector2) -> void:
		if _chip().grow(4).has_point(at):
			overview = not overview
			_layout()
			_centre_on(_you())
			return
		if _price_chip().grow_individual(4, 4, 1, 4).has_point(at):
			_next_prices()
			return
		var best := ""
		var bd := float(TAP_R)
		for port in World.PORTS.keys() + World.FIELDS.keys():
			var d := page(World.port_at(port)).distance_to(at)
			if d <= bd:
				best = port
				bd = d
		var ship := ""
		var t := Game.now()
		for id in World.SHIPS:
			if World.ship_at(id, t).state != "transit" and id != focus:
				continue
			var d := page(World.map_pos(id, t)).distance_to(at)
			if d < bd - 3.0:
				ship = id
				bd = d
		if ship != "":
			picked = "" if picked == ship else ship
		elif best != "":
			port_tapped.emit(best)
		else:
			picked = ""

	## Page position of a map position.
	func page(m: Vector2) -> Vector2:
		return (_o.round() + Vector2(-m.y, m.x) * _s).round()

	func _draw() -> void:
		var f := PixelFont.get_font()
		draw_rect(Rect2(Vector2.ZERO, size), Pal.VOID)
		for st in _stars:
			if st[2] and overview:
				continue
			var p := page(st[0])
			if p.y >= -1 and p.y < size.y and p.x >= 0 and p.x < size.x:
				draw_rect(Rect2(p, Vector2.ONE), Pal.STEEL if not st[1] else Pal.MIST)
		var t := Game.now()
		var loc := Game.location()
		var tags := _price_tags()
		_regions()
		# the lanes: dotted lines of beacons
		for l in World.LANES:
			var a := page(World.port_at(l[0]))
			var b := page(World.port_at(l[1]))
			var n := int(a.distance_to(b) / 4.0)
			for i in range(2, n - 1):
				draw_rect(Rect2(a.lerp(b, float(i) / n).round(), Vector2.ONE), Pal.SLATE)
		# spur lanes out to the mining fields, in the fields' rust
		for fd in World.FIELDS:
			for q in World.spurs(fd):
				var a := page(World.port_at(q))
				var b := page(World.port_at(fd))
				var n := int(a.distance_to(b) / 4.0)
				for i in range(2, n - 1):
					draw_rect(Rect2(a.lerp(b, float(i) / n).round(), Vector2.ONE), Pal.CHESTNUT)
		var run := focus_path()
		if not plan.is_empty():
			run = []    # the course being plotted, in her run's place
			_path_of(plan, Pal.GOLD)
		if not run.is_empty():
			_path_of(run, Pal.GOLD)
		if picked != "" and picked != focus:
			_path_of(World.route_path(picked), Pal.BONE if focus != "" else Pal.GOLD)
		for fd in World.FIELDS:
			_field(fd, loc)
		for port in World.PORTS:
			_port(f, port, loc, tags.get(port, {}))
		if not run.is_empty():
			_passes_of(run, Pal.GOLD)
		if not plan.is_empty():
			_passes_of(plan.filter(func(p): return p == plan[0] or p == plan[-1] or not p in stops), Pal.GOLD)
			for p in plan:
				if p != plan[-1] and not p in stops:
					continue
				var end := page(World.port_at(p))
				var r := 13 if not overview else 8    # gold brackets where she'd dock
				for sx in [-1, 1]:
					for sy in [-1, 1]:
						var corner := end + Vector2(sx * r, sy * r)
						draw_rect(Rect2(corner.x - (3 if sx > 0 else 0), corner.y, 4, 1), Pal.GOLD)
						draw_rect(Rect2(corner.x, corner.y - (3 if sy > 0 else 0), 1, 4), Pal.GOLD)
		if picked != "" and picked != focus:
			_passes_of(World.route_path(picked), Pal.BONE if focus != "" else Pal.GOLD)
		# ships in flight, along their paths; expresses are chevrons, yours gold
		for id in World.SHIPS:
			var s := World.ship_at(id, t)
			var owned: bool = Game.is_mine(id) and id != focus    # your other ships (docs/fleet), plain
			if s.state != "transit":
				if id == focus:
					_docked_mark(f, page(World.port_at(s.at)), loc.kind == "ship" and loc.ship == id)
				elif owned:
					_docked_mark(f, page(World.port_at(s.at)), false, id, Pal.CREAM)
				continue
			var mine: bool = loc.kind == "ship" and loc.ship == id
			var col := Pal.GOLD if mine or id == focus else (Pal.CREAM if owned else Pal.BONE if id == picked else Pal.CYAN)
			var pt := World.path_point(World.voyage_path(id, int(s.voyage)), float(s.progress))
			var p := page(pt.at)
			if World.SHIPS[id].has("via"):
				_chevron(p, Vector2(-pt.heading.y, pt.heading.x), col)
			else:
				draw_rect(Rect2(p - Vector2(1, 1), Vector2(4, 4)), Pal.VOID)
				draw_rect(Rect2(p, Vector2(2, 2)), col)
			if mine or id == focus or owned:
				draw_string(f, p + Vector2(5, -2 + PixelFont.ASCENT - 4), "YOU" if mine else String(World.SHIPS[id].name).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, col)
		_edges()
		# the same compass as NAV's, fixed: chart-up is up (Tim, 16 Dec)
		ShipView.compass(self, Vector2i(9, 9), Vector2(0, -1))
		_chip_draw(f)
		_info(f, t)

	## A little arrowhead pointing along her heading (on the page).
	func _chevron(p: Vector2, dir: Vector2, col: Color) -> void:
		var d := dir.normalized()
		var side := Vector2(-d.y, d.x)
		for k in [-2, -1, 0, 1, 2]:
			var q: Vector2 = (p + d * (1 - absi(k)) + side * k).round()
			draw_rect(Rect2(q - Vector2(1, 1), Vector2(3, 3)), Pal.VOID)
		for k in [-2, -1, 0, 1, 2]:
			var q: Vector2 = (p + d * (1 - absi(k)) + side * k).round()
			draw_rect(Rect2(q, Vector2.ONE), col)

	## The run the chart's ship is on, as ports: her whole route while she
	## keeps one (world ships always, yours under a robot captain), the
	## crossing she's on if you sent her somewhere, [] in port with no course.
	func focus_path() -> Array:
		if focus == "" or not World.SHIPS.has(focus):
			return []
		if not World.held(focus):
			return World.route_path(focus)
		var s := World.ship_at(focus, Game.now())
		if s.state == "transit":
			return World.voyage_path(focus, int(s.voyage))
		return []

	## A ship's run lit up: a dotted line along it, and (_passes_of) hollow
	## diamonds where she passes without docking.
	func _path_of(path: Array, col: Color) -> void:
		for i in path.size() - 1:
			var a := page(World.port_at(path[i]))
			var b := page(World.port_at(path[i + 1]))
			var n := int(a.distance_to(b) / 2.0)
			for k in range(1, n):
				draw_rect(Rect2(a.lerp(b, float(k) / n).round(), Vector2.ONE), col)

	func _passes_of(path: Array, col: Color) -> void:
		for i in range(1, path.size() - 1):
			var c := page(World.port_at(path[i]))
			for k in range(-10, 11):
				var j := 10 - absi(k)
				draw_rect(Rect2(c.x + k, c.y - j, 1, 1), col)
				draw_rect(Rect2(c.x + k, c.y + j, 1, 1), col)

	## The chart's ship lying at a dock: gold corner brackets round the port,
	## and her name over it (YOU if you're aboard).
	func _docked_mark(f: Font, c: Vector2, you: bool, id := "", col := Pal.GOLD) -> void:
		if id == "":
			id = focus
		var r := (13 if not overview else 8) + (3 if col != Pal.GOLD else 0)
		for sx in [-1, 1]:
			for sy in [-1, 1]:
				var corner := c + Vector2(sx * r, sy * r)
				draw_rect(Rect2(corner.x - (3 if sx > 0 else 0), corner.y, 4, 1), col)
				draw_rect(Rect2(corner.x, corner.y - (3 if sy > 0 else 0), 1, 4), col)
		var txt := "YOU" if you else String(World.SHIPS[id].name).to_upper()
		var tw := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		var x := clampf(c.x - tw / 2.0, 2.0, size.x - tw - 2.0)
		draw_string(f, Vector2(roundf(x), c.y - r - 9 + PixelFont.ASCENT), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, col)

	## Region names, faint, in the space between the ports.
	func _regions() -> void:
		var hf := HeadingFont.get_font()
		for r in World.REGIONS.values():
			var p := page(r.at)
			var nw := hf.get_string_size(r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x
			draw_string(hf, Vector2(roundf(p.x - nw / 2.0), p.y + HeadingFont.ASCENT), r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.DUSK)

	## A port: pixel rings in its kind's colours, its name under it (gold if
	## you're there).
	func _port(_f: Font, port: String, loc: Dictionary, tag := {}) -> void:
		var c := page(World.port_at(port))
		if c.y < -30 or c.y > size.y + 30 or c.x < -80 or c.x > size.x + 80:
			return
		var st: Dictionary = PORT_STYLE.get(World.PORTS[port].kind, PORT_STYLE.FRONTIER)
		var r: int = st.r if not overview else maxi(4, int(st.r) - 3)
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
		var f := HeadingFont.get_font() if not overview else PixelFont.get_font()
		var fs := HeadingFont.SIZE if not overview else PixelFont.SIZE
		var nw := f.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		# under the port, whole on the page (YOU too) while any of its ring
		# is; once the ring's off the edge the name goes with it
		var tw := nw + (3.0 + PixelFont.get_font().get_string_size("YOU", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x if here else 0.0)
		var nx := clampf(c.x - nw / 2.0, minf(2.0, c.x + r + 2.0), maxf(size.x - tw - 2.0, c.x - r - tw - 2.0))
		var ny := c.y + r + 2
		draw_string(f, Vector2(roundf(nx), ny + (HeadingFont.ASCENT if not overview else PixelFont.ASCENT)), name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Pal.GOLD if here else Pal.MIST)
		if here:
			var pf := PixelFont.get_font()
			draw_string(pf, Vector2(roundf(nx + nw + 3), ny + 1 + PixelFont.ASCENT), "YOU", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)
		if not tag.is_empty():
			# PRICES: the figure under the name, on a dark plate so it reads over lanes
			var pf := PixelFont.get_font()
			var txt: String = tag.text
			var pw := pf.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
			var px := roundf(clampf(c.x - pw / 2.0, 2.0, size.x - pw - 2.0))
			var py := ny + (HeadingFont.SIZE + 2 if not overview else PixelFont.SIZE + 1)
			draw_rect(Rect2(px - 2, py - 1, pw + 4, PixelFont.SIZE + 2), Pal.VOID)
			draw_string(pf, Vector2(px, py + PixelFont.ASCENT), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, tag.colour)

	## A mining field: a little drift of rocks (no ring: nobody lives
	## there), its name small over it, gold if you're out there.
	const ROCKS := [[-5, -2, 3], [-1, -4, 2], [2, -1, 4], [-3, 2, 2], [4, 3, 2], [0, 1, 2], [-6, 3, 1], [6, -3, 1]]
	func _field(fd: String, loc: Dictionary) -> void:
		var c := page(World.port_at(fd))
		if c.y < -30 or c.y > size.y + 30 or c.x < -80 or c.x > size.x + 80:
			return
		var k := 1.0 if not overview else 0.6
		for r in ROCKS:
			var at := (c + Vector2(r[0], r[1]) * k).round()
			var w := maxi(1, roundi(int(r[2]) * k))
			draw_rect(Rect2(at - Vector2(1, 1), Vector2(w + 2, w + 2)), Pal.VOID)
		for r in ROCKS:
			var at := (c + Vector2(r[0], r[1]) * k).round()
			var w := maxi(1, roundi(int(r[2]) * k))
			draw_rect(Rect2(at, Vector2(w, w)), Pal.CLAY)
			if w >= 2:
				draw_rect(Rect2(at, Vector2(w - 1, 1)), Pal.BLUSH)
		var here: bool = loc.kind == "ship" and World.ship_at(loc.ship, Game.now()).get("at", "") == fd
		var pf := PixelFont.get_font()
		var name := World.port_name(fd).to_upper()
		var nw := pf.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		var nx := clampf(c.x - nw / 2.0, 2.0, size.x - nw - 2.0)
		# over the rocks: under them is where a near port's name goes
		draw_string(pf, Vector2(roundf(nx), c.y - 6 * k - 2 - PixelFont.SIZE + PixelFont.ASCENT), name, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD if here else Pal.BLUSH)

	## Arrows at the top and bottom edges when the map runs on past them,
	## naming the ports that way (the road continues).
	func _edges() -> void:
		if overview:
			return
		var f := PixelFont.get_font()
		var up := []
		var down := []
		for port in World.PORTS:
			var p := page(World.port_at(port))
			var y := p.y
			if y < 0:
				up.append([y, port])
			elif y > size.y - INFO_H:
				down.append([y, port])
			elif p.x < -4 or p.x > size.x + 4:
				# off a side: a little arrowhead at that edge, level with it
				var ay := clampf(y - 3.0, 16.0, size.y - INFO_H - 18.0)
				for k in 4:
					var ax := 4.0 - k if p.x < 0 else size.x - 5.0 + k   # the point at the edge
					draw_rect(Rect2(ax, ay + k, 1, 7 - 2 * k), Pal.HAZE)
		up.sort()
		up.reverse()
		down.sort()
		for e in [[up, 0.0, -1], [down, size.y - INFO_H - 10.0, 1]]:
			if e[0].is_empty():
				continue
			var txt := World.port_name(e[0][0][1]).to_upper()
			var tw := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
			# the top one stays clear of the PRICES and ALL chips
			var span: float = size.x - (76.0 if e[2] < 0 else 34.0)
			var x := roundf((span - tw + 8.0) / 2.0)
			draw_rect(Rect2(0, e[1], span, 10), Pal.VOID)
			draw_string(f, Vector2(x, e[1] + 1 + PixelFont.ASCENT), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.HAZE)
			# a little arrowhead: the road goes on that way
			for k in 4:
				var row: float = e[1] + 2.0 + (k if e[2] > 0 else 3 - k)
				draw_rect(Rect2(x - 9 + k, row, 7 - 2 * k, 1), Pal.HAZE)

	func _chip_draw(f: Font) -> void:
		var pr := _price_chip()
		draw_rect(pr, Pal.VOID)
		draw_rect(pr.grow(-1), Pal.BRASS if prices != "" else Pal.DUSK)
		var pt := "PRICES" if prices == "" else ("HOLD" if prices == "hold" else Economy.good_name(prices).to_upper())
		var pw := f.get_string_size(pt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_string(f, Vector2(roundf(pr.position.x + (pr.size.x - pw) / 2.0), pr.position.y + 2 + PixelFont.ASCENT), pt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.SOOT if prices != "" else Pal.MIST)
		var r := _chip()
		draw_rect(r, Pal.VOID)
		draw_rect(r.grow(-1), Pal.DUSK)
		var txt := ("SHIP" if focus != "" else "YOU") if overview else "ALL"
		var tw := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_string(f, Vector2(roundf(r.position.x + (r.size.x - tw) / 2.0), r.position.y + 2 + PixelFont.ASCENT), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MIST)

	## The bottom line: a tapped ship's run, else how to use the chart.
	func _info(f: Font, t: int) -> void:
		var y := size.y - INFO_H
		draw_rect(Rect2(0, y, size.x, INFO_H), Pal.VOID)
		draw_rect(Rect2(0, y, size.x, 1), Pal.DUSK)
		var a := ""
		var b := ""
		var about := picked if picked != "" else focus
		if picked == "" and not plan.is_empty():
			var secs := float(World.SHIPS[focus].pace) if focus != "" and World.SHIPS.has(focus) else float(Economy.cfg().robot_pace)
			secs *= World.path_length(plan)
			a = "COURSE: %s  %s" % [World.port_name(plan[-1]).to_upper(), Fmt.dur(roundi(secs))]
			var mid := plan.slice(1, -1)
			var at := mid.filter(func(p): return p in stops)
			var by := mid.filter(func(p): return not p in stops)
			b = "direct, one lane" if plan.size() == 2 else "%d legs" % (plan.size() - 1)
			if not at.is_empty():
				b += ", stopping at " + ", ".join(at.map(func(p): return World.port_name(p)))
			elif not by.is_empty():
				b += ", passing " + ", ".join(by.map(func(p): return World.port_name(p)))
		elif picked == "" and prices != "":
			# what the figures are, and that they're today's
			if prices == "hold":
				a = "HER HOLD, SOLD AT EACH PORT"
				b = "less its cost, at today's prices"
				for v in _pr.values():
					if String(v.text).ends_with("*"):
						b = "* not all sells there; today's prices"
			else:
				a = "%s: BUY/SELL, TODAY" % Economy.good_name(prices).to_upper()
				b = "red short, green plenty"
		elif about == focus and focus != "" and World.SHIPS.has(focus):
			var s := World.ship_at(focus, t)
			var sh: Dictionary = World.SHIPS[focus]
			var on_route := not World.held(focus)
			if s.state == "transit":
				a = "%s > %s  %s" % [sh.name, World.port_name(s.to), Fmt.dur(int(s.arrive) - t)]
			else:
				a = "%s at %s" % [sh.name, World.port_name(s.at)]
			if on_route:
				b = "her run: " + " - ".join(World.route_path(focus).map(func(p): return World.port_name(p)))
			elif not Array(sh.get("plan", [])).is_empty():
				b = "then on to " + ", ".join(Array(sh.plan).map(func(p): return World.port_name(p)))
			elif s.state == "transit" and not Array(s.get("via", [])).is_empty():
				b = "passing " + ", ".join(Array(s.via).map(func(p): return World.port_name(p))) + "; then she waits"
			elif s.state == "transit":
				b = "one crossing, then she waits for orders"
			else:
				b = "no course set; drag the map, tap a port"
		elif picked != "" and World.SHIPS.has(picked):
			var s := World.ship_at(picked, t)
			var sh: Dictionary = World.SHIPS[picked]
			a = "%s > %s  %s" % [sh.name, World.port_name(s.to), Fmt.dur(int(s.arrive) - t)]
			var via: Array = s.get("via", [])
			b = "express via " + ", ".join(via.map(func(p): return World.port_name(p))) if not via.is_empty() \
				else "%s - %s" % [World.port_name(sh.route[0]), World.port_name(sh.route[1])]
		else:
			var n := 0
			for id in World.SHIPS:
				if World.ship_at(id, t).state == "transit":
					n += 1
			a = "%d PORTS  %d FIELDS  %d SHIPS UNDERWAY" % [World.PORTS.size(), World.FIELDS.size(), n]
			b = "drag the map; tap a ship, a port or a field"
		draw_string(f, Vector2(4, y + 3 + PixelFont.ASCENT), a, HORIZONTAL_ALIGNMENT_LEFT, size.x - 8, PixelFont.SIZE, Pal.PALE)
		draw_string(f, Vector2(4, y + 12 + PixelFont.ASCENT), b, HORIZONTAL_ALIGNMENT_LEFT, size.x - 8, PixelFont.SIZE, Pal.HAZE)
