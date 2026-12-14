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
##   ms     frame time, or a list of times per frame (holds)
##   every  [min, max] seconds between passes, for now_and_then
##   when   {key: value, ...} state it needs; all must match (no key: always)
##   clock  a shared clock's name: props on the same clock keep in step
##          (alert lamps pulse together); without one each prop gets its
##          own phase so nothing blinks in unison
##   layer  "back" (behind people, the default) or "front" (over them)
##   rest   frame shown between passes (default 0); -1 shows nothing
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
		if str(v) != str(w[k]):
			return false
	return true

## Which frame a prop shows at time t (-1: nothing).
func frame_at(p: Dictionary, t: float) -> int:
	if not active(p):
		return -1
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

## Advance to time t; true when anything on screen changed.
func tick(t := -1.0) -> bool:
	if t < 0.0:
		t = now()
	var changed := false
	for i in props.size():
		var f := frame_at(props[i], t)
		if _shown.get(i, -2) != f:
			_shown[i] = f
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
		var r := Rect2(src[0] + f * sz[0], src[1], sz[0], sz[1])
		ci.draw_texture_rect_region(texture, Rect2(o.x + at[0], o.y + at[1], sz[0], sz[1]), r)

func has_layer(layer: String) -> bool:
	for p in props:
		if p.get("layer", "back") == layer:
			return true
	return false
