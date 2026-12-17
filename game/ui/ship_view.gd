class_name ShipView
extends Control
## The picture aboard, from outside (docs: ship views, NAV and SHIP). Ships
## point right and stars stream left. NAV is the closed hull, small, with
## the sky field behind (SkyField: a tint and quiet background pieces that are
## a pure function of her map position) and dust
## streaking past in front to show her speed (Tim, 14 Dec). The ports come
## into view: the one she left falls behind over her first minute, the one
## she's bound for closes in over her last, and she flies into its bay in
## the last 10 seconds (out of the other's in the first 10). SHIP is the
## same hull, big. Tapping SHIP's picture lifts one deck at a time (Tim:
## seeing two decks at once is distracting): outside, then the bridge deck
## with its roof off, then the main deck. Who is where shows as 5x5 overhead
## figures (you gold, other hands cream, robots pewter) on their own deck. All hull art is Astra's, hand-drawn
## (tools/art_src/ships/<hull>/), exported 1x to res://art/ships/<hull>/.

const ART := "res://art/ships/%s/%s.png"

## Where crew stand on the plan, the bridge cabin's inset and the helm seat
## on it, and where you show as you walk through each room: her model's
## (ShipInfo.MODELS plan), set with the hull.
var plan: Dictionary = ShipInfo.MODELS.dray.plan
## SHIP's layers, top down, and what the corner label calls them.
const LAYERS := ["top", "bridge", "main"]
const LAYER_NAMES := {"top": "OUTSIDE  tap to look in", "bridge": "BRIDGE DECK", "main": "MAIN DECK"}

const HAND := [".hhh.", ".hsh.", "aOOOa", "aOoOa", "s...s"]
const ROBOT := ["#####", "#ccc#", "#####", "x###x", "x...x"]

var mode := "nav":
	set(v):
		mode = v
		queue_redraw()
var hull := "dray"
## Set the hull art and plan from a ship's model.
func set_ship_model(id: String) -> void:
	hull = World.hull_art(id)
	plan = ShipInfo.model(id).plan
	queue_redraw()
var progress := 0.0
var docked := false
var crew: Array = []          # from Game.crew_for
## The room your character is in right now (they walk to their station).
var you_room := ""
## Which layer SHIP shows; kept while the game runs.
static var layer := 0
## Show this layer and don't lift decks on a tap (above a puzzle, where a
## tap steps to the next view); -1 to let SHIP's picture be tapped.
var pin_layer := -1
## NAV's voyage clock: galaxy seconds she casts off and arrives, the ports,
## and her speed (x1 = robots).
var depart := 0
var arrive := 1
var from_port := ""
var to_port := ""
## Ports she passes on the way without docking (an express run, World "via").
var via: Array = []
var speed := 1.0
## Which ship this is, for the other ships she passes (World.sightings_aboard).
var ship_id := ""
var _seen: Array = []
var _seen_at := -100.0
var _tex := {}
var _t := 0.0
var _clock := 0.0
var _stars: Array = []
var _dust: Array = []
## Seconds of x1 flight the dust has streamed for (speed x eased way, summed).
var _run := 0.0
## Dev: "left:<s>" or "since:<s>" to watch that moment of the voyage.
var dev_at := ""

const APPROACH := 60.0       # seconds a port is in view at either end
const DOCKING := 10.0        # seconds of flying into (out of) the bay
const SHIP_X := 62           # her centre in flight
const SPACE := "res://art/space/%s.png"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 70:
		_stars.append([rng.randf() * 400.0, rng.randf(), rng.randi_range(0, 3)])
	for i in 26:
		_dust.append([rng.randf() * 400.0, rng.randf(), rng.randf_range(0.6, 1.4)])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sky-at="):
			var f := a.trim_prefix("--sky-at=").split_floats(",")
			dev_map = Vector2(f[0], f[1])
			dev_heading = deg_to_rad(f[2]) if f.size() > 2 else 0.0

func _space(n: String) -> Texture2D:
	if not _tex.has(n):
		var p := SPACE % n
		_tex[n] = load(p) if ResourceLoader.exists(p) else null
	return _tex[n]

## Galaxy time, smooth between the game's whole seconds.
func clock() -> float:
	return _clock

func _art(n: String) -> Texture2D:
	var k := hull + "/" + n
	if not _tex.has(k):
		var p := ART % [hull, n]
		_tex[k] = load(p) if ResourceLoader.exists(p) else null
	return _tex[k]

func _gui_input(e: InputEvent) -> void:
	if mode != "ship" or pin_layer >= 0:
		return
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) \
			or (e is InputEventScreenTouch and e.pressed):
		accept_event()
		layer = (layer + 1) % LAYERS.size()
		queue_redraw()

