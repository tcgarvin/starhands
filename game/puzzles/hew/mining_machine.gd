class_name MiningMachine
extends Control
## The Mining station as one machine (art direction v2): the grapple rig's
## control stand at Cinder Cut's colours, chestnut enamel worn to mahogany;
## a hopper behind glass marked in ten scoops (the pale stretch is what the
## pressed seam would add); the rock in the grapple's jaws in a soot well,
## her hold's gauge down its left (scoops still to cut on this trip, robots
## and hands together); the grapple clock as a row of red work lamps that
## wink out one by one (Codex); and four TURN levers with the turns in hand.
## The rock is HewBoard.

signal turn_pressed(dir: int)

const W := 180
## The rock takes the machine's whole width but a thin lip (Tim, 16 Dec:
## use the 180 to the hilt), as big as the phone's height allows (max_h).
## Under it, one row: her hold's gauge (left) and the clock lamps.
var H := 262
var WELL := Rect2i(6, 40, 168, 176)
var BOARD_AT := Vector2i(24, 44)
var GAUGE := Rect2i(4, 194, 40, 12)
var LAMPS := Rect2i(46, 194, 130, 12)
var BAR := Rect2i(10, 222, 160, 26)
var max_h := 1 << 20       # the tallest the machine may be (set before bind)
const N_LAMPS := 12

const FACE := "CHESTNUT"
const SHADE := "MAHOGANY"
const LIGHT := "SIENNA"
const WORN := "TAWNY"

var board: HewBoard
var title := "MINING"
var grade := 1
var s: Hew
## Her hopper this trip: {total, left} (World.mining); {} at the face.
var trip := {}
## Working the Face: no ship, so the gauge stays dark.
var face := false
var _down := -1
var _flash := 0.0

func _init() -> void:
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_PASS
	board = HewBoard.new()
	add_child(board)

func bind(engine: Hew) -> void:
	s = engine
	var c := (W - 4) / Hew.W
	while c > HewBoard.CELL and _height(c) > max_h:
		c -= 1
	board.cell = c
	board.side = c * Hew.W
	board.bind(engine)
	BOARD_AT = Vector2i((W - board.side) / 2, 43)
	board.position = Vector2(BOARD_AT)
	var row := BOARD_AT.y + board.side + 3
	GAUGE = Rect2i(4, row, 40, 12)
	LAMPS = Rect2i(46, row, W - 50, 12)
	WELL = Rect2i(1, 40, W - 2, row + 12 + 3 - 40)
	BAR = Rect2i(10, WELL.end.y + 6, 160, 26)
	H = _height(c)
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	queue_redraw()

func _height(c: int) -> int:
	return 43 + c * Hew.W + 3 + 12 + 3 + 6 + 26 + 14

func _process(d: float) -> void:
	_flash = maxf(0.0, _flash - d)
	queue_redraw()

func _c(n: String) -> Color:
	return Pal.named(n)

func _draw() -> void:
	_housing()
	_nameplate()
	_hopper(Rect2i(8, 23, 164, 13))
	_gauge(GAUGE)
	_jaws()
	_clock()
	_bar()
	_lip()

func _housing() -> void:
	for y in H:
		var inset := maxi(0, 3 - y)
		_hline(1 + inset, y, W - 2 - inset * 2, _c(FACE))
	_rect(Rect2i(0, 3, 1, H - 3), Pal.VOID)
	_rect(Rect2i(W - 1, 3, 1, H - 3), Pal.VOID)
	for i in 3:
		_px(1 + i, 2 - i, Pal.VOID)
		_px(W - 2 - i, 2 - i, Pal.VOID)
	_hline(4, 0, W - 8, Pal.VOID)
	_hline(4, 1, W - 8, _c(WORN))
	_hline(3, 2, W - 6, _c(LIGHT))
	_rect(Rect2i(1, 3, 2, H - 3), _c(LIGHT))
	_rect(Rect2i(W - 3, 3, 2, H - 3), _c(SHADE))
	_hline(3, 38, W - 6, _c(SHADE))
	_hline(3, 39, W - 6, _c(LIGHT))
	_rect(WELL, Pal.VOID)
	_hline(WELL.position.x, WELL.end.y, WELL.size.x, _c(LIGHT))
	# timber bracing in the well, behind the rock (Cinder Cut's diagonals)
	for k in 3:
		var x0 := WELL.position.x + 16 + k * 52
		for t in 30:
			_px(x0 + t, WELL.position.y + 2 + t, Pal.ESPRESSO)
			_px(x0 + t + 1, WELL.position.y + 2 + t, Pal.ESPRESSO)
	# hazard stripes on the well's lip
	for x in range(WELL.position.x, WELL.end.x, 6):
		_rect(Rect2i(x, WELL.end.y + 1, 3, 1), Pal.MUSTARD)
		_rect(Rect2i(x + 3, WELL.end.y + 1, 3, 1), Pal.CHAR)
	for p in [Vector2i(5, 5), Vector2i(W - 7, 5), Vector2i(5, 32), Vector2i(W - 7, 32),
			Vector2i(4, BAR.position.y), Vector2i(W - 6, BAR.position.y), Vector2i(4, BAR.end.y - 2), Vector2i(W - 6, BAR.end.y - 2)]:
		_rect(Rect2i(p, Vector2i(2, 2)), Pal.GUNMETAL)
		_px(p.x, p.y, Pal.MIST)
		_px(p.x + 1, p.y + 1, Pal.SOOT)
	for q in [Vector2i(28, BAR.end.y + 2), Vector2i(97, BAR.end.y + 3)]:
		_px(q.x, q.y, _c(SHADE))
		_px(q.x, q.y + 1, Pal.SOOT)

