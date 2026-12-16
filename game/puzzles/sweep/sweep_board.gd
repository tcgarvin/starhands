class_name SweepBoard
extends Control
## The Helm's scanner scope: the sectors, the sweep's readings, your marks,
## and the green arm that comes round once a sweep (the sweep clock you can
## see). Tap a hidden sector to mark it, tap again to take the mark off; tap
## a reading to ring the sectors it counts; hold a sector to note it clear.
## The screen owns time and the action log; this draws and reports.

signal mark_requested(cell: int)

var RIM := 3                # the scope glass round the sectors
const HOLD := 0.38

# reading colours, Minesweeper's order on the Spacehands palette
const NUM_COL := ["", "SKY", "MINT", "ROSE", "LAVENDER", "ORANGE", "CYAN", "BONE", "HAZE"]

var s: Sweep
var cell := 26
var enabled := true
var notes := {}             # cell -> true: noted clear by hand (no rule meaning)
var reveal_n := -1          # during the reveal: locked marks shown so far (-1: not revealing)
var show_missed := false
var ore := false            # on a mining field: contacts are seams of ore
var course: Array = []      # cells of the plotted course, bottom to top
var course_t := 0.0
var _ring := {}             # cells ringed by a tapped reading -> seconds left
var _fx := {}               # cell -> {kind, t}
var _shake := {}
var _press := -1
var _press_t := 0.0
var _held := false
var _t := 0.0

func side() -> int:
	return RIM * 2 + cell * (s.w if s else 6)

func bind(engine: Sweep) -> void:
	s = engine
	cell = 26 if s.w <= 6 else 23
	custom_minimum_size = Vector2(side(), side())
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	for c in s.fresh:
		_fx[c] = {"kind": "fresh", "t": 0.0}
	queue_redraw()

## The station's scope: bigger sectors and a thin rim (HelmMachine.bind).
func set_cell(c: int, rim: int) -> void:
	cell = c
	RIM = rim
	custom_minimum_size = Vector2(side(), side())
	size = custom_minimum_size

func cell_pos(i: int) -> Vector2i:
	return Vector2i(RIM + (i % s.w) * cell, RIM + (i / s.w) * cell)

func cell_at(p: Vector2) -> int:
	var x := floori((p.x - RIM) / cell)
	var y := floori((p.y - RIM) / cell)
	if x < 0 or y < 0 or x >= s.w or y >= s.h:
		return -1
	return y * s.w + x

func on_events(ev: Array) -> void:
	for e in ev:
		match e.t:
			"readings":
				for c in e.cells + e.spread:
					_fx[c] = {"kind": "fresh", "t": 0.0}
			"clear":
				for c in e.cells:
					_fx[c] = {"kind": "fog", "t": 0.0}
					notes.erase(c)
			"lock":
				for c in e.cells:
					_fx[c] = {"kind": "lock", "t": 0.0}
					notes.erase(c)

func refused(c: int) -> void:
	_shake[c] = 0.18

func _process(d: float) -> void:
	_t += d
	for k in _fx.keys():
		_fx[k].t += d
		if _fx[k].t > 0.7:
			_fx.erase(k)
	for k in _shake.keys():
		_shake[k] -= d
		if _shake[k] <= 0.0:
			_shake.erase(k)
	for k in _ring.keys():
		_ring[k] -= d
		if _ring[k] <= 0.0:
			_ring.erase(k)
	if _press >= 0 and not _held:
		_press_t += d
		if _press_t >= HOLD:
			_held = true
			if s.st[_press] == 0 and s.flag[_press] == 0 and not s.pending.has(_press):
				if notes.has(_press):
					notes.erase(_press)
				else:
					notes[_press] = true
	if not course.is_empty():
		course_t += d
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if s == null:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var c := cell_at(e.position)
		if e.pressed:
			_press = c
			_press_t = 0.0
			_held = false
		else:
			if _press >= 0 and c == _press and not _held:
				_tap(c)
			_press = -1
		accept_event()

func _tap(c: int) -> void:
	if not enabled:
		return
	if s.clue[c] == 1 and s.num[c] > 0 or s.at_least_one(c):
		for j in s.hidden_nbrs(c):
			_ring[j] = 1.2
		return
	notes.erase(c)
	mark_requested.emit(c)