## Keep up with ship id on voyage v: where she is, her clock, who's aboard
## (crew_ from Game.crew_for).
func follow(id: String, v: int, crew_: Array) -> void:
	var t := Game.now()
	var vt := World.voyage_times(id, v)
	var w := World.ship_at(id, t)
	ship_id = id
	docked = t < vt.depart
	progress = 0.0 if docked else float(w.progress)
	depart = int(vt.depart)
	arrive = int(vt.arrive)
	from_port = vt.from
	to_port = vt.to
	via = vt.get("via", [])
	speed = 1.0 if docked else float(w.speed)
	crew = crew_

static func _station_room(st: String) -> String:
	return {"electrical": "workshop", "engine": "engine", "cargo": "cargo", "helm": "helm", "mining": "cargo"}.get(st, "workshop")

func _origin_for(base: Texture2D) -> Vector2i:
	return Vector2i(int((size.x - base.get_width()) / 2.0), int((size.y - base.get_height()) / 2.0))

func _process(d: float) -> void:
	_t += d
	Motion.advance(d)
	var g := float(Game.now())
	var movie := Engine.get_write_movie_path() != ""
	_clock = g if absf(_clock - g) > 1.5 and not (movie and _clock > 0.0) else _clock + d
	if dev_at != "":
		# dev: --nav=left:30 or since:-5 plays that moment of the voyage
		var n := float(dev_at.get_slice(":", 1))
		docked = dev_at.begins_with("since") and n + _t < 0
		_clock = (arrive - n if dev_at.begins_with("left") else depart + n) + _t
	_run += d * maxf(0.0, speed) * _way()
	_turn(d)
	_step_sky(d)
	if is_visible_in_tree():
		queue_redraw()

func _draw() -> void:
	var w := int(size.x)
	var h := int(size.y)
	draw_rect(Rect2(0, 0, w, h), Pal.VOID)
	_draw_tint(w, h)
	if mode == "nav":
		var field := SkyField.view(map_pos(), _heading) if from_port != "" or dev_map.x != INF else []
		_draw_field(field, w, h, false)
		_draw_far_stars(w, h)
		_draw_field(field, w, h, true)
		_draw_rocks(field, w, h)
		_draw_nav(w, h)
	else:
		_draw_stars(w, h)
		_draw_ship(w, h)

func _draw_stars(w: int, h: int) -> void:
	var cols := [Pal.SLATE, Pal.STEEL, Pal.HAZE, Pal.MIST]
	# the nearest stars pass at SHIP's scale of her speed; farther ones slower
	var v := dust_px(_run, "ship") * 400.0 / maxf(1.0, w)
	var ln := clampi(int(1.0 + 0.25 * speed * _way()), 1, 8)
	for s in _stars:
		var depth: int = s[2]
		var x := fposmod(float(s[0]) - v * (1 + depth) / 4.0, 400.0) * w / 400.0
		var y := float(s[1]) * h
		var c: Color = cols[depth]
		draw_rect(Rect2(int(x), int(y), 1, 1), c)
		if depth == 3 and _way() > 0.0:
			draw_rect(Rect2(int(x) + 1, int(y), ln, 1), Pal.SLATE)

## The far stars barely move: they're far.
func _draw_far_stars(w: int, h: int) -> void:
	var cols := [Pal.SLATE, Pal.STEEL, Pal.HAZE, Pal.MIST]
	for s in _stars:
		var depth: int = s[2]
		var x := fposmod(float(s[0]) - _clock * 0.05 * (1 + depth), 400.0) * w / 400.0
		draw_rect(Rect2(int(x), int(float(s[1]) * h), 1, 1), cols[depth])

## Where she is in her voyage: seconds since casting off (<0 docked) and
## until arrival.
func _since() -> float:
	return _clock - depart

func _left() -> float:
	return arrive - _clock

## 0 at rest, 1 at cruise: dust and drift ease in out of the first and last
## seconds at the dock.
func _way() -> float:
	if docked:
		return 0.0
	# backing out of the berth she has no way on yet
	return clampf(minf(_since() - DOCKING, _left()) / DOCKING, 0.0, 1.0)

static func _ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)

