class_name BurnBoard
extends Control
## Draws the Engine's conduit and the burn running through it, and turns a
## section on finger down (Scurry v2: nothing waits for the finger to lift,
## and nothing marks where the conduit ahead leads; reading it is the game).
## The screen owns time and the action log; this only draws the engine's
## state and reports taps.

signal tap_requested(cell: int)

## Section size and the well's rim: the help book keeps BurnArt's 23 and a
## 3px rim; the station's board is set bigger (set_cell).
var C := BurnArt.CELL
var RIM := 3

var s: Burn
var enabled := true
var lead_max := 4.0
var _fx := {}          # cell -> {kind, t}
var _shake := {}       # cell -> seconds left
var _crash := {}       # {c, dir, t}
var _clock := 0.0
var pick := -1         # the first section picked for a swap
var arming := false    # a swap is armed: taps pick sections, not turn them

func side_w() -> int:
	return RIM * 2 + C * (s.w if s else 7)

func side_h() -> int:
	return RIM * 2 + C * (s.h if s else 7)

func set_cell(c: int, rim: int) -> void:
	C = c
	RIM = rim
	if s:
		custom_minimum_size = Vector2(side_w(), side_h())
		size = custom_minimum_size

func bind(engine: Burn) -> void:
	s = engine
	lead_max = maxf(0.1, s.lead)
	custom_minimum_size = Vector2(side_w(), side_h())
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func cell_pos(i: int) -> Vector2i:
	return Vector2i(RIM + (i % s.w) * C, RIM + (i / s.w) * C)

## Effects for engine events (from the screen, as it advances time).
func on_events(ev: Array) -> void:
	for e in ev:
		match e.t:
			"fresh":
				_fx[e.c] = {"kind": "fresh", "t": 0.0}
			"enter":
				if e.crumb or e.crossing:
					_fx[e.c] = {"kind": "spark", "t": 0.0}
			"trip":
				_fx[e.c] = {"kind": "trip", "t": 0.0}
				lead_max = maxf(0.1, s.lead)
			"crash":
				_crash = {"c": e.c, "dir": e.dir, "t": 0.0}
			"swap_got":
				_fx[e.c] = {"kind": "spark", "t": 0.0}

## Two sections just traded places.
func swapped(a: int, b: int) -> void:
	_fx[a] = {"kind": "swap", "t": 0.0}
	_fx[b] = {"kind": "swap", "t": 0.0}

func refused(cell: int) -> void:
	_shake[cell] = 0.18

func _process(d: float) -> void:
	_clock += d
	for k in _fx.keys():
		_fx[k].t += d
		if _fx[k].t > 0.6:
			_fx.erase(k)
	for k in _shake.keys():
		_shake[k] -= d
		if _shake[k] <= 0.0:
			_shake.erase(k)
	if not _crash.is_empty():
		_crash.t += d
	queue_redraw()

func _draw() -> void:
	if s == null:
		return
	# the well: a deep soot recess with a dark bezel
	draw_rect(Rect2(0, 0, side_w(), side_h()), Pal.VOID)
	draw_rect(Rect2(1, 1, side_w() - 2, side_h() - 2), Pal.SOOT)
	# which runs are hot, and which are cooling (about to let go)
	var hot := {}
	var cool := {}
	var n := s.trail.size()
	var cooling := s.trail_max - n <= 2 and s.trail_max < 900
	for i in n:
		var v: Dictionary = s.trail[i]
		var bit := 1 << int(v.ci)
		if cooling and i < 3:
			cool[v.c] = int(cool.get(v.c, 0)) | bit
		else:
			hot[v.c] = int(hot.get(v.c, 0)) | bit
	for i in s.cells.size():
		var t: Dictionary = s.cells[i]
		var p := cell_pos(i)
		if _shake.has(i):
			p.x += 1 if int(_shake[i] * 40) % 2 == 0 else -1
		var pop := 0
		if _fx.has(i) and _fx[i].kind == "fresh" and _fx[i].t < 0.12:
			pop = 1
		var hb := int(hot.get(i, 0))
		if t.k == "E":
			hb = (1 + int(_clock * 3.0) % 2) if s.port_open() else 0
		var tex := BurnArt.tile(t.k, int(t.r), hb, int(cool.get(i, 0)), bool(t.bolt), C)
		if pop:
			draw_texture_rect(tex, Rect2(p + Vector2i(1, 1), Vector2i(C - 2, C - 2)), false)
		else:
			draw_texture(tex, p)
		if t.crumb:
			var glow := int(_clock * 2.0) % 2 == 0
			draw_texture(BurnArt.cell_sprite(glow), p + Vector2i((C - 8) / 2 + 1, (C - 10) / 2 + 1))
		if t.get("swap", 0):
			draw_texture(BurnArt.swap_sprite(int(_clock * 2.0) % 2 == 0), p + Vector2i((C - 10) / 2 + 1, (C - 10) / 2 + 1))
		if arming and Burn.can_swap(t):
			_corners(p, Pal.TEAL if i != pick else Pal.CYAN)
		if i == pick:
			_frame(p, Pal.CYAN if int(_clock * 6.0) % 2 == 0 else Pal.ICE)
		if _fx.has(i):
			_effect(p, _fx[i])
	_head()
	if s.state == "wait" or s.state == "hold":
		_ring()
	if not _crash.is_empty():
		_smoke()

