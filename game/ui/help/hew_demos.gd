class_name HewDemos
extends RefCounted
## Help-book demos for Mining (Hew): real Hew rules on small rocks laid out
## by hand, drawn by the real HewBoard at a smaller block size.

## A rock laid out by hand, 8 x 8, top row first, one char a block:
##   .  empty     0-5  an ore     *  geode (any ore)
##   #  bolt      s  slag
static func rock(rows: Array, need := 999, grade := 1) -> Hew:
	var r := []
	for row in rows:
		var line := []
		for ch in String(row):
			match ch:
				".": line.append(Hew.EMPTY)
				"*": line.append(Hew.WILD)
				"#": line.append(Hew.PEG)
				"s": line.append(Hew.STONE)
				_: line.append(int(ch))
		r.append(line)
	return Hew.demo(r, need, grade)

static func _board(d: HelpDemo, s: Hew) -> HewBoard:
	var b := HewBoard.new()
	b.cell = 16
	b.side = 16 * Hew.W
	b.bind(s)
	b.enabled = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.centre(b)
	return b

## Centre of block (x, y) in demo pixels.
static func _at(b: HewBoard, x: int, y: int) -> Vector2:
	return b.position + Vector2(x * b.cell + b.cell / 2.0, y * b.cell + b.cell / 2.0)

## The finger taps block (x, y): the seam lights while it's held, then cuts.
static func _cut(d: HelpDemo, b: HewBoard, s: Hew, x: int, y: int, at: float) -> void:
	d.tap_at(_at(b, x, y), at, 0.4)
	var i := y * Hew.W + x
	d.at(at, func():
		b._press = i
		b._seam = Hew.seam_at(s.b, i)
		b.queue_redraw())
	d.at(at + 0.4, func():
		var ev = s.cut(i)
		b._press = -1
		b._seam = []
		if ev != null:
			b.on_events(ev))

## The finger swipes the rock toward `dir` (its new low side).
static func _turn(d: HelpDemo, b: HewBoard, s: Hew, dir: int, at: float) -> void:
	var mid := b.position + Vector2(b.side, b.side) / 2.0
	var v: Vector2 = {Hew.DOWN: Vector2(0, 1), Hew.UP: Vector2(0, -1), Hew.LEFT: Vector2(-1, 0), Hew.RIGHT: Vector2(1, 0)}[dir]
	d.drag(mid - v * 24.0, mid + v * 24.0, at, 0.4)
	d.at(at + 0.4, func():
		var ev = s.turn(dir)
		if ev != null:
			b.on_events(ev))

static func make(id: String) -> HelpDemo:
	var d := HelpDemo.new(Vector2(136, 136))
	match id:
		"cut": d.setup = _cut_demo
		"big": d.setup = _big
		"turn": d.setup = _turn_demo
		"earn": d.setup = _earn
		"bolt": d.setup = _bolt
		"geode": d.setup = _geode
		"slag": d.setup = _slag
		"five": d.setup = func(dd): _more(dd, 5)
		"six": d.setup = func(dd): _more(dd, 6)
		_: d.setup = _cut_demo
	return d

# Tap two or more of one ore touching: the seam is cut, the rest slides down.
static func _cut_demo(d: HelpDemo) -> void:
	d.loop = 5.5
	var s := rock([
		"........",
		"........",
		"........",
		"........",
		"...1....",
		"..20....",
		"..001...",
		".1220..."])
	var b := _board(d, s)
	_cut(d, b, s, 3, 5, 1.2)
	d.at(1.9, func(): d.set_meta("say", "CUT · 4 COPPER"))
	d.leave(2.2)

# A seam is worth its size squared: join the ore up before you cut.
static func _big(d: HelpDemo) -> void:
	d.loop = 7.0
	var s := rock([
		"........",
		"........",
		"........",
		"..0.....",
		"..1.....",
		"..1.....",
		"..0.....",
		"..02...."])
	var b := _board(d, s)
	_cut(d, b, s, 2, 5, 1.2)
	d.at(1.9, func(): d.set_meta("say", "2 COBALT = 4"))
	_cut(d, b, s, 2, 7, 3.2)
	d.at(3.9, func(): d.set_meta("say", "JOINED: 3 COPPER = 9"))
	d.leave(4.2)

# Swipe to turn the rock: another side becomes the low side.
static func _turn_demo(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := rock([
		"........",
		"........",
		"........",
		"........",
		"2.......",
		"1.......",
		"1.....2.",
		"3.1...12"])
	var b := _board(d, s)
	_turn(d, b, s, Hew.LEFT, 1.2)
	d.at(1.8, func(): d.set_meta("say", "TURNED · LOW SIDE LEFT"))
	d.leave(2.2)

# A cut of ten or more earns another turn.
static func _earn(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := rock([
		"........",
		"........",
		"........",
		"........",
		"22221...",
		"21111...",
		"21313...",
		"22223..."])
	var b := _board(d, s)
	_cut(d, b, s, 0, 7, 1.2)
	d.at(1.9, func(): d.set_meta("say", "10 CUT · ONE MORE TURN"))
	d.leave(2.2)

# Bolts never move, and nothing slides past one.
static func _bolt(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := rock([
		"........",
		"........",
		"........",
		"..3.....",
		"..#.....",
		"..1.3...",
		"..00....",
		"..00.3.."], 999, 3)
	var b := _board(d, s)
	_cut(d, b, s, 2, 6, 1.2)
	d.at(1.9, func(): d.set_meta("say", "THE BOLT HOLDS"))
	d.leave(2.2)

# A geode counts as any ore.
static func _geode(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := rock([
		"........",
		"........",
		"........",
		"........",
		"........",
		"........",
		"..1.....",
		"..11*11."], 999, 5)
	var b := _board(d, s)
	_cut(d, b, s, 2, 6, 1.2)
	d.at(1.9, func(): d.set_meta("say", "GEODE JOINS THE SEAM"))
	d.leave(2.2)

# Slag slides but never cuts; a cut beside it breaks it.
static func _slag(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := rock([
		"........",
		"........",
		"........",
		"........",
		"........",
		"...2....",
		"..s3....",
		".1s33..."], 999, 11)
	var b := _board(d, s)
	_cut(d, b, s, 3, 7, 1.2)
	d.at(1.9, func(): d.set_meta("say", "SLAG BROKEN"))
	d.leave(2.2)

# More ores in the rock.
static func _more(d: HelpDemo, n: int) -> void:
	d.loop = 5.0
	var rows := []
	for y in Hew.H:
		var row := ""
		for x in Hew.W:
			row += str((x * 3 + y * 5 + (x * y) % 3) % n) if y >= 3 else "."
		rows.append(row)
	var s := rock(rows, 999, 8 if n == 5 else 20)
	_board(d, s)
	d.at(0.6, func(): d.set_meta("say", "%s ORES" % ("FIVE" if n == 5 else "SIX")))