func _nameplate() -> void:
	var f := PixelFont.get_font()
	var hf := HeadingFont.get_font()
	var tw := int(hf.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x)
	var plate := Rect2i(9, 5, tw + 12, 15)
	_inset_box(plate, Pal.GUNMETAL, Pal.STEEL, Pal.SOOT)
	_px(plate.position.x + 2, plate.position.y + 2, Pal.MIST)
	_px(plate.end.x - 3, plate.position.y + 2, Pal.MIST)
	draw_string(hf, Vector2(plate.position.x + 6, plate.position.y + 3 + HeadingFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.CREAM)
	var g := "GRADE %d" % grade
	var gw := int(f.get_string_size(g, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	draw_string(f, Vector2(W - 9 - gw, 9 + PixelFont.ASCENT), g, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, _c(WORN))
	draw_string(f, Vector2(W - 10 - gw, 8 + PixelFont.ASCENT), g, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.SOOT)
	var lamp := Vector2i(plate.end.x + 6, 10)
	var mult := float(trip.get("mult", 1.0))
	if mult > 1.04:
		# her Helm's multiplier: someone at the scanner found her richer rock
		# the Helm's wheel and the multiplier, after the lamps
		var ic: Array = StatusStrip.ICONS["helm"]
		var ix := lamp.x + 16
		var tw2 := int(f.get_string_size("x%.1f" % mult, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
		_inset_box(Rect2i(ix - 3, 6, tw2 + 15, 13), Pal.SOOT, _c(SHADE), Pal.GUNMETAL)
		for yy in ic.size():
			for xx in String(ic[yy]).length():
				if String(ic[yy])[xx] == "#":
					_px(ix + xx, 9 + yy, Pal.LEMON)
		draw_string(f, Vector2(ix + 9, 8 + PixelFont.ASCENT), "x%.1f" % mult, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.LEMON)
	var working := s != null and s.live()
	_lamp(lamp, Pal.GREEN if s != null and s.cleared() else Pal.PINE, s != null and s.cleared())
	_lamp(lamp + Vector2i(8, 0), Pal.RED, working and int(Time.get_ticks_msec() / 500) % 2 == 0)

func _lamp(p: Vector2i, c: Color, on: bool) -> void:
	_rect(Rect2i(p - Vector2i(1, 1), Vector2i(6, 6)), Pal.SOOT)
	_rect(Rect2i(p, Vector2i(4, 4)), c if on else Pal.GUNMETAL)
	if on:
		_px(p.x, p.y, Pal.BONE)

## ROCK n/3, then the hopper: ten scoop marks, filled as the credit passes
## each; the pale ones are what the pressed seam would add.
func _hopper(r: Rect2i) -> void:
	_inset_box(r, Pal.SOOT, _c(SHADE), _c(LIGHT))
	if s == null:
		return
	var f := PixelFont.get_font()
	var word := "ROCK %d/%d" % [mini(s.rock + 1, s.rocks_total), s.rocks_total]
	draw_string(f, Vector2(r.position.x + 3, r.position.y + 3 + PixelFont.ASCENT), word, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MUSTARD)
	var x0 := r.position.x + 9 + int(f.get_string_size("ROCK 3/3", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	var have := s.mark_now() if s.live() else (int(s.marks[-1]) if not s.marks.is_empty() else 0)
	var would := mini(Hew.SCOOP_MARKS, (s.bar + board.preview()) * Hew.SCOOP_MARKS / maxi(1, s.need)) if s.live() else have
	var pitch := mini(10, (r.end.x - 4 - x0) / Hew.SCOOP_MARKS)
	for i in Hew.SCOOP_MARKS:
		var p := Vector2i(x0 + i * pitch, r.position.y + 3)
		var got := i < have
		var pale := not got and i < would
		_rect(Rect2i(p, Vector2i(7, 7)), Pal.UMBER if got else (Pal.SAND if pale else Pal.GUNMETAL))
		_rect(Rect2i(p + Vector2i(1, 1), Vector2i(5, 5)), Pal.COPPER if got else (Pal.PARCHMENT if pale else Pal.SOOT))
		if got:
			_px(p.x + 1, p.y + 1, Pal.PEACH)

## Scoops still to cut on this trip: the count, and a bar that is full when
## she reaches the field and empty when she can head home.
func _gauge(r: Rect2i) -> void:
	_inset_box(r, Pal.CHAR, Pal.VOID, Pal.GUNMETAL)
	var tot := int(trip.get("total", 0))
	if tot <= 0 or face:
		return
	var left := maxi(0, int(trip.get("left", 0)) - roundi((s.scoops() if s != null else 0) * float(trip.get("mult", 1.0))))
	var f := PixelFont.get_font()
	var t := str(left)
	var tw := int(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	draw_string(f, Vector2(r.position.x + 3, r.position.y + 3 + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MUSTARD)
	var inner := Rect2i(r.position.x + tw + 5, r.position.y + 3, r.size.x - tw - 8, r.size.y - 6)
	_rect(inner, Pal.SOOT)
	var wid := roundi(inner.size.x * float(left) / tot)
	_rect(Rect2i(inner.position, Vector2i(wid, inner.size.y)), Pal.RUST)
	for x in range(inner.position.x + 2, inner.position.x + wid, 3):
		_rect(Rect2i(x, inner.position.y, 1, inner.size.y), Pal.MAHOGANY)
	if wid > 0:
		_hline(inner.position.x, inner.position.y, wid, Pal.PEACH)

## The grapple's jaws at the rock's corners.
func _jaws() -> void:
	var b := Rect2i(BOARD_AT, Vector2i(board.side, board.side))
	for c in [[b.position.x - 2, b.position.y - 2, 1, 1], [b.end.x - 5, b.position.y - 2, -1, 1],
			[b.position.x - 2, b.end.y - 5, 1, -1], [b.end.x - 5, b.end.y - 5, -1, -1]]:
		var x: int = c[0]
		var y: int = c[1]
		var sx: int = c[2]
		var sy: int = c[3]
		for k in 7:
			_px(x + (k if sx > 0 else -k) + (0 if sx > 0 else 6), y + (0 if sy > 0 else 6), Pal.PEWTER)
			_px(x + (0 if sx > 0 else 6), y + (k if sy > 0 else -k) + (0 if sy > 0 else 6), Pal.PEWTER)

## The grapple clock: twelve red work lamps, one winking out per twelfth.
func _clock() -> void:
	var r := LAMPS
	_rect(r, Pal.SOOT)
	if s == null:
		return
	var share := clampf(s.clock / maxf(1.0, s.think), 0.0, 1.0) if s.live() else 0.0
	var lit := ceili(share * N_LAMPS)
	var pitch := r.size.x / N_LAMPS
	var blink := int(Time.get_ticks_msec() / 250) % 2 == 0
	for i in N_LAMPS:
		var p := Vector2i(r.position.x + i * pitch + 2, r.position.y + 3)
		var on := i < lit
		var last := i == lit - 1 and share * N_LAMPS - (lit - 1) < 0.5
		var c := Pal.RED if on else Pal.WINE
		if last and lit <= 3 and blink:
			c = Pal.FLARE
		_rect(Rect2i(p, Vector2i(pitch - 4, 6)), Pal.VOID)
		_rect(Rect2i(p + Vector2i(1, 1), Vector2i(pitch - 6, 4)), c if on else Pal.CHAR)
		if on:
			_px(p.x + 1, p.y + 1, Pal.PEACH)

## The TURN levers: left, up, then the turns in hand, then down, right. The
## lever for the low side now is down already.
const KEYS := [[Hew.LEFT, 10, 32], [Hew.UP, 44, 32], [Hew.DOWN, 104, 32], [Hew.RIGHT, 138, 32]]
const ARROWS := {
	Hew.LEFT: ["..#..", ".##..", "#####", ".##..", "..#.."],
	Hew.RIGHT: ["..#..", "..##.", "#####", "..##.", "..#.."],
	Hew.UP: ["..#..", ".###.", "#####", "..#..", "..#.."],
	Hew.DOWN: ["..#..", "..#..", "#####", ".###.", "..#.."],
}

func _key_rect(k: Array) -> Rect2i:
	return Rect2i(int(k[1]), BAR.position.y, int(k[2]), BAR.size.y)

func _bar() -> void:
	var f := PixelFont.get_font()
	var live := s != null and s.live() and s.tips > 0
	for k in KEYS:
		var r := _key_rect(k)
		var low: bool = s != null and int(k[0]) == s.down
		var on := live and not low
		var pressed: bool = _down == int(k[0]) or low
		var dy := 1 if pressed else 0
		_rect(r.grow(1), Pal.SOOT)
		var bb := Rect2i(r.position + Vector2i(0, dy), r.size - Vector2i(0, dy))
		_rect(bb, Pal.BRASS if on else (Pal.RUST if low else Pal.STONE))
		_hline(bb.position.x, bb.position.y, bb.size.x, Pal.GOLD if on else Pal.CHALK)
		_hline(bb.position.x, bb.end.y - 1, bb.size.x, Pal.UMBER if on else Pal.ASH)
		var a: Array = ARROWS[int(k[0])]
		var ink := Pal.UMBER if on else (Pal.RED if low else Pal.CHAR)
		for y in a.size():
			for x in String(a[y]).length():
				if String(a[y])[x] == "#":
					_px(bb.position.x + bb.size.x / 2 - 2 + x, bb.position.y + bb.size.y / 2 - 3 + y, ink)
	# turns in hand
	var mid := Rect2i(78, BAR.position.y, 24, BAR.size.y)
	_inset_box(mid, Pal.SOOT, _c(SHADE), _c(LIGHT))
	if s == null:
		return
	var t := "TURN"
	var tw := int(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	draw_string(f, Vector2(mid.position.x + (mid.size.x - tw) / 2, mid.position.y + 3 + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MUSTARD if _flash <= 0.0 else Pal.FLARE)
	var n: int = int(s.p.max_tips)
	for i in n:
		var px := mid.position.x + 3 + i * 4
		_rect(Rect2i(px, mid.end.y - 7, 3, 4), Pal.GOLD if i < s.tips else Pal.GUNMETAL)

func _lip() -> void:
	_rect(Rect2i(3, H - 9, W - 6, 9), _c(SHADE))
	_hline(3, H - 9, W - 6, _c(LIGHT))
	for x in [24, 25, 26, 60, 61, 120, 121, 122, 123, 150]:
		_px(x, H - 9, Pal.STEEL)
	_hline(3, H - 1, W - 6, Pal.SOOT)

## No turns left: the count flashes.
func no_turns() -> void:
	_flash = 0.4

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var hit := -1
		for k in KEYS:
			if Rect2(_key_rect(k).grow(2)).has_point(e.position):
				hit = int(k[0])
		if e.pressed and hit >= 0:
			_down = hit
			accept_event()
		elif not e.pressed and _down >= 0:
			if hit == _down:
				turn_pressed.emit(hit)
			_down = -1
			accept_event()

# --- primitives ---------------------------------------------------------------
func _inset_box(r: Rect2i, fill: Color, shadow: Color, light: Color) -> void:
	_rect(r, fill)
	_hline(r.position.x, r.position.y, r.size.x, shadow)
	_rect(Rect2i(r.position.x, r.position.y, 1, r.size.y), shadow)
	_hline(r.position.x, r.end.y - 1, r.size.x, light)
	_rect(Rect2i(r.end.x - 1, r.position.y, 1, r.size.y), light)

func _rect(r: Rect2i, c: Color) -> void:
	draw_rect(Rect2(r), c)

func _hline(x: int, y: int, w: int, c: Color) -> void:
	draw_rect(Rect2(x, y, w, 1), c)

func _px(x: int, y: int, c: Color) -> void:
	draw_rect(Rect2(x, y, 1, 1), c)