## The burn itself: a plasma bead at its place in its section. Boosting, it
## trails sparks.
func _head() -> void:
	if s.state == "lost" and not _crash.is_empty() and _crash.t > 0.5:
		return
	var sp := Burn.spot(int(s.run.from), int(s.run.to), clampf(float(s.run.p), 0.0, 1.0))
	var base := cell_pos(int(s.run.c))
	var c := Vector2i(base.x + floori(sp.x * C) - 1, base.y + floori(sp.y * C) - 1)
	var flick := int(_clock * 12.0) % 2
	if s.dash:
		var back := Vector2(-cos(sp.z), -sin(sp.z))
		for k in [3, 6, 9]:
			var q: Vector2 = Vector2(c) + back * float(k)
			draw_rect(Rect2(Vector2i(q), Vector2i(2, 2) if k < 9 else Vector2i(1, 1)), Pal.GOLD if k < 6 else Pal.ORANGE)
	# a white-hot bead with a dark rim, so it reads against its own glowing trail
	var bead := [
		".sss.",
		"sgcgs",
		"scbcs",
		"sgcgs",
		".sss.",
	]
	var key := {"s": Pal.SOOT, "g": Pal.GOLD, "c": Pal.CREAM if flick == 0 else Pal.YELLOW, "b": Pal.BONE}
	for j in 5:
		for i in 5:
			var ch: String = bead[j][i]
			if ch != ".":
				draw_rect(Rect2(c.x - 1 + i, c.y - 1 + j, 1, 1), key[ch])
	if flick == 0:
		for d in [Vector2i(1, -3), Vector2i(-3, 1), Vector2i(5, 1), Vector2i(1, 5)]:
			draw_rect(Rect2(c + d, Vector2i(1, 1)), Pal.CREAM)

## While the burn waits (or holds after a breaker trip): a ring of studs
## round the socket that go dark as the time runs out. Tap the socket to aim.
func _ring() -> void:
	var p := cell_pos(int(s.run.c)) + Vector2i(C / 2, C / 2)
	var k := clampf(s.lead / lead_max, 0.0, 1.0)
	var studs := 12
	var lit := ceili(k * studs)
	for i in studs:
		var a := -PI / 2 + TAU * i / studs
		var q := Vector2i(roundi(p.x + cos(a) * (C / 2 - 1.0)) - 1, roundi(p.y + sin(a) * (C / 2 - 1.0)) - 1)
		draw_rect(Rect2(q, Vector2i(2, 2)), (Pal.RED if s.state == "hold" else Pal.CREAM) if i < lit else Pal.SOOT)

## Marks on a section a swap can move: a pixel L in each corner.
func _corners(p: Vector2i, c: Color) -> void:
	var e := C - 3
	for q in [Vector2i(1, 1), Vector2i(e, 1), Vector2i(1, e), Vector2i(e, e)]:
		var dx := 1 if q.x == 1 else -1
		var dy := 1 if q.y == 1 else -1
		draw_rect(Rect2(p + q, Vector2i(1, 1)), c)
		draw_rect(Rect2(p + q + Vector2i(dx, 0), Vector2i(1, 1)), c)
		draw_rect(Rect2(p + q + Vector2i(0, dy), Vector2i(1, 1)), c)

func _frame(p: Vector2i, c: Color) -> void:
	draw_rect(Rect2(p, Vector2i(C, 2)), c)
	draw_rect(Rect2(p + Vector2i(0, C - 2), Vector2i(C, 2)), c)
	draw_rect(Rect2(p, Vector2i(2, C)), c)
	draw_rect(Rect2(p + Vector2i(C - 2, 0), Vector2i(2, C)), c)

func _effect(p: Vector2i, fx: Dictionary) -> void:
	var t: float = fx.t
	match fx.kind:
		"swap":
			if int(t * 16.0) % 2 == 0:
				_frame(p, Pal.CYAN)
		"spark":
			var r := int(t * 30.0)
			for d in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
				draw_rect(Rect2(p + Vector2i(C / 2, C / 2) + d * r, Vector2i(1, 1)), Pal.YELLOW if r < 6 else Pal.GOLD)
		"trip":
			if int(t * 16.0) % 2 == 0:
				draw_rect(Rect2(p, Vector2i(C, 1)), Pal.RED)
				draw_rect(Rect2(p + Vector2i(0, C - 1), Vector2i(C, 1)), Pal.RED)
				draw_rect(Rect2(p, Vector2i(1, C)), Pal.RED)
				draw_rect(Rect2(p + Vector2i(C - 1, 0), Vector2i(1, C)), Pal.RED)

## A flame-out: the burn sputters into soot at the dead end.
func _smoke() -> void:
	var base := cell_pos(int(_crash.c)) + Vector2i(C / 2, C / 2)
	var dv := Vector2i(Burn.DX[_crash.dir], Burn.DY[_crash.dir]) * (C / 2)
	var c := base + dv
	var t: float = _crash.t
	for i in 5:
		var a := TAU * i / 5.0 + t
		var r := 2.0 + t * 10.0
		var q := Vector2i(roundi(c.x + cos(a) * r), roundi(c.y + sin(a) * r - t * 6.0))
		draw_rect(Rect2(q, Vector2i(3, 3) if t < 0.6 else Vector2i(2, 2)), Pal.ASH if i % 2 else Pal.STONE)
	if t < 0.3:
		draw_rect(Rect2(c - Vector2i(2, 2), Vector2i(5, 5)), Pal.FLARE)

# --- input -------------------------------------------------------------------------
func _cell_at(pt: Vector2) -> int:
	var x := floori((pt.x - RIM) / C)
	var y := floori((pt.y - RIM) / C)
	if x < 0 or y < 0 or x >= s.w or y >= s.h:
		return -1
	return y * s.w + x

func _gui_input(e: InputEvent) -> void:
	if s == null or not enabled:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		var c := _cell_at(e.position)
		if c >= 0:
			tap_requested.emit(c)
		accept_event()
