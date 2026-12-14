class_name HoistBoard
extends Control
## The Cargo station's lift bay: the hold side-on, the crates, the waiting
## tier under the floor grille and the lift clock between. Drag a crate
## sideways (it stops where it would hit something; the floor it can reach
## is lit, a dashed outline shows where it will come to rest and a pale band
## marks the tiers that would go). Or tap a crate, then tap the open floor in
## its tier. The screen owns time and the action log; this draws, animates
## and reports.

signal slide_requested(id: int, x: int)
signal refused(why: String)

const RIM := 3
const GAP := 5               # between the hold floor and the waiting tier
const SLOP := 3.0

# a crate's colour is its length (Logjam's lesson from Keystone), plus gold,
# the sling and ballast
const LEN_COL := {1: "STONE", 2: "COBALT", 3: "RUST", 4: "MOSS"}

var s: Hoist
var cell := 16
var enabled := true
var picked := -1                  # tapped crate waiting for a target
var _drag := {}                   # {id, start, x0, off, moved}
var _dy := {}                     # id -> shown y (eases to the real one)
var _dx := {}                     # id -> shown x
var _ghosts: Array = []           # {b, t, kind: "lift"|"wash"|"grab"}
var _flash := {}                  # row -> seconds left
var _shake := {}                  # id -> seconds left
var _t := 0.0
var _rise := 0.0                  # 1 -> 0 as a new tier comes up

func bind(engine: Hoist) -> void:
	s = engine
	custom_minimum_size = Vector2(width(), height())
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	_dy.clear()
	_dx.clear()
	for b in s.bars:
		_dy[int(b.id)] = float(b.y)
		_dx[int(b.id)] = float(b.x)
	queue_redraw()

func width() -> int:
	return RIM * 2 + cell * (s.w if s else 8)

func height() -> int:
	return RIM * 2 + cell * ((s.h if s else 10) + 1) + GAP

func floor_y() -> int:
	return RIM + cell * s.h

## Pixel top-left of a hold cell (x, y) (y may be fractional while falling).
func cell_px(x: float, y: float) -> Vector2:
	return Vector2(RIM + x * cell, RIM + y * cell)

func busy() -> bool:
	if not _ghosts.is_empty() or _rise > 0.0:
		return true
	for b in s.bars:
		if absf(float(_dy.get(int(b.id), b.y)) - float(b.y)) > 0.05:
			return true
	return false

func on_events(ev: Array) -> void:
	for e in ev:
		match e.t:
			"clear":
				for r in e.rows:
					_flash[int(r)] = 0.35
				for b in e.gone:
					_ghosts.append({"b": b, "t": 0.0, "kind": "lift"})
			"strike":
				for b in e.gone:
					_ghosts.append({"b": b, "t": 0.0, "kind": "grab"})
			"batch":
				for b in e.gone:
					_ghosts.append({"b": b, "t": 0.0, "kind": "wash"})
			"rise":
				_rise = 1.0
				for b in e.add:
					_dy[int(b.id)] = float(s.h)
					_dx[int(b.id)] = float(b.x)
	picked = -1
	queue_redraw()

func shake(id: int) -> void:
	_shake[id] = 0.22

func _process(d: float) -> void:
	_t += d
	if s == null:
		return
	_rise = maxf(0.0, _rise - d * 5.0)
	for b in s.bars:
		var id := int(b.id)
		var y := float(_dy.get(id, b.y))
		var ty := float(b.y)
		if y > ty:
			y = maxf(ty, y - d * 14.0)       # the lift pushes up
		elif y < ty:
			y = minf(ty, y + d * 22.0)       # crates drop faster
		_dy[id] = y
		if _drag.is_empty() or int(_drag.id) != id:
			var x := float(_dx.get(id, b.x))
			_dx[id] = move_toward(x, float(b.x), d * 30.0)
	for g in _ghosts:
		g.t += d
	_ghosts = _ghosts.filter(func(g): return g.t < 0.6)
	for k in _flash.keys():
		_flash[k] -= d
		if _flash[k] <= 0.0:
			_flash.erase(k)
	for k in _shake.keys():
		_shake[k] -= d
		if _shake[k] <= 0.0:
			_shake.erase(k)
	queue_redraw()