func _draw_nav(w: int, h: int) -> void:
	var cy := int(h / 2.0) + 6        # below the status strip
	var ship := _art("nav")
	var sw := ship.get_width() if ship else 48
	var sh := ship.get_height() if ship else 18
	# the ports: where each one stands, and where she is against them
	var sx := float(SHIP_X)
	var port := ""
	var px := 0.0
	var mirror := false
	var since := _since()
	var left := _left()
	var lift := 0.0
	if docked or since < APPROACH:
		# the port she's leaving (Tim, 17 Dec: never mirrored, so its numbers
		# and light stay right). Moored she sits nose-in, half in the bay;
		# casting off she backs out over DOCKING seconds, then the port swings
		# away as the sky turns onto her course.
		port = from_port
		var bay := _bay(port)
		px = SHIP_X + sw / 2.0 + 4.0 - float(bay.x)
		var go := 0.0 if docked else since
		sx = lerpf(px + float(bay.x), SHIP_X, _ease(go / DOCKING))
		if go > DOCKING:
			# swinging off to the right and a little up: the port's art runs
			# off the top and bottom, so no edge of it ever shows
			var sw_ := _ease((go - DOCKING) / (APPROACH - DOCKING)) * (w - px + 10.0)
			px += sw_
			lift = sw_ * 0.25
	elif left < APPROACH:
		# the port she's bound for closes in, then she flies into its bay and
		# stops half in, as she'll sit moored
		port = to_port
		var bay := _bay(port)
		var dock_px: float = SHIP_X + sw / 2.0 + 4.0 - float(bay.x)
		px = lerpf(w + 10.0, dock_px, _ease((APPROACH - left) / (APPROACH - DOCKING)))
		if left < DOCKING:
			sx = lerpf(SHIP_X, dock_px + float(bay.x), _ease(1.0 - left / DOCKING))
	_draw_via(w, cy)
	var bob := int(round(sin(_t * 1.3))) * int(_way() > 0.5)
	var ship_pos := Vector2(int(sx - sw / 2.0), cy - sh / 2 + bob)
	var pt := _space("port_" + port) if port != "" else null
	var py := 0
	if pt:
		py = cy - int(_bay(port).y) - int(lift)
		_draw_port(pt, int(px), py, mirror)
		_draw_berthed(port, int(px), py, pt.get_width(), mirror)
	_draw_passing(w, cy, -1)
	if ship:
		draw_texture(ship, ship_pos)
		var sm := _motion(RoomView.painting_key(ship.resource_path))
		if sm:
			sm.draw(self, Vector2i(ship_pos))
	_draw_passing(w, cy, 1)
	if pt:
		var front := _space("port_%s_front" % port)
		if front:
			_draw_port(front, int(px), py, mirror)
	_draw_dust(w, h)
	_draw_via_caption(w, h)
	_draw_compass(w)

## Where she is on the map and which way she's heading: at the dock, the
## port she's leaving, facing the one she's bound for.
func map_pos() -> Vector2:
	return dev_map if dev_map.x != INF else _path_point().at

## Dev: --sky-at=x,y[,heading degrees] shows the sky from that map point.
var dev_map := Vector2(INF, INF)
var dev_heading := 0.0

## Her path's point now: {at, heading, ...} (World.path_point).
func _path_point() -> Dictionary:
	var span := maxf(1.0, float(arrive - depart))
	var p := 0.0 if docked else clampf(_since() / span, 0.0, 1.0)
	return World.path_point(_path(), p)

func _path() -> Array:
	return [from_port] + via + [to_port]

## A small pixel compass at the right, under the menu chip (Tim, 16 Dec): its gold tip
## points to the chart's up (map -x: the chart draws Kettle Reach below
## Brassmoor) as the sky turns around her. The chart draws the same compass,
## fixed, so the two can be read together.
const CHART_UP := Vector2(-1, 0)
func _draw_compass(w: int) -> void:
	if from_port == "" and dev_map.x == INF:
		return
	var hd := _heading if _heading != Vector2.ZERO else Vector2.RIGHT
	compass(self, Vector2i(w - 8, 25), CHART_UP.rotated(-hd.angle()))

## The compass at c, its gold tip toward up (a direction on the canvas),
## snapped to eight directions so its lines stay clean pixels; a fixed dim
## bezel of four dots.
static func compass(ci: CanvasItem, c: Vector2i, up: Vector2) -> void:
	for b in [Vector2i(0, -4), Vector2i(4, 0), Vector2i(0, 4), Vector2i(-4, 0)]:
		ci.draw_rect(Rect2(c + b, Vector2i.ONE), Pal.STEEL)
	var a := int(round(up.angle() / (PI / 4.0))) * PI / 4.0
	var dir := Vector2i(int(round(cos(a))), int(round(sin(a))))
	ci.draw_rect(Rect2(c - dir * 2, Vector2i.ONE), Pal.STEEL)
	ci.draw_rect(Rect2(c - dir, Vector2i.ONE), Pal.STEEL)
	ci.draw_rect(Rect2(c, Vector2i.ONE), Pal.MIST)
	ci.draw_rect(Rect2(c + dir, Vector2i.ONE), Pal.PALE)
	ci.draw_rect(Rect2(c + dir * 2, Vector2i.ONE), Pal.GOLD)
	ci.draw_rect(Rect2(c + dir * 3, Vector2i.ONE), Pal.GOLD)

