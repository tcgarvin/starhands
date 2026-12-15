class_name ShuntDemos
extends RefCounted
## Help-book demos for Electrical (Shunt): real Shunt rules on small panels
## laid out by hand, drawn by the real ShuntBoard, the finger dragging pushes.

const C := ShuntArt.CELL

## A panel laid out by hand. rows: tokens split by spaces: 0-6 a colour,
## S<n> a star of colour n, B bolt, Q cell (charge), A anchor, # stone.
## dark: rows of "#" (dark socket) and "." (lit); [] for none.
static func panel(rows: Array, dark: Array, hand_c: int, colours := 5) -> Shunt:
	var s := Shunt.new()
	s.rs = 12345
	s.h = rows.size()
	s.w = String(rows[0]).split(" ", false).size()
	s.p = {"colours": colours, "kinds": [], "anchors": false, "grade": 1}
	s.g = []
	for y in s.h:
		var parts := String(rows[y]).split(" ", false)
		for x in s.w:
			var tok: String = parts[x]
			s.ids += 1
			var t := {"id": s.ids}
			match tok[0]:
				"S": t.c = int(tok.substr(1)); t.k = "star"; t.sc = int(tok.substr(1))
				"B": t.c = Shunt.SPECIAL; t.k = "bolt"
				"Q": t.c = Shunt.SPECIAL; t.k = "cell"
				"A": t.c = Shunt.SPECIAL; t.k = "anchor"
				"#": t.c = Shunt.STONE
				_: t.c = int(tok)
			s.g.append(t)
	s.dark = []
	for y in s.h:
		for x in s.w:
			s.dark.append(not dark.is_empty() and String(dark[y])[x] == "#")
	s.left = s.dark.count(true)
	s.p.cells = s.left
	s.ids += 1
	s.hand = {"id": s.ids, "c": hand_c}
	s.pushes = 20
	s.start_pushes = 20
	return s

static func _board(d: HelpDemo, s: Shunt) -> ShuntBoard:
	var b := ShuntBoard.new()
	b.bind(s)
	b.size = Vector2(b.side_w(), b.side_h())
	b.enabled = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.centre(b)
	return b

## The finger drags the hand in along move m at time `at`, then the push plays.
static func push(d: HelpDemo, b: ShuntBoard, m: Dictionary, at: float, dur := 0.6) -> void:
	var cells := b.s.line_cells(m)
	var unit := Vector2(m.dir, 0) if m.axis == "r" else Vector2(0, m.dir)
	var p0 := b.position + Vector2(b.cell_pos(cells[0])) + Vector2(C, C) / 2.0
	d.drag(p0, p0 + unit * C, at, dur)
	var drags: Array = d.get_meta("drags", [])
	drags.append({"b": b, "m": m, "at": at, "dur": dur, "cell": cells[0]})
	d.set_meta("drags", drags)
	d.tick = _tick
	d.at(at + dur, func():
		b._drag = {}
		b.push(m, 1.0))

static func _tick(d: HelpDemo, _dt: float) -> void:
	for g in d.get_meta("drags", []):
		if d.t >= g.at and d.t < g.at + g.dur:
			var k: float = (d.t - g.at) / g.dur
			k = k * k * (3.0 - 2.0 * k)
			g.b._drag = {"start": Vector2.ZERO, "cell": g.cell, "axis": g.m.axis, "amt": k * C * g.m.dir}
			g.b.queue_redraw()

static func make(id: String) -> HelpDemo:
	var d := HelpDemo.new(Vector2(136, 112))
	d.set_meta("drags", [])
	match id:
		"push": d.setup = _push
		"pop": d.setup = _pop
		"light": d.setup = _light
		"star": d.setup = _star
		"arc": d.setup = _arc
		"bolt": d.setup = _bolt
		"cell": d.setup = _cell
		"anchor": d.setup = _anchor
		"stones": d.setup = _stones
		"six": d.setup = _six
		_:
			d = HelpDemo.new(Vector2(136, 136))
			d.setup = _pattern.bind(id)
	return d

static func _fresh(d: HelpDemo) -> void:
	d.set_meta("drags", [])

# You hold one part. Drag it into a row or column.
static func _push(d: HelpDemo) -> void:
	_fresh(d)
	d.loop = 5.5
	var s := panel([
		"0 1 2 3 4",
		"2 3 4 0 1",
		"4 0 1 2 3",
		"1 2 3 4 0"], [], 3)
	var b := _board(d, s)
	push(d, b, {"axis": "r", "i": 1, "dir": 1}, 1.2)
	push(d, b, {"axis": "c", "i": 4, "dir": 1}, 3.2)
	d.leave(4.2)

# Four or more of a colour touching pop; what's above falls.
static func _pop(d: HelpDemo) -> void:
	_fresh(d)
	d.loop = 5.0
	var s := panel([
		"2 3 4 1 0",
		"1 0 0 0 2",
		"3 4 1 2 4",
		"4 2 3 4 1"], [], 3)
	var b := _board(d, s)
	push(d, b, {"axis": "c", "i": 4, "dir": 1}, 1.2)
	d.leave(2.2)

