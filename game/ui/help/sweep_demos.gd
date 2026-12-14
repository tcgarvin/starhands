class_name SweepDemos
extends RefCounted
## Help-book demos for the Helm (Sweep): real Sweep rules on small scopes laid
## out by hand, drawn by the real SweepBoard.

## A scope laid out by hand. rows: strings, one char a sector:
##   *  a contact (hidden)        .  hidden, safe
##   n  a reading shown           f  fog (safe, reading hidden)
##   z  a picked zero (clear; its fog neighbours read 1+)
static func scope(rows: Array, waves := 5, target := 2) -> Sweep:
	var s := Sweep.new()
	s.h = rows.size()
	s.w = String(rows[0]).length()
	s.n = s.w * s.h
	s.p = SweepCurve.params(1)
	s.waves = waves
	s.turn = 1
	s.worth = waves
	s.per = 2
	s.think = 999.0
	s.clock = 999.0
	s.mine = PackedInt32Array(); s.mine.resize(s.n)
	s.st = PackedInt32Array(); s.st.resize(s.n)
	s.clue = PackedInt32Array(); s.clue.resize(s.n)
	s.src = PackedInt32Array(); s.src.resize(s.n)
	s.flag = PackedInt32Array(); s.flag.resize(s.n)
	var shown := []
	for y in s.h:
		for x in s.w:
			var i := y * s.w + x
			var ch := String(rows[y])[x]
			match ch:
				"*": s.mine[i] = 1
				"n": s.st[i] = 1; s.clue[i] = 1
				"f": s.st[i] = 1
				"z": s.st[i] = 1; s.clue[i] = 1; s.src[i] = 1
	s.mines = s.mine.count(1)
	s.target = target
	var nu := PackedInt32Array(); nu.resize(s.n)
	var NB := Sweep.nbrs(s.w, s.h)
	for i in s.n:
		for j in NB[i]:
			nu[i] += s.mine[j]
	s.num = nu
	# readings come in this order on later sweeps: safe hidden sectors, row by row
	var order := PackedInt32Array()
	for i in s.n:
		if s.mine[i] == 0 and s.st[i] == 0:
			order.append(i)
	s.order = order
	s.ptr = 0
	s.state = "play"
	return s

static func _board(d: HelpDemo, s: Sweep) -> SweepBoard:
	var b := SweepBoard.new()
	b.bind(s)
	b.enabled = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.centre(b)
	# the sweep arm goes round (the demo's own clock; the rules don't move)
	s.think = 6.0
	d.set_meta("s", s)
	d.tick = _spin
	return b

static func _spin(d: HelpDemo, _dt: float) -> void:
	var s: Sweep = d.get_meta("s")
	s.clock = s.think - fmod(d.t, s.think)

static func _mid(b: SweepBoard, i: int) -> Vector2:
	return b.position + Vector2(b.cell_pos(i)) + Vector2(b.cell, b.cell) / 2.0

static func make(id: String) -> HelpDemo:
	var d := HelpDemo.new(Vector2(136, 136))
	match id:
		"count": d.setup = _count
		"mark": d.setup = _mark
		"more": d.setup = _more
		"reckon": d.setup = _reckon
		"oneplus": d.setup = _oneplus
		"six": d.setup = _six
		"wide": d.setup = _wide
		_: d.setup = _count
	return d

# A number counts the contacts in the eight sectors round it.
static func _count(d: HelpDemo) -> void:
	d.loop = 5.0
	var s := scope([
		"nnnn.",
		"nnn*.",
		"n*nn.",
		"nnnnn",
		"..nnn"])
	var b := _board(d, s)
	var c := 2 * 5 + 2     # the 2 between the two contacts
	d.tap_at(_mid(b, c), 1.2)
	d.at(1.2, func(): b._tap(c))
	var c2 := 1 * 5 + 1
	d.tap_at(_mid(b, c2), 3.0)
	d.at(3.0, func(): b._tap(c2))
	d.leave(3.8)