## Which way the sky is drawn for (Tim, 16 Dec: the world turns around her).
## Lanes are straight, so her heading only changes as she sets out on a new
## lane or swings past a port on an express run; the sky then pans sideways
## at TURN radians a second instead of jumping, so you watch her come about.
const TURN := 0.12
var _heading := Vector2.ZERO
func _turn(d: float) -> void:
	if from_port == "" and dev_map.x == INF:
		return
	var want: Vector2 = _path_point().heading if dev_map.x == INF else Vector2.RIGHT.rotated(dev_heading)
	if want.length() < 0.0001:
		return
	want = want.normalized()
	if _heading == Vector2.ZERO:
		_heading = want
		return
	var a := _heading.angle_to(want)
	_heading = _heading.rotated(clampf(a, -TURN * d, TURN * d))

## The sky's own colour where she is (SkyField.tint), solid. When she crosses
## into a new colour, it wipes in over WIPE seconds as a dither that thickens
## from the old colour to the new (Tim, 17 Dec: dither only as the change,
## never the steady sky).
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const WIPE := 4.0
var _sky_from := Color(0, 0, 0, 0)
var _sky_to := Color(0, 0, 0, 0)
var _sky_t := 1.0
var _wipe_key := ""
var _wipe_tex: Texture2D
func _step_sky(d: float) -> void:
	if from_port == "" and dev_map.x == INF:
		return
	var want := SkyField.tint(map_pos())
	if _sky_to.a == 0.0:
		_sky_from = want
		_sky_to = want
	elif want != _sky_to:
		_sky_from = _sky_to if _sky_t >= 0.5 else _sky_from
		_sky_to = want
		_sky_t = 0.0
	_sky_t = minf(1.0, _sky_t + d / WIPE)

func _draw_tint(w: int, h: int) -> void:
	if _sky_to.a == 0.0:
		return
	var step := int(_sky_t * 16.0)
	if step >= 16:
		draw_rect(Rect2(0, 0, w, h), _sky_to)
		return
	draw_rect(Rect2(0, 0, w, h), _sky_from)
	if step <= 0:
		return
	var key := "%s/%d/%d/%d" % [_sky_to.to_html(), step, w, h]
	if key != _wipe_key:
		_wipe_key = key
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				if BAYER[(y % 4) * 4 + x % 4] < step:
					img.set_pixel(x, y, _sky_to)
		_wipe_tex = ImageTexture.create_from_image(img)
	draw_texture(_wipe_tex, Vector2.ZERO)

## The sky field's pieces in view (SkyField.view): placed across by bearing,
## above or below her lane, sliding off the top or bottom edge as she leaves
## the spot where each is seen (so nothing pops in). Diffuse ones behind the
## stars, opaque ones (a dust blot, a planet's edge) over them.
func _draw_field(field: Array, w: int, h: int, opaque: bool) -> void:
	for v in field:
		if v.piece == "rocks" or bool(v.opaque) != opaque:
			continue
		var t := _space("field/" + v.piece)
		if t == null:
			continue
		var tw := t.get_width()
		var th := t.get_height()
		var off := pow(1.0 - float(v.near), 1.5)
		var x := float(v.x) * w - tw / 2.0
		var cy: float
		if SkyField.PIECES[v.piece].has("edge"):
			cy = h - 12.0 + th / 2.0 + off * 16.0   # only its top 12 px rise into view
		else:
			cy = h / 2.0 + float(v.side) * (0.22 * h + off * (h / 2.0 + th / 2.0 + 4.0))
		draw_texture(t, Vector2(int(x), int(cy - th / 2.0)))

## An asteroid field: Astra's rocks scattered by the field's seed, nearer
## than the stars so they drift past as she flies, thicker toward its middle.
func _draw_rocks(field: Array, w: int, h: int) -> void:
	for v in field:
		if v.piece != "rocks":
			continue
		var rng := RandomNumberGenerator.new()
		rng.seed = int(v.seed)
		var dens := clampf(float(v.near) * 1.6, 0.0, 1.0)
		var flown := dust_px(_run, "nav") * 400.0 / maxf(1.0, w) * 0.35
		for i in 36:
			var x0 := rng.randf() * 400.0
			var y := rng.randf()
			var depth := rng.randf_range(0.4, 1.3)
			var r := rng.randf()
			var n := 1 + int(r * r * r * 6.0)   # mostly small ones
			if rng.randf() > dens:
				continue
			var t := _space("field/rock_%d" % mini(n, 6))
			if t == null:
				continue
			var x := fposmod(x0 - flown * depth, 400.0) * w / 400.0
			draw_texture(t, Vector2(int(x), int(y * h)))