# --- drawing -------------------------------------------------------------------
func _draw() -> void:
	if s == null:
		return
	var sd := side()
	# the scope's well: a dark bezel round a phosphor-black glass
	draw_rect(Rect2(0, 0, sd, sd), Pal.SOOT)
	draw_rect(Rect2(1, 1, sd - 2, sd - 2), Pal.VOID)
	for i in s.n:
		_sector(i)
	_arm()
	for i in s.n:
		_overlay(i)
	_course()

func _c(nm: String) -> Color:
	return Pal.named(nm)

func _sector(i: int) -> void:
	var o := cell_pos(i)
	if _shake.has(i):
		o.x += 1 if int(_t * 60) % 2 == 0 else -1
	var r := Rect2i(o + Vector2i(1, 1), Vector2i(cell - 2, cell - 2))
	var hidden := s.st[i] == 0
	if hidden and s.flag[i] == 0 and show_missed:
		# after the reveal the whole field is known: the plates come off
		_rect(r, Pal.VOID)
	elif hidden and s.flag[i] == 0:
		# a raised plate in deep green enamel
		_rect(r, Pal.ENAMEL)
		_rect(Rect2i(r.position, Vector2i(r.size.x, 1)), Pal.SEAFOAM)
		_rect(Rect2i(r.position, Vector2i(1, r.size.y)), Pal.SEAFOAM)
		_rect(Rect2i(r.position.x, r.end.y - 2, r.size.x, 2), Pal.OXIDE)
		_rect(Rect2i(r.end.x - 2, r.position.y, 2, r.size.y), Pal.OXIDE)
		_rect(Rect2i(r.position.x, r.end.y - 1, r.size.x, 1), Pal.SOOT)
		_rect(Rect2i(r.end.x - 1, r.position.y, 1, r.size.y), Pal.SOOT)
		_px(r.position.x + 1, r.position.y + 1, Pal.CELADON)
		_px(r.position.x + 2, r.position.y + 1, Pal.CELADON)
		if _ring.has(i):
			_outline(r.grow(-1), Pal.PALE)
	elif s.flag[i] == 1:
		# a locked mark: a solid brass tile with a contact blip and its worth
		_rect(r, Pal.BRASS)
		_rect(Rect2i(r.position, Vector2i(r.size.x, 1)), Pal.GOLD)
		_rect(Rect2i(r.position.x, r.end.y - 1, r.size.x, 1), Pal.RUST)
	elif s.clue[i] == 1:
		# a reading (a clear sector is a reading of zero): flat glass
		_rect(r, Pal.NIGHT if s.num[i] > 0 else Pal.VOID)
		if s.num[i] == 0:
			_stars(i, r)
	else:
		# fog: safe, reading not shown. A shade paler than clear, soft.
		# Plain, with no stars: the stars are kept for cleared sectors.
		_rect(r, Pal.NIGHT)
	if _fx.has(i):
		var f: Dictionary = _fx[i]
		var a: float = 1.0 - f.t / 0.7
		if f.kind == "fresh" or f.kind == "fog":
			draw_rect(Rect2(r), Color(Pal.MINT, 0.45 * a))
		elif f.kind == "lock":
			draw_rect(Rect2(r), Color(Pal.CREAM, 0.6 * a))

## A clear sector (a zero) is open space: a gentle starfield, fixed per
## sector, so it never reads as fog (Tim, 14 Dec 2026). One star twinkles.
func _stars(i: int, r: Rect2i) -> void:
	var h := (i + 1) * 2654435761
	var n := 3 + (h >> 7) % 3
	for k in n:
		h = (h * 1103515245 + 12345) & 0x7fffffff
		var x := r.position.x + 2 + (h >> 4) % (r.size.x - 4)
		h = (h * 1103515245 + 12345) & 0x7fffffff
		var y := r.position.y + 2 + (h >> 4) % (r.size.y - 4)
		var col := Pal.SLATE if k % 2 == 0 else Pal.DUSK
		if k == 0:
			var tw := 0.5 + 0.5 * sin(_t * 1.3 + i * 1.7)
			col = Pal.HAZE if tw > 0.8 else Pal.STEEL
		_px(x, y, col)