# Mark a contact, then LOCK: the next sweep brings new readings.
static func _mark(d: HelpDemo) -> void:
	d.loop = 5.5
	var s := scope([
		"nnnn.",
		"nnn*.",
		"n*n..",
		"nnn..",
		"....."], 5, 2)
	var b := _board(d, s)
	var c := 1 * 5 + 3
	d.tap_at(_mid(b, c), 1.2)
	d.at(1.2, func(): s.mark(c))
	d.leave(2.0)
	d.at(2.6, func():
		b.on_events(s.lock())
		d.set_meta("say", "LOCKED · NEW READINGS"))

# More marks locked, more readings next sweep.
static func _more(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := scope([
		"nnnn.",
		"nnn*.",
		"n*n..",
		"nnn..",
		"....."], 5, 2)
	var b := _board(d, s)
	var c1 := 1 * 5 + 3
	var c2 := 2 * 5 + 1
	d.tap_at(_mid(b, c1), 1.1)
	d.at(1.1, func(): s.mark(c1))
	d.tap_at(_mid(b, c2), 2.1)
	d.at(2.1, func(): s.mark(c2))
	d.leave(2.8)
	d.at(3.2, func():
		b.on_events(s.lock())
		d.set_meta("say", "TWO MARKS · +2 READINGS"))

# Nothing is checked until the end: then the marks turn over.
static func _reckon(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := scope([
		"nnnn.",
		"nnn*.",
		"n*nn*",
		"nnnn.",
		"nnnnn"], 1, 2)
	var b := _board(d, s)
	for c in [1 * 5 + 3, 2 * 5 + 1, 1 * 5 + 4]:
		s.mark(c)
	d.at(0.8, func():
		s.lock()
		b.reveal_n = 0)
	d.at(1.5, func(): b.reveal_n = 1)
	d.at(2.1, func(): b.reveal_n = 2)
	d.at(2.7, func():
		b.reveal_n = 3
		b.show_missed = true)
	d.at(3.4, func():
		b.plot_course()
		d.set_meta("say", "COURSE PLOTTED"))

# Fog next to a clear sector reads 1+: at least one contact round it.
static func _oneplus(d: HelpDemo) -> void:
	d.loop = 5.0
	var s := scope([
		"zfn..",
		"ff*..",
		"*n...",
		".....",
		"....."])
	# the clear sector's fog: fog touching the zero shows 1+
	var b := _board(d, s)
	var c := 1 * 5 + 1
	d.tap_at(_mid(b, c), 1.4)
	d.at(1.4, func(): b._tap(c))
	d.leave(2.2)

# Six contacts on the scope (one more to find).
static func _six(d: HelpDemo) -> void:
	d.loop = 4.0
	var s := scope([
		"*.n.*",
		"..n..",
		"nn*nn",
		"..n..",
		"*.n.*"])
	var b := _board(d, s)
	# five found, one missed: what a cleared scope looks like now
	var k := 0
	for i in s.n:
		if s.mine[i] == 1 and k < 5:
			s.flag[i] = 1
			s.locked.append({"i": i, "turn": 1, "worth": 1})
			s.rev[i] = 1
			k += 1
	s.state = "done"
	b.reveal_n = 99
	b.show_missed = true
	d.set_meta("say", "6 CONTACTS · FIND 5")

# A wider scope: seven by seven.
static func _wide(d: HelpDemo) -> void:
	d.loop = 4.0
	var s := scope([
		"nnn....",
		"n*nn...",
		"nnn*n..",
		"..nnn..",
		".....*.",
		"..*....",
		"......."])
	var b := SweepBoard.new()
	b.bind(s)
	b.cell = 18
	b.custom_minimum_size = Vector2(b.side(), b.side())
	b.size = b.custom_minimum_size
	b.enabled = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.centre(b)
	d.set_meta("say", "7 x 7")
