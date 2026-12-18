class_name Motion
extends RefCounted
## The motion layer (docs/animation.md): the few small parts of a painting
## that move, declared in a sidecar res://art/motion/<painting>.json and
## drawn over the painting. Most pixels never move.
##
## A prop is a strip of equal frames in the sidecar's texture, laid over the
## painting at `at` (painting pixels; transparent pixels let the painting
## show through). Each prop says, as data:
##   play   "loop" | "pingpong" | "now_and_then" (one pass, then rests)
##          | "scrub": the frame comes from a 0-1 number in the state named
##          by "by" (e.g. dock_t, how far a ship is into her berth), not
##          the clock: floor(v * frames), the last frame at 1
##   ms     frame time, or a list of times per frame (holds)
##   every  [min, max] seconds between passes, for now_and_then
##   when   {key: value, ...} state it needs; all must match (no key: always)
##   clock  a shared clock's name: props on the same clock keep in step
##          (alert lamps pulse together); without one each prop gets its
##          own phase so nothing blinks in unison
##   layer  "back" (behind people, the default) or "front" (over them)
##   rest   frame shown between passes (default 0); -1 shows nothing
##   path   big, slow moves (a crane's trolley, a container carried off):
##          [{"to": [dx, dy], "ms": 3000, "hold": 2000, "len": 24}, ...] waypoints
##          from `at`, looping. The prop sits at the first waypoint, then
##          glides to each next one over its ms (eased) and waits its hold.
##          "len" crops the prop to that many rows from its top (a cable
##          paying out); "ease": "linear" for a constant speed. Parts that
##          move together share a clock.
## Variants are just props at the same spot with different `when`.
##
## State is a plain dictionary: the scene's own facts (powered, ...) over
## the global ones (Motion.world, e.g. alert). Nothing here knows what a
## state means; the art declares what reacts to what.

const DIR := "res://art/motion/%s"

## State every scene shares (e.g. {"alert": true} aboard in red alert).
static var world := {}

var texture: Texture2D
var props: Array = []
var state := {}
var _shown := {}         # prop index -> frame drawn last tick (-1: nothing)
var _shown_at := {}      # prop index -> [dx, dy, rows] for props on a path

## The motion for a painting, by its name (brassmoor_noodles, workshop), or
## null when it has none.
static func for_painting(name: String) -> Motion:
	var p := DIR % (name + ".json")
	if name == "" or not FileAccess.file_exists(p):
		return null
	var j = JSON.parse_string(FileAccess.get_file_as_string(p))
	if not (j is Dictionary):
		push_warning("motion: %s is not a JSON object" % p)
		return null
	var m := Motion.new()
	m.load_data(j)
	return m

func load_data(j: Dictionary) -> void:
	var tp: String = j.get("texture", "")
	if tp != "":
		if not tp.begins_with("res://"):
			tp = DIR % tp
		if ResourceLoader.exists(tp):
			texture = load(tp)
	props = j.get("props", [])
	for p in props:
		var ms = p.get("ms", 150)
		var n := int(p.get("frames", 1))
		var times: Array = []
		for i in n:
			times.append(float(ms[i % ms.size()] if ms is Array else ms) / 1000.0)
		p["_times"] = times
		var order := range(n)
		if p.get("play", "loop") == "pingpong" and n > 2:
			for i in range(n - 2, 0, -1):
				order.append(i)
		p["_order"] = order
		var len := 0.0
		for i in order:
			len += times[i]
		p["_len"] = maxf(len, 0.001)
		if p.has("path"):
			var pl := 0.0
			for w in p.path:
				pl += (float(w.get("ms", 0)) + float(w.get("hold", 0))) / 1000.0
			p["_path_len"] = maxf(pl, 0.001)
		var key: String = p.get("clock", "")
		p["_phase"] = 0.0 if key != "" else float(posmod(hash(str(p.get("id", ""))), 10007)) / 10007.0 * 60.0

## Seconds on the shared clock (the same in every view, so a pulse keeps
## its step when you change screens). Runs on frame time, not the wall
## clock, so movie snapshots (tools/snapshot.sh) show real motion.
static var _clock := 0.0
static var _clock_frame := -1

static func advance(d: float) -> float:
	var f := Engine.get_process_frames()
	if f != _clock_frame:
		_clock_frame = f
		_clock += d
	return _clock

static func now() -> float:
	return _clock