# Pops light the dark sockets under them.
static func _light(d: HelpDemo) -> void:
	_fresh(d)
	d.loop = 5.0
	var s := panel([
		"2 3 4 1 0",
		"1 0 0 0 2",
		"3 4 1 2 4",
		"4 2 3 4 1"], [
		".....",
		".####",
		"..#..",
		"....."], 3)
	var b := _board(d, s)
	push(d, b, {"axis": "c", "i": 4, "dir": 1}, 1.2)
	d.leave(2.2)

# A star matches its colour; when it pops, every part of that colour pops too.
static func _star(d: HelpDemo) -> void:
	_fresh(d)
	d.loop = 5.0
	var s := panel([
		"0 2 3 1 0",
		"3 1 4 2 1",
		"4 1 3 S0 0",
		"2 4 0 1 3"], [
		"#...#",
		".....",
		"..###",
		"..#.."], 0)
	var b := _board(d, s)
	push(d, b, {"axis": "r", "i": 2, "dir": -1}, 1.2)
	d.leave(2.4)

# The arc: with most of the panel lit, a pop lights the dead sockets beside it.
static func _arc(d: HelpDemo) -> void:
	_fresh(d)
	d.loop = 5.0
	var s := panel([
		"1 2 3 4 1",
		"3 4 1 2 3",
		"2 0 0 1 4",
		"4 3 2 0 3"], [
		".....",
		".#...",
		"....#",
		"....."], 0)
	s.p.cells = 8      # most of this panel is already lit: the arc is live
	var b := _board(d, s)
	push(d, b, {"axis": "c", "i": 3, "dir": -1}, 1.4)
	d.leave(2.4)

# Push a bolt out: it blasts its whole line and lights it.
static func _bolt(d: HelpDemo) -> void:
	_fresh(d)
	d.loop = 5.0
	var s := panel([
		"2 3 4 1 0",
		"1 2 3 4 B",
		"3 4 1 2 4",
		"4 2 3 4 1"], [
		".....",
		"#####",
		".....",
		"....."], 0)
	var b := _board(d, s)
	push(d, b, {"axis": "r", "i": 1, "dir": 1}, 1.2)
	d.leave(2.2)

# Push a cell out: charge back.
static func _cell(d: HelpDemo) -> void:
	_fresh(d)
	d.loop = 5.0
	var s := panel([
		"2 3 4 1 0",
		"1 2 3 4 Q",
		"3 4 1 2 4",
		"4 2 3 4 1"], [], 0)
	var b := _board(d, s)
	push(d, b, {"axis": "r", "i": 1, "dir": 1}, 1.2)
	d.at(1.9, func(): d.set_meta("say", "+3 CHARGE"))
	d.leave(2.2)

# An anchor locks its row and column. Sink it to the bottom row.
static func _anchor(d: HelpDemo) -> void:
	_fresh(d)
	d.loop = 5.5
	var s := panel([
		"2 3 4 1 2",
		"1 4 A 2 3",
		"3 1 0 4 1",
		"4 1 0 0 3"], [], 0)
	var b := _board(d, s)
	push(d, b, {"axis": "c", "i": 4, "dir": -1}, 1.2)
	d.at(2.5, func(): d.set_meta("say", "ANCHOR SUNK · +2 CHARGE"))
	d.leave(2.2)

# Stones: only a pop beside them breaks them.
static func _stones(d: HelpDemo) -> void:
	_fresh(d)
	d.loop = 5.0
	var s := panel([
		"2 3 4 1 0",
		"1 0 0 0 2",
		"3 4 # 2 4",
		"4 2 3 4 1"], [], 3)
	var b := _board(d, s)
	push(d, b, {"axis": "c", "i": 4, "dir": 1}, 1.2)
	d.leave(2.2)

# A sixth colour.
static func _six(d: HelpDemo) -> void:
	_fresh(d)
	d.loop = 4.0
	var s := panel([
		"0 5 2 3 4",
		"2 3 5 0 1",
		"5 0 1 2 5",
		"1 2 3 4 0"], [], 5, 6)
	_board(d, s)
	d.set_meta("say", "SIX COLOURS")

## The dark patterns, on a 5x5 panel.
const PATTERNS := {
	"cross": ["..#..", "..#..", "#####", "..#..", "..#.."],
	"ring": ["#####", "#...#", "#...#", "#...#", "#####"],
	"corners": ["##.##", "#...#", ".....", "#...#", "##.##"],
	"checker": ["#.#.#", ".#.#.", "#.#.#", ".#.#.", "#.#.#"],
	"stripes": ["#.#.#", "#.#.#", "#.#.#", "#.#.#", "#.#.#"],
	"all": ["#####", "#####", "#####", "#####", "#####"],
}

## Pattern pages show two patterns in turn (cross+ring, checker+stripes).
static func _pattern(d: HelpDemo, id: String) -> void:
	_fresh(d)
	var names: Array = id.split("+")
	d.loop = 2.5 * names.size()
	var rows := ["0 1 2 3 4", "2 3 4 0 1", "4 0 1 2 3", "1 2 3 4 0", "3 4 0 1 2"]
	var boards := []
	for k in names.size():
		var s := panel(rows, PATTERNS[names[k]], 0)
		var b := _board(d, s)
		b.visible = k == 0
		boards.append(b)
	for k in names.size():
		d.at(2.5 * k, func():
			for j in boards.size():
				boards[j].visible = j == k
			d.set_meta("say", String(names[k]).to_upper()))
