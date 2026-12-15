class_name HewBoard
extends Control
## The Mining station's grapple: the rock held in the rig's jaws, 8 x 8 blocks
## of ore. Press a block and its seam lights with its size (and the hopper
## shows what it would add); let go on it to cut. Swipe across the rock to
## turn it so that side is the low side. The screen owns time and the log;
## this draws, animates and reports.

signal cut_requested(cell: int)
signal turn_requested(dir: int)
signal refused(why: String)
## Each event as its beat starts on screen.
signal played(e: Dictionary)

const CELL := 18
const SIZE := CELL * Hew.W

## Ores: face, dark edge, light edge, and a mark so the rock reads without
## colour (Tumble's marks): copper triangle, cobalt square, malachite ring,
## gold diamond, amethyst plus, quartz dot.
const ORES := [
	["COPPER", "RUST", "PEACH"],
	["COBALT", "INDIGO", "PERIWINKLE"],
	["GREEN", "PINE", "MINT"],
	["GOLD", "BRONZE", "LEMON"],
	["AMETHYST", "GRAPE", "LILAC"],
	["CHALK", "STONE", "IVORY"],
]
const MARKS := [
	["..#...", ".###..", "#####."],
	["####", "#..#", "####"],
	[".##.", "#..#", ".##."],
	["..#..", ".###.", "..#.."],
	[".#.", "###", ".#."],
	["##", "##"],
]
const NAMES := ["COPPER", "COBALT", "MALACHITE", "GOLD", "AMETHYST", "QUARTZ"]

const T_ARC := 0.22          # the cutter traces the seam
const T_FALL := 0.20         # rubble slides to the low side
const T_OUT := 0.45          # the jaws let go and the rock drifts off
const T_IN := 0.45           # the next rock swings in
const SWIPE := 22.0

var s: Hew
var cell := CELL            # block size (help demos draw smaller)
var side := SIZE
var enabled := true
var _view := PackedInt32Array()
var _down_view := Hew.DOWN
var _q: Array = []
var _beat := {}
var _t := 0.0
var _press := -1                  # cell pressed
var _seam: Array = []             # the pressed seam's cells
var _from := Vector2.ZERO
var _swiping := false
var _shake := {}                  # cell -> seconds
var _sparks: Array = []           # {p, v, c, t}

func bind(engine: Hew) -> void:
	s = engine
	custom_minimum_size = Vector2(side, side)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	_view = s.b.duplicate()
	_down_view = s.down

func busy() -> bool:
	return not _beat.is_empty() or not _q.is_empty()

## Credit the pressed seam would add (for the hopper's pale preview).
func preview() -> int:
	return Hew.worth(_seam.size()) if _seam.size() >= 2 else 0

func pressed_size() -> int:
	return _seam.size()

func on_events(ev: Array) -> void:
	for e in ev:
		_q.append(e)
	_press = -1
	_seam = []
	if _beat.is_empty():
		_next_beat()

func shake(i: int) -> void:
	_shake[i] = 0.3

func _next_beat() -> void:
	_beat = {}
	if _q.is_empty():
		if s.live():
			_view = s.b.duplicate()
			_down_view = s.down
		return
	var e: Dictionary = _q.pop_front()
	played.emit(e)
	match String(e.t):
		"cut":
			_beat = {"e": e, "t": 0.0, "dur": T_ARC, "phase": "arc"}
			_spark(e)
		"turn":
			_down_view = int(e.dir)
			_beat = {"e": e, "t": 0.0, "dur": T_FALL, "phase": "fall", "moves": e.falls, "base": _view.duplicate()}
			_apply_moves(e.falls)
		"full", "stuck", "time":
			_beat = {"e": e, "t": 0.0, "dur": T_OUT, "phase": "out"}
		"rock":
			_view = s.b.duplicate()
			_down_view = s.down
			_beat = {"e": e, "t": 0.0, "dur": T_IN, "phase": "in"}
		_:
			_beat = {"e": e, "t": 0.0, "dur": 0.01, "phase": "none"}