# --- input -------------------------------------------------------------------
func _bar_at(p: Vector2) -> Dictionary:
	var x := floori((p.x - RIM) / cell)
	var y := floori((p.y - RIM) / cell)
	for b in s.bars:
		if int(b.y) == y and x >= int(b.x) and x < int(b.x) + int(b.len):
			return b
	return {}

func _gui_input(e: InputEvent) -> void:
	if s == null:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_press(e.position)
		else:
			_release(e.position)
		accept_event()
	elif e is InputEventMouseMotion and not _drag.is_empty():
		var dx: float = e.position.x - _drag.start.x
		if absf(dx) >= SLOP:
			_drag.moved = true
		var b := s.bar(int(_drag.id))
		if b.is_empty():
			_drag = {}
			return
		var r := s.slide_range(b)
		_dx[int(b.id)] = clampf(float(_drag.x0) + dx / cell, float(r[0]), float(r[1]))
		accept_event()

func _press(p: Vector2) -> void:
	_drag = {}
	if not enabled or busy():
		return
	var b := _bar_at(p)
	if b.is_empty():
		# a tap on open floor: slide the picked crate there, if it can go
		if picked >= 0:
			_tap_target(p)
		return
	if int(b.k) == Hoist.BALLAST:
		shake(int(b.id))
		refused.emit("Ballast is bolted down")
		return
	var r := s.slide_range(b)
	if r[0] == r[1]:
		shake(int(b.id))
		refused.emit("Hemmed in")
		return
	_drag = {"id": int(b.id), "start": p, "x0": float(b.x), "moved": false}

func _release(_p: Vector2) -> void:
	if _drag.is_empty():
		return
	var id := int(_drag.id)
	var b := s.bar(id)
	var moved: bool = _drag.moved
	_drag = {}
	if b.is_empty():
		return
	var to := roundi(float(_dx.get(id, b.x)))
	if moved and to != int(b.x):
		slide_requested.emit(id, to)
	elif not moved:
		picked = -1 if picked == id else id
	_dx[id] = float(b.x) if to == int(b.x) or not moved else _dx[id]

func _tap_target(p: Vector2) -> void:
	var b := s.bar(picked)
	if b.is_empty():
		picked = -1
		return
	var x := floori((p.x - RIM) / cell)
	var y := floori((p.y - RIM) / cell)
	if y != int(b.y):
		picked = -1
		return
	var r := s.slide_range(b)
	# land so the crate covers the tapped bay, as near as it can
	var to := clampi(x - (int(b.len) - 1) if x > int(b.x) else x, r[0], r[1])
	if to != int(b.x):
		_dx[picked] = float(b.x)
		slide_requested.emit(picked, to)
	picked = -1

# --- drawing -------------------------------------------------------------------
func _c(n: String) -> Color:
	return Pal.named(n)