## Real ships she passes (World.sightings_aboard): oncoming ones slip by
## fast, ones she overtakes (or that overtake her) drift past slowly. A lane
## above her is drawn behind her, below in front.
func _draw_passing(w: int, cy: int, lane: int) -> void:
	if ship_id == "" or docked:
		return
	if absf(_clock - _seen_at) > 1.0:
		_seen_at = _clock
		_seen = World.sightings_aboard(ship_id, int(_clock))
	for s in _seen:
		if int(s.lane) != lane:
			continue
		var u := (_clock - (float(s.mid) - float(s.secs) / 2.0)) / float(s.secs)
		if u < 0.0 or u > 1.0:
			continue
		var hull := World.hull_art(s.ship)
		var k := "%s/nav" % hull
		if not _tex.has(k):
			var p := ART % [hull, "nav"]
			_tex[k] = load(p) if ResourceLoader.exists(p) else null
		var t: Texture2D = _tex[k]
		if t == null:
			continue
		var sw := t.get_width()
		var x := lerpf(-sw, w, u) if int(s.dir) > 0 else lerpf(w, -sw, u)
		var y := cy + lane * 24 - t.get_height() / 2
		if int(s.facing) < 0:
			draw_set_transform(Vector2(int(x) + sw, y), 0.0, Vector2(-1, 1))
			draw_texture(t, Vector2.ZERO)
			draw_set_transform(Vector2.ZERO)
		else:
			draw_texture(t, Vector2(int(x), y))

## An express run passes ports without docking: around the moment she's
## abeam one, its berth face slides past above her lane, a little nearer than
## the stars, for PASS seconds either side (its own ships still in their berths).
const PASS := 45.0
func _draw_via(w: int, cy: int) -> void:
	_via_caption = ""
	if via.is_empty() or docked:
		return
	var span := maxf(1.0, float(arrive - depart))
	for m in World.path_marks(_path()):
		if not m[0] in via:
			continue
		var at := float(depart) + float(m[1]) * span
		var u := (_clock - (at - PASS)) / (2.0 * PASS)
		if u < 0.0 or u > 1.0:
			continue
		var pt := _space("port_" + String(m[0]))
		if pt == null:
			continue
		var pw := pt.get_width()
		var x := int(lerpf(w + 10.0, -float(pw) - 10.0, u))
		var y := cy - int(_bay(m[0]).y) - 40
		_draw_port(pt, x, y, false)
		_draw_berthed(m[0], x, y, pw, false)
		_via_caption = "PASSING %s" % World.port_name(m[0]).to_upper() if absf(u - 0.5) < 0.4 else ""

