class_name HoistDemos
extends RefCounted
## Help-book demos for Cargo (Hoist): real Hoist rules on small bays laid out
## by hand, drawn by the real HoistBoard.

## A bay laid out by hand, 8 wide. rows: strings, top first, one char a bay:
##   .  open floor
##   a-z  a crate (a run of the same letter is one crate)
##   A-Z  a gold crate (likewise)
##   *  a sling          #  ballast
## nxt: the waiting tier in the same code ("" for none).
static func bay(rows: Array, nxt := "", rise := false) -> Hoist:
	var s := Hoist.new()
	s.p = HoistCurve.params(1)
	s.rs = 77
	s.w = 8
	s.h = rows.size()
	s.think = 999.0
	s.clock = 999.0
	s.fresh = true
	s.no_rise = not rise
	var gold := 0
	for y in s.h:
		for u in _units(String(rows[y])):
			u["id"] = s.next_id
			u["y"] = y
			s.next_id += 1
			s.bars.append(u)
			if int(u.k) == Hoist.KEY:
				gold += 1
	s.next = _units(nxt) if nxt != "" else []
	s.sizes = [maxi(1, gold)]
	s.keys_total = maxi(1, gold)
	s.keys_left = s.keys_total
	s.batch_left = s.keys_total
	return s

static func _units(row: String) -> Array:
	var out := []
	var x := 0
	while x < row.length():
		var ch := row[x]
		if ch == ".":
			x += 1
			continue
		var n := 1
		if ch != "*" and ch != "#":
			while x + n < row.length() and row[x + n] == ch:
				n += 1
		var k := Hoist.CRATE
		if ch == "*":
			k = Hoist.SLING
		elif ch == "#":
			k = Hoist.BALLAST
		elif ch == ch.to_upper():
			k = Hoist.KEY
		out.append({"x": x, "len": n, "k": k})
		x += n
	return out

static func _board(d: HelpDemo, s: Hoist) -> HoistBoard:
	var b := HoistBoard.new()
	b.bind(s)
	b.enabled = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.centre(b)
	return b

## Centre of bay (x, y) in demo pixels.
static func _at(b: HoistBoard, x: float, y: int) -> Vector2:
	return b.position + b.cell_px(x, y) + Vector2(b.cell, b.cell) / 2.0

## The finger drags crate `id` (at bay x, tier y, len) to bay `to`.
static func _slide(d: HelpDemo, b: HoistBoard, s: Hoist, id: int, to: int, at: float) -> void:
	var c := s.bar(id)
	var from := _at(b, float(c.x) + (int(c.len) - 1) / 2.0, int(c.y))
	var dest := _at(b, float(to) + (int(c.len) - 1) / 2.0, int(c.y))
	d.drag(from, dest, at, 0.5)
	d.at(at + 0.05, func(): b._drag = {"id": id, "start": from, "x0": float(c.x), "moved": true})
	var x0 := float(c.x)
	d.tick = func(dd: HelpDemo, _dt: float):
		if not b._drag.is_empty() and dd.t < at + 0.5:
			var q := clampf((dd.t - at) / 0.5, 0.0, 1.0)
			b.show_x(id, lerpf(x0, float(to), q))
	d.at(at + 0.5, func():
		b._drag = {}
		b.show_x(id, float(to))
		b.on_events(s.move(id, to)))

static func make(id: String) -> HelpDemo:
	var d := HelpDemo.new(Vector2(136, 136))
	match id:
		"slide": d.setup = _slide_demo
		"tier": d.setup = _tier
		"gold": d.setup = _gold
		"lift": d.setup = _lift
		"chain": d.setup = _chain
		"sling": d.setup = _sling
		"ballast": d.setup = _ballast
		"five": d.setup = func(dd): _batch(dd, 5)
		"six": d.setup = func(dd): _batch(dd, 6)
		_: d.setup = _slide_demo
	return d

# Drag a crate along its tier; with nothing under it, it drops.
static func _slide_demo(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := bay([
		"........",
		"........",
		"........",
		"...e....",
		"aaa..ccc",
		"bbb.dddd"])
	var b := _board(d, s)
	_slide(d, b, s, 1, 4, 1.2)
	d.leave(2.2)

# Fill a tier wall to wall and the crane lifts it out.
static func _tier(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := bay([
		"........",
		"........",
		"........",
		"..ff....",
		"...e....",
		"aaaa.ccc"])
	var b := _board(d, s)
	_slide(d, b, s, 2, 4, 1.2)
	d.at(1.9, func(): d.set_meta("say", "TIER LIFTED"))
	d.leave(2.2)

# Gold crates are her manifest: clear their tier to move them.
static func _gold(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := bay([
		"........",
		"........",
		"........",
		"........",
		"....e...",
		"AAA.bbcc"])
	var b := _board(d, s)
	_slide(d, b, s, 1, 3, 1.2)
	d.at(1.9, func(): d.set_meta("say", "GOLD CRATE MOVED"))
	d.leave(2.2)

# Every move, the lift brings the waiting tier up.
static func _lift(d: HelpDemo) -> void:
	d.loop = 6.5
	var s := bay([
		"........",
		"........",
		"........",
		"........",
		"..e.....",
		"aa..bbbb"], "ccc.dddd", true)
	s.think = 3.0
	s.clock = 3.0
	var b := _board(d, s)
	_slide(d, b, s, 1, 3, 1.2)
	d.at(2.0, func(): d.set_meta("say", "THE LIFT COMES UP"))
	d.leave(2.2)

# A second clear in one move: the crane grabs the lowest gold crate too.
static func _chain(d: HelpDemo) -> void:
	d.loop = 6.5
	var s := bay([
		"........",
		"........",
		"........",
		"GGfe....",
		"aaaa.bbb",
		"cc.ddddd"])
	var b := _board(d, s)
	_slide(d, b, s, 3, 4, 1.2)
	d.at(2.0, func(): d.set_meta("say", "CHAIN x2 · CRANE GRABS GOLD"))
	d.leave(2.2)

# A sling takes the tiers above and below with it.
static func _sling(d: HelpDemo) -> void:
	d.loop = 6.5
	var s := bay([
		"........",
		"........",
		"dddd.g..",
		"a*bb.ccc",
		"ee.fff.."])
	var b := _board(d, s)
	_slide(d, b, s, 2, 4, 1.2)
	d.at(2.0, func(): d.set_meta("say", "SLING · THREE TIERS"))
	d.leave(2.2)

# Ballast won't slide: it drops, and goes with its tier.
static func _ballast(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := bay([
		"........",
		"........",
		"........",
		"..#.....",
		"aaa.bb.c",
		"dddd.eee"])
	var b := _board(d, s)
	var p := _at(b, 2, 3)
	d.tap_at(p, 1.2)
	d.at(1.2, func():
		b.shake(1)
		d.set_meta("say", "BOLTED DOWN"))
	d.leave(2.0)

static func _batch(d: HelpDemo, n: int) -> void:
	d.loop = 5.5
	var rows := ["........", "........", "........", "........", "aa.AA.bb", "AAA.cc.d"]
	var s := bay(rows)
	_board(d, s)
	d.set_meta("say", "%d GOLD CRATES A BATCH" % n)