func _draw() -> void:
	if s == null:
		return
	var W := width()
	var fy := floor_y()
	# the hold: dark well, faint bay ribs, the hatch line at the top
	draw_rect(Rect2(0, 0, W, fy + RIM), Pal.SOOT)
	for x in s.w + 1:
		draw_rect(Rect2(RIM + x * cell - (1 if x == s.w else 0), RIM, 1, s.h * cell), Color(Pal.CHAR, 1.0) if x % 2 == 0 else Pal.SOOT)
	for y in range(1, s.h):
		for x in s.w:
			draw_rect(Rect2(RIM + x * cell + cell / 2, RIM + y * cell, 1, 1), Pal.CHAR)
	var danger := s.height() >= s.h - 2
	var hatch_c := Pal.RED if danger and int(_t * 3.0) % 2 == 0 else Pal.EMBER
	for x in range(RIM, W - RIM, 4):
		draw_rect(Rect2(x, 1, 2, 1), hatch_c if danger else Pal.MUSTARD)
		draw_rect(Rect2(x + 2, 1, 2, 1), Pal.CHAR)
	if danger:
		draw_rect(Rect2(RIM, RIM, s.w * cell, cell * 2), Color(Pal.CRIMSON, 0.18))
	# tiers about to go
	for r in _flash:
		var a := clampf(float(_flash[r]) / 0.35, 0.0, 1.0)
		draw_rect(Rect2(RIM, RIM + int(r) * cell, s.w * cell, cell), Color(Pal.CREAM, 0.5 * a))
	# where the dragged crate can go, and what it would do
	var prev := {}
	var drag_b := {}
	if not _drag.is_empty() and _drag.moved:
		drag_b = s.bar(int(_drag.id))
	elif picked >= 0:
		drag_b = s.bar(picked)
	if not drag_b.is_empty():
		var r := s.slide_range(drag_b)
		draw_rect(Rect2(RIM + r[0] * cell, RIM + int(drag_b.y) * cell, (r[1] - r[0] + int(drag_b.len)) * cell, cell), Color(Pal.SEAFOAM, 0.18))
		if not _drag.is_empty():
			var to := roundi(float(_dx.get(int(drag_b.id), drag_b.x)))
			if to != int(drag_b.x):
				prev = s.preview(int(drag_b.id), to)
				prev["x"] = to
				prev["len"] = int(drag_b.len)
	if not prev.is_empty():
		for r in prev.rows:
			draw_rect(Rect2(RIM, RIM + int(r) * cell, s.w * cell, cell), Color(Pal.CREAM, 0.22))
	# the crates
	for b in s.bars:
		var id := int(b.id)
		var x := float(_dx.get(id, b.x))
		var y := float(_dy.get(id, b.y))
		var p := cell_px(x, y)
		if _shake.has(id):
			p.x += (1 if int(_t * 40.0) % 2 == 0 else -1)
		if y < -0.01:
			continue
		_crate(p, int(b.len), int(b.k), id == picked or (not _drag.is_empty() and int(_drag.id) == id))
	if not prev.is_empty() and int(prev.y) != int(drag_b.y):
		_dashed(Rect2(cell_px(float(prev.x), float(prev.y)), Vector2(int(prev.len) * cell, cell)))
	# crates leaving: lifted out by the crane, grabbed, or washed away
	for g in _ghosts:
		var b: Dictionary = g.b
		var q := clampf(g.t / 0.6, 0.0, 1.0)
		var p := cell_px(float(b.x), float(b.y))
		match g.kind:
			"lift": p.y -= q * q * cell * 3.0
			"grab": p.y -= q * cell * 5.0
			"wash": p.x += (q * q * cell * 6.0) * (1 if int(b.x) >= s.w / 2 else -1)
		if p.y + cell < 0:
			continue
		var m := Color(1, 1, 1, 1.0 - q)
		draw_set_transform(Vector2.ZERO)
		_crate(p, int(b.len), int(b.k), false, m)
		if g.kind == "grab":
			draw_rect(Rect2(p.x + int(b.len) * cell / 2.0 - 1, 0, 2, maxf(0.0, p.y)), Color(Pal.STEEL, 1.0 - q))
	# the floor grille, the lift clock, the waiting tier
	draw_rect(Rect2(0, fy + RIM, W, GAP), Pal.GUNMETAL)
	for x in range(1, W - 1, 3):
		draw_rect(Rect2(x, fy + RIM + 1, 2, 1), Pal.IRON)
	var frac := clampf(s.clock / maxf(0.1, s.think), 0.0, 1.0)
	var bar_c := Pal.RED if s.clock < 4.0 and not s.fresh else (Pal.STEEL if s.fresh else Pal.MUSTARD)
	draw_rect(Rect2(RIM, fy + RIM + 2, roundi((W - RIM * 2) * frac), 2), bar_c)
	var ny := fy + RIM + GAP
	draw_rect(Rect2(0, ny, W, cell + RIM), Pal.CHAR)
	var off := _rise * cell
	for u in s.next:
		_crate(Vector2(RIM + int(u.x) * cell, ny + off), int(u.len), int(u.k), false, Color(1, 1, 1, 0.55))

