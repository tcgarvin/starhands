class_name BurnDemos
extends RefCounted
## Help-book demos for the Engine (Burn): real Burn rules on small conduits
## laid out by hand (Burn.custom), drawn by the real BurnBoard, running in
## real fixed steps.

const C := BurnArt.CELL

# a 5x5 loop: the start at the foot, the bend above it needs turning
const LOOP := [
	"L1 I1 I1 I1 L2",
	"I0 L1 I1 L2 I0",
	"I0 X L3 I1 L3",
	"I0 L2 I0 L1 I0",
	"L0 I1 S0 I1 L3"]

static func _board(d: HelpDemo, s: Burn) -> BurnBoard:
	var b := BurnBoard.new()
	b.bind(s)
	b.enabled = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.centre(b)
	d.set_meta("acc", 0.0)
	d.set_meta("s", s)
	d.set_meta("b", b)
	d.tick = _tick
	return b

## Run the engine in real steps; say what happens.
static func _tick(d: HelpDemo, dt: float) -> void:
	var s: Burn = d.get_meta("s")
	var b: BurnBoard = d.get_meta("b")
	var acc: float = d.get_meta("acc") + minf(dt, 0.25)
	var n := int(acc / Burn.STEP)
	d.set_meta("acc", acc - n * Burn.STEP)
	if n <= 0 or not s.live():
		return
	var ev := s.advance(n)
	b.on_events(ev)
	for e in ev:
		match e.t:
			"full": d.set_meta("say", "DRIVE FULL · PORT OPEN")
			"win": d.set_meta("say", "OUT THE PORT!")
			"swap_got": d.set_meta("say", "SWAP HELD")
			"enter":
				if d.get_meta("gauge", false) and not s.port_open():
					d.set_meta("say", "DRIVE +%d" % s.credit)

static func _mid(b: BurnBoard, i: int) -> Vector2:
	return b.position + Vector2(b.cell_pos(i)) + Vector2(C, C) / 2.0

static func _tap(d: HelpDemo, b: BurnBoard, s: Burn, c: int, at: float) -> void:
	d.tap_at(_mid(b, c), at, 0.2)
	d.at(at, func():
		var r := s.rotate(c)
		if not r.ok:
			b.refused(c))

static func make(id: String) -> HelpDemo:
	var d := HelpDemo.new(Vector2(136, 136))
	match id:
		"turn": d.setup = _turn
		"feed": d.setup = _feed
		"port": d.setup = _port
		"boost": d.setup = _boost
		"double": d.setup = _double
		"bolt": d.setup = _bolt
		"slag": d.setup = _slag
		"swap": d.setup = _swap
		_: d.setup = _turn
	return d

# Tap a section to turn it a quarter turn.
static func _turn(d: HelpDemo) -> void:
	d.loop = 6.5
	var s := Burn.custom(LOOP, 1.4, 999, 2.6)
	var b := _board(d, s)
	_tap(d, b, s, 12, 0.9)
	_tap(d, b, s, 12, 1.6)
	d.leave(2.2)

# The burn never stops: turn sections ahead of it. Each one feeds the drive.
static func _feed(d: HelpDemo) -> void:
	d.loop = 7.0
	var rows := LOOP.duplicate()
	rows[2] = "I0 X L1 I1 L3"
	rows[1] = "I1 L1 I1 L2 I1"   # the far side isn't joined yet
	var s := Burn.custom(rows, 1.1, 999, 0.6)
	var b := _board(d, s)
	d.set_meta("gauge", true)
	_tap(d, b, s, 9, 2.0)
	_tap(d, b, s, 5, 4.4)
	d.leave(5.0)

# Fill the drive and the exhaust port opens: run the burn out through it.
static func _port(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := Burn.custom([
		"L1 I1 E2 I1 L2",
		"I0 L0 I0 L3 I0",
		"I0 X I0 X I0",
		"I0 L1 I0 L2 I0",
		"L0 I1 S0 I1 L3"], 0.9, 3, 1.0)
	_board(d, s)
	d.set_meta("gauge", true)

# BOOST races the burn along conduit that's already joined. Longer pays more.
static func _boost(d: HelpDemo) -> void:
	d.loop = 6.0
	var rows := LOOP.duplicate()
	rows[2] = "I0 X L1 I1 L3"
	var s := Burn.custom(rows, 0.9, 999, 0.4)
	_board(d, s)
	d.at(1.6, func():
		s.boost(true)
		d.set_meta("say", "BOOST!"))

# A double bend: two bends in one section; the burn can run both.
static func _double(d: HelpDemo) -> void:
	d.loop = 7.5
	var s := Burn.custom([
		"L1 I1 L2 I1 L2",
		"I0 I1 D0 L2 I0",
		"L0 I1 D1 L3 I0",
		"I0 L1 I0 L2 I0",
		"L0 I1 S0 I1 L3"], 2.0, 999, 0.6)
	_board(d, s)
	d.set_meta("say", "DOUBLE BENDS")

# Bolted sections can't be turned.
static func _bolt(d: HelpDemo) -> void:
	d.loop = 5.0
	var rows := LOOP.duplicate()
	rows[2] = "I0 X L1 I1b L3"
	rows[1] = "I0 L1b I1 L2 I0"
	var s := Burn.custom(rows, 0.8, 999, 4.0)
	var b := _board(d, s)
	_tap(d, b, s, 13, 1.2)
	d.at(1.4, func(): d.set_meta("say", "BOLTED"))
	_tap(d, b, s, 6, 2.6)
	d.leave(3.2)

# Slag: a dead section. Steer round it.
static func _slag(d: HelpDemo) -> void:
	d.loop = 6.0
	var s := Burn.custom([
		"L1 L1 I1 I1 L2",
		"I0 L0 I1 L2 I0",
		"I0 # L1 L3 I0",
		"I0 L1 I0 # I0",
		"L0 I1 S0 I1 L3"], 1.6, 999, 0.8)
	_board(d, s)
	d.set_meta("say", "SLAG: STEER ROUND IT")

# A swap token: run the burn through it, then trade two sections, even a
# bolted one, to open a way the layout wouldn't give.
static func _swap(d: HelpDemo) -> void:
	d.loop = 6.5
	var s := Burn.custom([
		"L1 I1 L1 I1 L2",
		"I0 L1 I0 L2 I0",
		"I0 X I1b L3 I0",
		"I0 L1 I0w L2 I0",
		"L0 I1 S0 I1 L3"], 0.6, 999, 1.0)
	var b := _board(d, s)
	d.at(2.1, func():
		b.arming = true
		d.set_meta("say", "SWAP THEM"))
	d.tap_at(_mid(b, 12), 2.4, 0.2)
	d.at(2.4, func(): b.pick = 12)
	d.tap_at(_mid(b, 11), 3.0, 0.2)
	d.at(3.0, func():
		s.swap(12, 11)
		b.swapped(12, 11)
		b.arming = false
		b.pick = -1)
	d.leave(3.5)