## A line under the picture while she passes a port: no arrival bell.
var _via_caption := ""
func _draw_via_caption(w: int, h: int) -> void:
	if _via_caption == "" or mode != "nav":
		return
	var f := PixelFont.get_font()
	var tw := f.get_string_size(_via_caption, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
	var x := roundf((w - tw) / 2.0)
	var y := h - 11
	draw_rect(Rect2(x - 3, y - 1, tw + 6, 10), Pal.VOID)
	draw_string(f, Vector2(x, y + PixelFont.ASCENT), _via_caption, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MIST)

## A port at (x, y), mirrored for the one she's leaving (its bay faces right).
func _draw_port(t: Texture2D, x: int, y: int, mirror: bool) -> void:
	var m := _motion(RoomView.painting_key(t.resource_path))
	if mirror:
		draw_set_transform(Vector2(x + t.get_width(), y), 0.0, Vector2(-1, 1))
		draw_texture(t, Vector2.ZERO)
		if m:
			m.draw(self, Vector2i.ZERO)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture(t, Vector2(x, y))
		if m:
			m.draw(self, Vector2i(x, y))

## The moving parts of a piece of space art (Motion: running lights, bay
## beacons), by its painting key; null if it has none.
var _motions := {}
func _motion(key: String) -> Motion:
	if key == "":
		return null
	if not _motions.has(key):
		_motions[key] = Motion.for_painting(key)
	var m: Motion = _motions[key]
	if m:
		m.state["underway"] = not docked and _way() > 0.0
		m.tick()
	return m

## Each port's bay (from the "# bay x y" and "# inside x" notes in its art,
## tools/art_src/space/port_<id>.txt): where her nose centreline enters,
## and the x past which her tail is out of sight.
const BAYS := {"brassmoor": {"x": 13, "y": 112, "inside": 36},
	"kettle": {"x": 27, "y": 112, "inside": 36},
	"sunstead": {"x": 9, "y": 112, "inside": 40},
	"cinder": {"x": 33, "y": 112, "inside": 37},
	"bellweather": {"x": 21, "y": 112, "inside": 33},
	"undertow": {"x": 26, "y": 112, "inside": 33},
	"milkglass": {"x": 21, "y": 112, "inside": 30},
	"lastpost": {"x": 22, "y": 112, "inside": 39},
	"bramblewick": {"x": 30, "y": 112, "inside": 49},
	"stitch": {"x": 30, "y": 112, "inside": 43}}
func _bay(port: String) -> Dictionary:
	return BAYS.get(port, {"x": 0, "y": 40, "inside": 60})

## The port's other berths (the "# berth x y" notes in its art): the mouth
## centre, where a moored ship's centre sits, half in.
const BERTHS := {"brassmoor": [Vector2i(32, 32), Vector2i(17, 72), Vector2i(18, 152), Vector2i(32, 192)],
	"kettle": [Vector2i(30, 28), Vector2i(23, 70), Vector2i(32, 154), Vector2i(24, 196)],
	"sunstead": [Vector2i(25, 26), Vector2i(14, 69), Vector2i(18, 155), Vector2i(29, 198)],
	"cinder": [Vector2i(30, 29), Vector2i(45, 70), Vector2i(24, 154), Vector2i(37, 197)],
	"bellweather": [Vector2i(26, 28), Vector2i(36, 70), Vector2i(32, 154), Vector2i(24, 196)],
	"undertow": [Vector2i(32, 26), Vector2i(41, 69), Vector2i(25, 155), Vector2i(34, 197)],
	"milkglass": [Vector2i(34, 29), Vector2i(25, 70), Vector2i(30, 154), Vector2i(17, 197)],
	"lastpost": [Vector2i(27, 28), Vector2i(24, 70), Vector2i(24, 154), Vector2i(28, 196)],
	"bramblewick": [Vector2i(39, 28), Vector2i(26, 70), Vector2i(37, 154), Vector2i(25, 196)],
	"stitch": [Vector2i(26, 28), Vector2i(34, 70), Vector2i(24, 154), Vector2i(32, 196)]}

## Tim (15 Dec): the ports are huge, many might be docked there; show one or
## two of the real ships in port (World.ships_at_port) at the other berths,
## each always at the same one (by her id), never every ship.
var _berthed := {}
var _berthed_at := -100.0
func _draw_berthed(port: String, x: int, y: int, pw: int, mirror: bool) -> void:
	var spots: Array = BERTHS.get(port, [])
	if spots.is_empty():
		return
	if absf(_clock - _berthed_at) > 1.0 or not _berthed.has(port):
		_berthed_at = _clock
		var ids := World.ships_at_port(port, int(_clock))
		ids.erase(ship_id)
		ids.sort()
		var at := {}
		for id in ids:
			if at.size() >= mini(2, spots.size()):
				break
			var i := absi(hash(id)) % spots.size()
			while at.has(i):
				i = (i + 1) % spots.size()
			at[i] = id
		_berthed = {port: at}
	var at: Dictionary = _berthed[port]
	for i in at:
		var k := "%s/nav" % World.hull_art(at[i])
		if not _tex.has(k):
			var p := ART % [World.hull_art(at[i]), "nav"]
			_tex[k] = load(p) if ResourceLoader.exists(p) else null
		var t: Texture2D = _tex[k]
		if t == null:
			continue
		# pointing right like her, half in the berth (the
		# mirrored port's berths face right, so the ship isn't flipped)
		var b: Vector2i = spots[i]
		var bx := x + pw - b.x if mirror else x + b.x
		draw_texture(t, Vector2(bx - t.get_width() / 2, y + b.y - t.get_height() / 2))

func _pw(port: String) -> float:
	var t := _space("port_" + port)
	return float(t.get_width()) if t else 96.0

## Dust in front of her: streaks as long as she's fast.
func _draw_dust(w: int, h: int) -> void:
	var way := _way()
	if way <= 0.0:
		return
	var v := dust_px(_run, "nav") * 400.0 / maxf(1.0, w)
	var ln := clampi(int(1 + 0.35 * speed * way), 1, 8)
	for s in _dust:
		var x := fposmod(float(s[0]) - v * float(s[2]), 400.0) * w / 400.0
		var y := int(float(s[1]) * h)
		var c := Pal.HAZE if float(s[2]) > 1.2 else (Pal.STEEL if float(s[2]) > 0.9 else Pal.SLATE)
		draw_rect(Rect2(int(x), y, ln, 1), c)

## Screen pixels dust has passed her by, for `run` seconds at x1 (her speed,
## x1 = robots, eased in and out at the docks, summed each frame in _process):
## straight in proportion, so x3 looks three times as fast. SHIP is the same
## sky seen closer (her hull drawn _zoom() times as big), so it streams faster
## than NAV, never slower (Tim, 15 Dec).
const DUST_X1 := 4.0         # NAV, robot speed (half of it since 15 Dec, as robots fly at half the pace)
func dust_px(run: float, view: String) -> float:
	return DUST_X1 * run * (_zoom() if view == "ship" else 1.0)

## How much bigger SHIP draws her than NAV: her top art over her nav art.
func _zoom() -> float:
	var a := _art("top")
	var b := _art("nav")
	return float(a.get_width()) / float(b.get_width()) if a and b else 3.0

func _draw_ship(w: int, h: int) -> void:
	var lay: String = LAYERS[pin_layer if pin_layer >= 0 else layer]
	var base := _art("plan" if lay == "main" else "top")
	if base == null:
		return
	var o := _origin_for(base)
	var dock := _dock_at(base, o)
	if not dock.is_empty():
		_draw_dock(dock, "")
		o += Vector2i(dock.nudge)
	draw_texture(base, Vector2(o))
	var bm := _motion(RoomView.painting_key(base.resource_path))
	if bm:
		bm.draw(self, o)
	if lay == "bridge":
		var b := _art("plan_bridge")
		if b:
			draw_texture(b, Vector2(o + plan.bridge_at))
	# who is where, on the deck you're looking at
	if lay != "top":
		var used := {}
		for c in crew:
			var st: String = c.station
			var walking: bool = c.you and you_room != "" and you_room != _station_room(st)
			var on_bridge: bool = (you_room == "helm") if walking else (st == "helm")
			if on_bridge != (lay == "bridge"):
				continue
			var at: Vector2i
			if walking:
				at = (o + plan.bridge_at + plan.helm_seat) if you_room == "helm" else o + plan.rooms.get(you_room, Vector2i(base.get_width() / 2, base.get_height() / 2))
			elif st == "helm":
				# a second helm seat stands just aft of the first
				at = o + plan.bridge_at + plan.helm_seat - Vector2i(7 * int(used.get(st, 0)), 0)
				used[st] = int(used.get(st, 0)) + 1
			else:
				var spots: Array = plan.spots.get(st, [Vector2i(base.get_width() / 2, base.get_height() / 2)])
				var k: int = used.get(st, 0)
				used[st] = k + 1
				at = o + spots[k % spots.size()] + Vector2i(0, 6 * (k / spots.size()))
			_figure(at, "you" if c.you else ("robot" if c.robot else "hand"))
	if not dock.is_empty():
		_draw_dock(dock, "_front")
	var f := PixelFont.get_font()
	if not dock.is_empty():
		# a dark tab so the label reads over the berth
		var tw := f.get_string_size(LAYER_NAMES[lay], HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_rect(Rect2(0, h - 12, tw + 7, 12), Pal.VOID)
	draw_string(f, Vector2(4, h - 4), LAYER_NAMES[lay], HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.STEEL)


## The berth close-up around her in SHIP (Tim, 17 Dec): each port's own
## painting of our berth from above, dock_<port> under the hull and
## dock_<port>_front over it (tools/art_src/space/dock/). Never mirrored:
## the berth dissolves in ahead of her, she flies in nose-first, sits
## nose-in, backs out, and the berth dissolves behind her. She stays
## centred; the berth moves. `back` is where her nose stops, `mouth` where the berth opens (the
## "# back"/"# mouth" notes); `rig` is how her hull moves in (DOCK_RIGS).
const DOCKS := {"brassmoor": {"back": 212, "mouth": 48, "rig": "glide"},
	"kettle": {"back": 212, "mouth": 60, "rig": "glide"},
	"sunstead": {"back": 212, "mouth": 34, "rig": "settle"},
	"cinder": {"back": 212, "mouth": 46, "rig": "settle"},
	"milkglass": {"back": 210, "mouth": 47, "rig": "settle"},
	"bramblewick": {"back": 212, "mouth": 48, "rig": "settle"},
	"lastpost": {"back": 212, "mouth": 36, "rig": "settle"},
	"bellweather": {"back": 212, "mouth": 52, "rig": "glide"},
	"stitch": {"back": 212, "mouth": 44, "rig": "glide"},
	"undertow": {"back": 212, "mouth": 46, "rig": "settle"}}
const DOCK_Y := 88           # her centreline in the painting
const DOCK_FADE := 4.0       # seconds the berth takes to form or dissolve

## Hull offsets by rig, from how far in she is (0 at the mouth, 1 moored).
static func _rig_nudge(rig: String, t: float) -> Vector2i:
	match rig:
		"settle":
			# she rides a pixel high until the cradle takes her
			return Vector2i(0, 0 if t >= 1.0 else -1)
	return Vector2i.ZERO

func _dock_at(base: Texture2D, o: Vector2i) -> Dictionary:
	var port := ""
	var since := _since()
	var left := _left()
	var near := DOCKING + DOCK_FADE
	if docked or since < near:
		port = from_port
	elif left < near:
		port = to_port
	if port == "" or _space("dock_" + port) == null:
		return {}
	var d: Dictionary = DOCKS.get(port, {"back": 212, "mouth": 60, "rig": "glide"})
	var span := maxf(1.0, float(d.back) - float(d.mouth))
	var hw := base.get_width()
	var c := Vector2(o) + Vector2(hw, base.get_height()) / 2.0
	# her centre in the painting, nose at the back wall
	var cx := float(d.back) - hw / 2.0
	var out := span + 8.0      # backed out, her nose just clear of the mouth
	var off := 0.0
	var level := 16            # of 16: how much of the berth shows
	if docked:
		pass
	elif port == from_port:
		# she backs out, then the berth dissolves behind her
		off = _ease(since / DOCKING) * out
		if since > DOCKING:
			level = int(16.0 * (1.0 - (since - DOCKING) / DOCK_FADE))
	else:
		# the berth forms ahead of her, then she flies in
		off = (1.0 - _ease(1.0 - left / DOCKING)) * out if left < DOCKING else out
		if left > DOCKING:
			level = int(16.0 * (1.0 - (left - DOCKING) / DOCK_FADE))
	if level <= 0:
		return {}
	var into := clampf(1.0 - off / span, 0.0, 1.0)
	return {"port": port, "at": Vector2i(int(c.x - cx + off), int(c.y) - DOCK_Y),
		"t": into, "level": mini(level, 16), "nudge": _rig_nudge(d.get("rig", "glide"), into)}

## A berth layer with only `level` of each 4x4 Bayer cell showing (16: all),
## so it dissolves in and out in palette pixels, like the sky's wipe.
var _dissolve := {}
func _dock_tex(n: String, level: int) -> Texture2D:
	var t := _space(n)
	if t == null or level >= 16:
		return t
	var k := "%s@%d" % [n, level]
	if not _dissolve.has(k):
		if _dissolve.size() > 64:
			_dissolve.clear()
		var img := t.get_image()
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				if BAYER[(y % 4) * 4 + x % 4] >= level:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
		_dissolve[k] = ImageTexture.create_from_image(img)
	return _dissolve[k]

func _draw_dock(d: Dictionary, part: String) -> void:
	var n := "dock_%s%s" % [d.port, part]
	var t := _dock_tex(n, d.level)
	if t == null:
		return
	var at: Vector2i = d.at
	draw_texture(t, Vector2(at))
	# the moving parts only once the berth is whole
	var m := _motion(RoomView.painting_key(_space(n).resource_path)) if d.level >= 16 else null
	if m:
		m.state["docked"] = docked
		m.state["docking"] = not docked and d.t > 0.0
		m.state["dock_t"] = d.t
		m.tick()
		m.draw(self, at)
		m.draw(self, at, "front")

func _figure(at: Vector2i, who: String) -> void:
	var x := at.x - 2
	var y := at.y - 2
	# a dark halo so 5 px people read on any floor
	var shape: Array = ROBOT if who == "robot" else HAND
	for j in shape.size():
		for i in shape[j].length():
			if shape[j][i] != ".":
				draw_rect(Rect2(x + i - 1, y + j - 1, 3, 3), Pal.VOID)
	if who == "robot":
		for j in ROBOT.size():
			var row: String = ROBOT[j]
			for i in row.length():
				var ch := row[i]
				var col: Color
				match ch:
					"#": col = Pal.ASH if j == 0 else Pal.PEWTER
					"c": col = Pal.CYAN
					"x": col = Pal.IRON
					_: continue
				draw_rect(Rect2(x + i, y + j, 1, 1), col)
		return
	var hair := Pal.CHESTNUT
	var skin := Pal.PEACH
	var cloth := Pal.ORANGE if who == "you" else Pal.BONE
	var lit := Pal.CREAM if who == "you" else Pal.PALE
	for j in HAND.size():
		var row: String = HAND[j]
		for i in row.length():
			var col: Color
			match row[i]:
				"h": col = hair
				"s": col = skin
				"O", "a": col = cloth
				"o": col = lit
				_: continue
			draw_rect(Rect2(x + i, y + j, 1, 1), col)
	if who == "you":
		draw_rect(Rect2(x + 1, y - 3, 3, 1), Pal.GOLD)
		draw_rect(Rect2(x + 2, y - 2, 1, 1), Pal.GOLD)