func _overlay(i: int) -> void:
	var o := cell_pos(i)
	var r := Rect2i(o + Vector2i(1, 1), Vector2i(cell - 2, cell - 2))
	var mid := r.position + r.size / 2
	var hf := HeadingFont.get_font()
	var f := PixelFont.get_font()
	var revealing := reveal_n >= 0
	if s.clue[i] == 1 and s.num[i] > 0:
		var t := str(s.num[i])
		var tw := int(hf.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x)
		var col := _c(NUM_COL[s.num[i]])
		draw_string(hf, Vector2(mid.x - tw / 2.0 + 1, mid.y - HeadingFont.ASCENT / 2.0 + HeadingFont.ASCENT + 1), t, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.SOOT)
		draw_string(hf, Vector2(mid.x - tw / 2.0, mid.y - HeadingFont.ASCENT / 2.0 + HeadingFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, col)
		if s.fresh.has(i) and not revealing:
			_rect(Rect2i(r.position + Vector2i(2, 2), Vector2i(2, 2)), Pal.BONE)
	elif s.at_least_one(i):
		var t := "1+"
		var tw := int(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
		draw_string(f, Vector2(mid.x - tw / 2.0, mid.y - 3 + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.HAZE)
	if s.st[i] == 0 and s.flag[i] == 0 and notes.has(i):
		for k in 5:
			_px(mid.x - 2 + k, mid.y - 2 + k, Pal.CELADON)
			_px(mid.x + 2 - k, mid.y - 2 + k, Pal.CELADON)
	if s.pending.has(i):
		# a mark placed this sweep: an amber ring with a blip
		_outline(r, Pal.ORANGE)
		_outline(r.grow(-1), Pal.FLARE)
		_blip(mid, Pal.ORANGE, Pal.CREAM)
	if s.flag[i] == 1:
		var k := _locked_index(i)
		var shown := revealing and k >= 0 and k < reveal_n
		if shown and s.rev.get(i, 0) == 1:
			_rect(r, Pal.NIGHT)
			_rock(mid, false)
			_outline(r, Pal.GOLD)
			_outline(r.grow(-1), Pal.YELLOW)
		elif shown and s.rev.get(i, 0) == 2:
			_rect(r, Pal.WINE)
			for q in 9:
				_px(mid.x - 4 + q, mid.y - 4 + q, Pal.ROSE)
				_px(mid.x + 4 - q, mid.y - 4 + q, Pal.ROSE)
		else:
			_blip(mid, Pal.CREAM, Pal.BONE)
			var wv := 0
			if k >= 0:
				wv = int(s.locked[k].worth)
			if wv > 0 and not revealing:
				draw_string(f, Vector2(r.end.x - 6, r.end.y - 1 - PixelFont.ASCENT + PixelFont.ASCENT - 1), str(wv), HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.RUST)
	if show_missed and s.mine[i] == 1 and s.flag[i] == 0:
		_rock(mid, true)

func _locked_index(i: int) -> int:
	for k in s.locked.size():
		if int(s.locked[k].i) == i:
			return k
	return -1

func _blip(m: Vector2i, c: Color, hi: Color) -> void:
	# a radar contact: a small diamond
	for y in range(-3, 4):
		var hw := 3 - absi(y)
		_rect(Rect2i(m.x - hw, m.y + y, hw * 2 + 1, 1), c)
	_px(m.x - 1, m.y - 1, hi)

## A lump of drift: the contact as it really is, at the reveal.
func _rock(m: Vector2i, dim: bool) -> void:
	var body := Pal.STEEL if dim else Pal.CHALK
	var shade := Pal.SLATE if dim else Pal.STONE
	var dark := Pal.DUSK if dim else Pal.ASH
	if ore and not dim:
		# a seam of ore: copper in the rock (the Hew palette)
		body = Pal.PEACH
		shade = Pal.COPPER
		dark = Pal.RUST
	var rows := ["..###..", ".#####.", "#######", "#######", "######.", ".####..", "..##..."]
	for y in rows.size():
		for x in 7:
			if rows[y][x] == "#":
				var col := body
				if x + y > 7:
					col = shade
				if x + y > 9:
					col = dark
				_px(m.x - 3 + x, m.y - 3 + y, col)
	if not dim:
		_px(m.x - 1, m.y - 2, Pal.BONE)
		_px(m.x + 1, m.y, dark)

func _arm() -> void:
	if not s.live() or reveal_n >= 0:
		return
	var sd := side()
	var c := Vector2(sd / 2.0, sd / 2.0)
	var a := TAU * (1.0 - s.clock_share()) - PI / 2.0
	var cols := [Pal.PINE, Pal.PINE, Pal.LEAF, Pal.LEAF, Pal.GREEN, Pal.MINT, Pal.BONE]
	var reach := sd * 0.75
	for k in cols.size():
		var aa := a - (cols.size() - 1 - k) * 0.035
		var tip := c + Vector2(cos(aa), sin(aa)) * reach
		_line_clip(c, tip, cols[k], sd)
	_rect(Rect2i(Vector2i(c) - Vector2i(1, 1), Vector2i(3, 3)), Pal.MINT)

func _line_clip(a: Vector2, b: Vector2, col: Color, sd: int) -> void:
	var steps := int(a.distance_to(b))
	for i in steps:
		var p := a.lerp(b, float(i) / steps)
		var x := int(p.x)
		var y := int(p.y)
		if x < 2 or y < 2 or x > sd - 3 or y > sd - 3:
			return
		draw_rect(Rect2(x, y, 1, 1), Color(col, 0.85))

## The plotted course, bottom edge to top, drawn a little more each frame.
func _course() -> void:
	if course.is_empty():
		return
	var pts := []
	pts.append(Vector2(cell_pos(course[0]) + Vector2i(cell / 2, cell)))
	for c in course:
		pts.append(Vector2(cell_pos(c) + Vector2i(cell / 2, cell / 2)))
	pts.append(Vector2(cell_pos(course[course.size() - 1]) + Vector2i(cell / 2, 0)))
	var total := 0.0
	for i in range(1, pts.size()):
		total += pts[i - 1].distance_to(pts[i])
	var shown := minf(total, course_t * 160.0)
	var run := 0.0
	for i in range(1, pts.size()):
		var a: Vector2 = pts[i - 1]
		var b: Vector2 = pts[i]
		var seg := a.distance_to(b)
		var n := int(seg)
		for k in n:
			if run + k > shown:
				return
			if int(run + k) % 4 < 2:
				var p := a.lerp(b, float(k) / maxf(1, n))
				draw_rect(Rect2(int(p.x), int(p.y), 2, 2), Pal.YELLOW)
		run += seg

## A course from the bottom row to the top through sectors with no contact
## (eight ways), straightest first. [] if the drift walls it off.
func plot_course() -> Array:
	var w := s.w
	var best := []
	var start_order := []
	for x in w:
		start_order.append(x)
	start_order.sort_custom(func(a, b): return absf(a - (w - 1) / 2.0) < absf(b - (w - 1) / 2.0))
	var prev := {}
	var q := []
	for x in start_order:
		var c: int = (s.h - 1) * w + x
		if s.mine[c] == 0:
			prev[c] = -1
			q.append(c)
	var end := -1
	while not q.is_empty():
		var c: int = q.pop_front()
		if c / w == 0:
			end = c
			break
		var x := c % w
		var y := c / w
		for d in [[0, -1], [-1, -1], [1, -1], [-1, 0], [1, 0], [0, 1]]:
			var xx: int = x + d[0]
			var yy: int = y + d[1]
			if xx < 0 or yy < 0 or xx >= w or yy >= s.h:
				continue
			var nc := yy * w + xx
			if s.mine[nc] == 1 or prev.has(nc):
				continue
			prev[nc] = c
			q.append(nc)
	if end < 0:
		return best
	var c := end
	while c >= 0:
		best.push_front(c)
		c = prev[c]
	return best

func _rect(r: Rect2i, c: Color) -> void:
	draw_rect(Rect2(r), c)

func _px(x: int, y: int, c: Color) -> void:
	draw_rect(Rect2(x, y, 1, 1), c)

func _outline(r: Rect2i, c: Color) -> void:
	_rect(Rect2i(r.position, Vector2i(r.size.x, 1)), c)
	_rect(Rect2i(r.position.x, r.end.y - 1, r.size.x, 1), c)
	_rect(Rect2i(r.position, Vector2i(1, r.size.y)), c)
	_rect(Rect2i(r.end.x - 1, r.position.y, 1, r.size.y), c)