## Rewrite the view by a list of [from, to] moves (made in order on a board).
func _apply_moves(moves: Array) -> void:
	var b0 := (_beat.base as PackedInt32Array) if _beat.has("base") else _view.duplicate()
	var nb := b0.duplicate()
	for m in moves:
		nb[int(m[1])] = nb[int(m[0])]
		nb[int(m[0])] = Hew.EMPTY
	_view = nb

func _process(d: float) -> void:
	_t += d
	for k in _shake.keys():
		_shake[k] = float(_shake[k]) - d
		if float(_shake[k]) <= 0.0:
			_shake.erase(k)
	for sp in _sparks:
		sp.t = float(sp.t) + d
		sp.p += sp.v * d
		sp.v.y += 260.0 * d
	_sparks = _sparks.filter(func(sp): return float(sp.t) < 0.6)
	if not _beat.is_empty():
		_beat.t = float(_beat.t) + d
		if float(_beat.t) >= float(_beat.dur):
			_end_beat()
	queue_redraw()

func _end_beat() -> void:
	var b: Dictionary = _beat
	if b.phase == "arc":
		var e: Dictionary = b.e
		var base := _view.duplicate()
		for c in e.cells:
			base[int(c)] = Hew.EMPTY
		for c in e.slag:
			base[int(c)] = Hew.EMPTY
		_view = base
		_beat = {"e": e, "t": 0.0, "dur": T_FALL, "phase": "fall", "moves": e.falls, "base": base}
		_apply_moves(e.falls)
		return
	if b.phase == "out":
		_view.fill(Hew.EMPTY)
	_next_beat()

func _spark(e: Dictionary) -> void:
	var col := _face(int(e.ore))
	var per := mini(5, int(e.n) / 2)
	for c in e.cells:
		var p := _cell_pos(int(c)) + Vector2(cell / 2.0, cell / 2.0)
		for k in per:
			var a := randf_range(-2.6, -0.5)
			_sparks.append({"p": p, "v": Vector2(cos(a), sin(a)) * randf_range(40.0, 110.0), "c": col, "t": 0.0})

# --- input ---------------------------------------------------------------------
func _cell_at(p: Vector2) -> int:
	var x := int(floor(p.x / cell))
	var y := int(floor(p.y / cell))
	if x < 0 or y < 0 or x >= Hew.W or y >= Hew.H:
		return -1
	return y * Hew.W + x

func _gui_input(e: InputEvent) -> void:
	if not enabled or s == null:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_from = e.position
			_swiping = false
			_press = _cell_at(e.position)
			_seam = []
			if _press >= 0 and not busy():
				var cells := Hew.seam_at(s.b, _press)
				_seam = cells if cells.size() >= 2 else []
		else:
			var c := _cell_at(e.position)
			if not _swiping and _press >= 0 and not busy():
				if c >= 0 and (c == _press or c in _seam):
					if _seam.size() >= 2:
						cut_requested.emit(_press)
					else:
						shake(_press)
						refused.emit(_why(_press))
			_press = -1
			_seam = []
			_swiping = false
		accept_event()
	elif e is InputEventMouseMotion and _press >= 0:
		var dv: Vector2 = e.position - _from
		if not _swiping and dv.length() > SWIPE:
			_swiping = true
			_seam = []
			var dir := (Hew.RIGHT if dv.x > 0 else Hew.LEFT) if absf(dv.x) > absf(dv.y) else (Hew.DOWN if dv.y > 0 else Hew.UP)
			if not busy():
				turn_requested.emit(dir)
		elif not _swiping:
			# slid off the seam: change of mind
			var c := _cell_at(e.position)
			if c != _press and not c in _seam:
				_seam = []
		accept_event()