func active(p: Dictionary) -> bool:
	var w: Dictionary = p.get("when", {})
	for k in w:
		var v = state.get(k, world.get(k, null))
		if v == null:
			v = false
		var want = w[k]
		# JSON numbers come in as floats, the state may hold an int (wash: 3)
		if (v is int or v is float) and (want is int or want is float):
			if not is_equal_approx(float(v), float(want)):
				return false
		elif str(v) != str(want):
			return false
	return true

## Which frame a prop shows at time t (-1: nothing).
func frame_at(p: Dictionary, t: float) -> int:
	if not active(p):
		return -1
	if p.get("play", "loop") == "scrub":
		var v := clampf(float(state.get(p.get("by", ""), world.get(p.get("by", ""), 0.0))), 0.0, 1.0)
		return mini(int(v * int(p.get("frames", 1))), int(p.get("frames", 1)) - 1)
	var tt := t + float(p._phase)
	var len: float = p._len
	var order: Array = p._order
	var into := 0.0
	if p.get("play", "loop") == "now_and_then":
		# one pass somewhere inside each slot of `every` seconds; the spot in
		# the slot is fixed per prop and slot, so it needs no saved state
		var every: Array = p.get("every", [6, 14])
		var slot := maxf(float(every[1]), len + 0.1)
		var k := floori(tt / slot)
		var gap_min := minf(float(every[0]), slot - len)
		var r := float(posmod(hash("%s:%d" % [p.get("id", ""), k]), 1000)) / 1000.0
		var start := gap_min + r * (slot - len - gap_min)
		into = tt - k * slot - start
		if into < 0.0 or into >= len:
			return int(p.get("rest", 0))
	else:
		into = fposmod(tt, len)
	var times: Array = p._times
	for i in order:
		into -= times[i]
		if into < 0.0:
			return i
	return order[-1]

## Where a prop with a path is at time t: [dx, dy, rows] (rows -1: all).
func path_at(p: Dictionary, t: float) -> Array:
	var path: Array = p.get("path", [])
	if path.is_empty():
		return [0, 0, -1]
	var into := fposmod(t + float(p._phase), float(p._path_len))
	var prev: Dictionary = path[-1]
	for w in path:
		var mv := float(w.get("ms", 0)) / 1000.0
		var hold := float(w.get("hold", 0)) / 1000.0
		var a: Array = prev.get("to", [0, 0])
		var b: Array = w.get("to", [0, 0])
		var la := float(prev.get("len", -1))
		var lb := float(w.get("len", -1))
		if into < mv:
			var u := into / mv
			if p.get("ease", "smooth") != "linear":
				u = u * u * (3.0 - 2.0 * u)
			return [roundi(lerpf(a[0], b[0], u)), roundi(lerpf(a[1], b[1], u)),
				roundi(lerpf(la, lb, u)) if la >= 0.0 and lb >= 0.0 else int(lb)]
		into -= mv
		if into < hold:
			return [int(b[0]), int(b[1]), int(lb)]
		into -= hold
		prev = w
	var e: Dictionary = path[-1]
	return [int(e.to[0]), int(e.to[1]), int(e.get("len", -1))]

## Advance to time t; true when anything on screen changed.
func tick(t := -1.0) -> bool:
	if t < 0.0:
		t = now()
	var changed := false
	for i in props.size():
		var f := frame_at(props[i], t)
		var at := path_at(props[i], t) if props[i].has("path") else []
		if _shown.get(i, -2) != f or _shown_at.get(i, []) != at:
			_shown[i] = f
			_shown_at[i] = at
			changed = true
	return changed

## Draw one layer's props onto a canvas item, the painting's top-left at o.
func draw(ci: CanvasItem, o: Vector2i, layer := "back") -> void:
	if texture == null:
		return
	for i in props.size():
		var p: Dictionary = props[i]
		if p.get("layer", "back") != layer:
			continue
		var f: int = _shown.get(i, -1)
		if f < 0:
			continue
		var at: Array = p.at
		var sz: Array = p.size
		var src: Array = p.get("src", [0, 0])
		var x: int = int(at[0])
		var y: int = int(at[1])
		var h: int = int(sz[1])
		var pa: Array = _shown_at.get(i, [])
		if not pa.is_empty():
			x += int(pa[0])
			y += int(pa[1])
			if int(pa[2]) >= 0:
				h = mini(h, int(pa[2]))
			if h <= 0:
				continue
		var r := Rect2(src[0] + f * sz[0], src[1], sz[0], h)
		ci.draw_texture_rect_region(texture, Rect2(o.x + x, o.y + y, sz[0], h), r)

func has_layer(layer: String) -> bool:
	for p in props:
		if p.get("layer", "back") == layer:
			return true
	return false