func _dashed(r: Rect2) -> void:
	var c := Pal.CREAM
	for x in range(int(r.position.x), int(r.end.x), 2):
		draw_rect(Rect2(x, r.position.y, 1, 1), c)
		draw_rect(Rect2(x, r.end.y - 1, 1, 1), c)
	for y in range(int(r.position.y), int(r.end.y), 2):
		draw_rect(Rect2(r.position.x, y, 1, 1), c)
		draw_rect(Rect2(r.end.x - 1, y, 1, 1), c)

## One crate at p: len bays, kind k. Planks, a seam at each bay, a top
## highlight. Gold crates carry a tag, slings a rope cradle, ballast rivets.
func _crate(p: Vector2, ln: int, k: int, hot: bool, mod := Color(1, 1, 1, 1)) -> void:
	p = p.floor()
	var w := ln * cell - 1
	var hh := cell - 1
	var base := "GOLD" if k == Hoist.KEY else ("CRIMSON" if k == Hoist.SLING else ("PEWTER" if k == Hoist.BALLAST else String(LEN_COL[clampi(ln, 1, 4)])))
	var face := _c(base) * mod
	var dark := _c(Pal.darker(base)) * mod
	var light := _c(Pal.lighter(base)) * mod
	var edge := Pal.VOID * mod
	draw_rect(Rect2(p, Vector2(w, hh)), edge)
	draw_rect(Rect2(p + Vector2(1, 1), Vector2(w - 2, hh - 2)), face)
	draw_rect(Rect2(p + Vector2(1, 1), Vector2(w - 2, 1)), light)
	draw_rect(Rect2(p + Vector2(1, hh - 2), Vector2(w - 2, 1)), dark)
	if k == Hoist.BALLAST:
		for q in [Vector2(3, 3), Vector2(w - 5, 3), Vector2(3, hh - 5), Vector2(w - 5, hh - 5)]:
			draw_rect(Rect2(p + q, Vector2(2, 2)), dark)
			draw_rect(Rect2(p + q, Vector2(1, 1)), light)
		draw_rect(Rect2(p + Vector2(w / 2 - 1, 4), Vector2(2, hh - 8)), dark)
	else:
		# planks: a seam at every bay, a slat line through the middle
		for i in range(1, ln):
			draw_rect(Rect2(p.x + i * cell - 1, p.y + 1, 1, hh - 2), dark)
		draw_rect(Rect2(p + Vector2(1, hh / 2), Vector2(w - 2, 1)), dark)
		if k == Hoist.KEY:
			# the manifest tag: a cream card with a brass eyelet
			var tx := p.x + floori(w / 2.0) - 3
			draw_rect(Rect2(tx, p.y + 3, 7, 6), Pal.UMBER * mod)
			draw_rect(Rect2(tx + 1, p.y + 4, 5, 4), Pal.CREAM * mod)
			draw_rect(Rect2(tx + 3, p.y + 4, 1, 1), Pal.BRASS * mod)
			draw_rect(Rect2(tx + 2, p.y + 6, 3, 1), Pal.UMBER * mod)
			if int(_t * 2.0) % 4 == 0:
				draw_rect(Rect2(p + Vector2(2, 2), Vector2(1, 1)), Pal.IVORY * mod)
		elif k == Hoist.SLING:
			# a rope cradle with its lifting ring
			var rope := Pal.BONE * mod
			for i in w - 4:
				var yy := 3 + absi((i % 8) - 4) / 2
				draw_rect(Rect2(p.x + 2 + i, p.y + yy, 1, 1), rope)
			draw_rect(Rect2(p.x + w / 2 - 1, p.y + 1, 3, 2), Pal.STEEL * mod)
	if hot:
		draw_rect(Rect2(p - Vector2(1, 1), Vector2(w + 2, 1)), Pal.CREAM)
		draw_rect(Rect2(p + Vector2(-1, hh), Vector2(w + 2, 1)), Pal.CREAM)
		draw_rect(Rect2(p - Vector2(1, 1), Vector2(1, hh + 2)), Pal.CREAM)
		draw_rect(Rect2(p + Vector2(w, -1), Vector2(1, hh + 2)), Pal.CREAM)