func _why(c: int) -> String:
	var v := s.b[c]
	match v:
		Hew.PEG: return "A bolt: it holds the rock together"
		Hew.STONE: return "Slag won't cut. Cut beside it to break it"
		Hew.WILD: return "A geode joins any seam it touches"
		Hew.EMPTY: return ""
	return "A lone block won't cut: it needs a neighbour of its ore"

# --- drawing -------------------------------------------------------------------
func _c(n: String) -> Color:
	return Pal.named(n)

func _face(ore: int) -> Color:
	return _c(ORES[ore % ORES.size()][0])

func _cell_pos(i: int) -> Vector2:
	return Vector2((i % Hew.W) * cell, (i / Hew.W) * cell)

func _draw() -> void:
	draw_rect(Rect2(0, 0, side, side), Pal.SOOT)
	var off := Vector2.ZERO
	var b := _beat
	if not b.is_empty() and b.phase == "out":
		var k: float = float(b.t) / float(b.dur)
		off = Vector2(0, -k * k * side * 1.1)
	elif not b.is_empty() and b.phase == "in":
		var k: float = 1.0 - float(b.t) / float(b.dur)
		off = Vector2(k * k * side * 1.1, 0)
	# the rock: blocks, then joins drawn by leaving out inner edges
	var moving := {}
	if not b.is_empty() and b.phase == "fall":
		var k: float = clampf(float(b.t) / float(b.dur), 0.0, 1.0)
		k = k * k * (3.0 - 2.0 * k)
		for m in b.moves:
			moving[int(m[1])] = _cell_pos(int(m[0])).lerp(_cell_pos(int(m[1])), k)
	var arc := {}
	if not b.is_empty() and b.phase == "arc":
		for c in b.e.cells:
			arc[int(c)] = true
	var seam := {}
	for c in _seam:
		seam[int(c)] = true
	for i in Hew.N:
		var v := _view[i]
		if v == Hew.EMPTY:
			continue
		var p: Vector2 = moving.get(i, _cell_pos(i)) + off
		if _shake.has(i):
			p.x += roundi(sin(_t * 60.0) * 1.5)
		_block(p.round(), i, v, seam.has(i), arc.has(i))
	_low_side()
	# the pressed seam's size
	if _seam.size() >= 2:
		var f := PixelFont.get_font()
		var p := _cell_pos(_press) + Vector2(cell - 2, -4)
		var t := str(_seam.size())
		var tw := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_rect(Rect2(p.x - 1, p.y - 1, tw + 4, 10), Pal.VOID)
		draw_rect(Rect2(p.x, p.y, tw + 2, 8), Pal.CREAM)
		draw_string(f, Vector2(p.x + 1, p.y + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.SOOT)
	for sp in _sparks:
		draw_rect(Rect2(Vector2(sp.p).round(), Vector2(1, 1)), sp.c if float(sp.t) < 0.3 else Pal.FLARE)

func _same(i: int, j: int) -> bool:
	if j < 0 or j >= Hew.N:
		return false
	var a := _view[i]
	var c := _view[j]
	return a >= 0 and a < 16 and a == c

func _block(p: Vector2, i: int, v: int, lit: bool, arc: bool) -> void:
	var x := int(p.x)
	var y := int(p.y)
	if v == Hew.PEG:
		draw_rect(Rect2(x + 1, y + 1, cell - 2, cell - 2), Pal.GUNMETAL)
		draw_rect(Rect2(x + 1, y + 1, cell - 2, 1), Pal.STEEL)
		draw_rect(Rect2(x + 1, y + cell - 2, cell - 2, 1), Pal.VOID)
		var c0 := cell / 2 - 3
		draw_rect(Rect2(x + c0, y + c0, 6, 6), Pal.SOOT)
		draw_rect(Rect2(x + c0 + 1, y + c0 + 1, 4, 4), Pal.PEWTER)
		draw_rect(Rect2(x + c0 + 1, y + c0 + 1, 1, 1), Pal.MIST)
		return
	if v == Hew.STONE:
		draw_rect(Rect2(x + 1, y + 2, cell - 2, cell - 3), Pal.CHAR)
		draw_rect(Rect2(x + 3, y + 1, cell - 6, 1), Pal.ASH)
		for q in [Vector2i(4, 5), Vector2i(11, 4), Vector2i(7, 10), Vector2i(13, 12), Vector2i(4, 13)]:
			draw_rect(Rect2(x + q.x, y + q.y, 2, 1), Pal.ASH)
		return
	if v == Hew.WILD:
		draw_rect(Rect2(x + 1, y + 1, cell - 2, cell - 2), Pal.ESPRESSO)
		draw_rect(Rect2(x + 4, y + 4, cell - 8, cell - 8), Pal.ABYSS)
		var tw := int(_t * 4.0 + i) % 4
		for k in 4:
			var q: Vector2i = [Vector2i(6, 6), Vector2i(10, 7), Vector2i(7, 10), Vector2i(11, 11)][k]
			draw_rect(Rect2(x + q.x, y + q.y, 1, 2), Pal.CYAN if k == tw else Pal.ICE)
		return
	var o: Array = ORES[v % ORES.size()]
	var face := _c(o[0])
	var dark := _c(o[1])
	var light := _c(o[2])
	if lit or arc:
		face = light
	draw_rect(Rect2(x, y, cell, cell), face)
	# edges only where the neighbour isn't the same ore (a seam reads as one shape)
	var up := _same(i, i - Hew.W) if i >= Hew.W else false
	var dn := _same(i, i + Hew.W)
	var lf := _same(i, i - 1) if i % Hew.W > 0 else false
	var rt := _same(i, i + 1) if i % Hew.W < Hew.W - 1 else false
	if not up:
		draw_rect(Rect2(x, y, cell, 1), Pal.VOID)
		draw_rect(Rect2(x, y + 1, cell, 1), light)
	if not dn:
		draw_rect(Rect2(x, y + cell - 1, cell, 1), Pal.VOID)
		draw_rect(Rect2(x, y + cell - 2, cell, 1), dark)
	if not lf:
		draw_rect(Rect2(x, y, 1, cell), Pal.VOID)
		draw_rect(Rect2(x + 1, y + 1, 1, cell - 2), light)
	if not rt:
		draw_rect(Rect2(x + cell - 1, y, 1, cell), Pal.VOID)
		draw_rect(Rect2(x + cell - 2, y + 1, 1, cell - 2), dark)
	# grain: a few flecks fixed to the block's ore and place
	var h := posmod(hash(i * 7 + v), 997)
	for k in 3:
		var gx := 3 + (h >> (k * 3)) % 11
		var gy := 3 + (h >> (k * 3 + 2)) % 11
		draw_rect(Rect2(x + gx, y + gy, 2, 1), dark)
	# the mark
	var m: Array = MARKS[v % MARKS.size()]
	var mw := String(m[0]).length()
	var mx := x + (cell - mw) / 2
	var my := y + (cell - m.size()) / 2
	for r in m.size():
		var row: String = m[r]
		for c in row.length():
			if row[c] == "#":
				draw_rect(Rect2(mx + c, my + r, 1, 1), dark if not lit else face.darkened(0.4))
	if arc:
		# the cutter's white arc round the seam
		var k := int(_t * 30.0) % 2
		draw_rect(Rect2(x, y, cell, cell), Color(Pal.IVORY, 0.0), false)
		if k == 0:
			draw_rect(Rect2(x + 1, y + 1, cell - 2, cell - 2), Pal.CYAN, false)

## The low side: a red work-lamp strip along it (where the rig pulls).
func _low_side() -> void:
	var r := Rect2()
	match _down_view:
		Hew.DOWN: r = Rect2(0, side - 1, side, 1)
		Hew.UP: r = Rect2(0, 0, side, 1)
		Hew.LEFT: r = Rect2(0, 0, 1, side)
		Hew.RIGHT: r = Rect2(side - 1, 0, 1, side)
	draw_rect(r, Pal.RED)
