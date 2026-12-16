class_name CargoMachine
extends Control
## The Cargo station as one machine (art direction v2): the transfer lift's
## control stand, olive-drab enamel with a riveted nameplate; a tally of the
## batch's gold crates behind glass; the lift bay in a soot well with the
## manifest gauge down its left side (crates still to move this turnaround,
## robots and hands together; the notch is where unloading turns to loading)
## and a lamp per batch down its right; and a brass PASS bar you hold to
## call the next tier up now (Tim, on Logjam: on a hold, so a stray tap
## doesn't cost a tier). The bay is HoistBoard.

signal pass_held
signal pass_tapped

const W := 180
## The bay takes the machine's whole width but a thin rim (Tim, 16 Dec: use
## the 180 to the hilt), as big as the phone's height allows (max_h). Under
## it, one row: the manifest gauge (left) and a lamp per batch (right).
const RIM := 1
var H := 262
var WELL := Rect2i(6, 40, 168, 191)
var GAUGE := Rect2i(4, 210, 100, 12)
var BATCHES := Vector2i(110, 213)
var BAR := Rect2i(10, 234, 160, 16)
var max_h := 1 << 20       # the tallest the machine may be (set before bind)
const HOLD_SECS := 0.5

const FACE := "OLIVE"
const SHADE := "BOG"
const LIGHT := "LICHEN"
const WORN := "FERN"
const DEEP := "SOOT"

var board: HoistBoard
var title := "CARGO"
var grade := 1
var s: Hoist
## The ship's turnaround: {total, left, unload, phase} (World.turnaround).
var turn := {}
## Restowing: no manifest, so the tally reads RESTOW and the gauge stays dark.
var restow := false
var _hold := -1.0            # seconds the PASS bar has been held (-1: not)
var _flash := 0.0

func _init() -> void:
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_PASS
	board = HoistBoard.new()
	add_child(board)

func bind(engine: Hoist) -> void:
	s = engine
	board.bind(engine)
	var c := (W - 2 - RIM * 2) / maxi(1, engine.w)
	while c > 16 and _height(c) > max_h:
		c -= 1
	board.set_cell(c, RIM)
	board.position = Vector2((W - board.width()) / 2, 41)
	var row := 41 + board.height() + 3
	# batch lamps right-aligned, the gauge takes the rest
	var lamps := engine.sizes.size() * 9
	BATCHES = Vector2i(W - 6 - lamps + 2, row + 3)
	GAUGE = Rect2i(4, row, W - 8 - lamps - 6, 12)
	WELL = Rect2i(1, 40, W - 2, row + 12 + 3 - 40)
	BAR = Rect2i(10, WELL.end.y + 3, 160, 16)
	H = _height(c)
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	queue_redraw()

func _height(c: int) -> int:
	var bay := RIM * 2 + c * ((s.h if s else 10) + 1) + HoistBoard.GAP
	return 41 + bay + 3 + 12 + 3 + 3 + 16 + 12

func _process(d: float) -> void:
	if _hold >= 0.0:
		_hold += d
		if _hold >= HOLD_SECS:
			_hold = -1.0
			_flash = 0.25
			pass_held.emit()
	_flash = maxf(0.0, _flash - d)
	queue_redraw()

func _c(n: String) -> Color:
	return Pal.named(n)

func _draw() -> void:
	_housing()
	_nameplate()
	_tally(Rect2i(8, 23, 164, 13))
	_gauge(GAUGE)
	_batches(BATCHES)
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
	_rect(WELL, Pal.SOOT)
	_hline(WELL.position.x, WELL.position.y, WELL.size.x, Pal.VOID)
	_hline(WELL.position.x, WELL.end.y, WELL.size.x, _c(LIGHT))
	# hazard stripes on the well's lip, where the lift comes up
	for x in range(WELL.position.x, WELL.end.x, 6):
		_rect(Rect2i(x, WELL.end.y + 1, 3, 1), Pal.MUSTARD)
		_rect(Rect2i(x + 3, WELL.end.y + 1, 3, 1), Pal.CHAR)
	for p in [Vector2i(5, 5), Vector2i(W - 7, 5), Vector2i(5, 32), Vector2i(W - 7, 32),
			Vector2i(4, BAR.position.y), Vector2i(W - 6, BAR.position.y), Vector2i(4, BAR.end.y - 2), Vector2i(W - 6, BAR.end.y - 2)]:
		_rect(Rect2i(p, Vector2i(2, 2)), Pal.GUNMETAL)
		_px(p.x, p.y, Pal.MIST)
		_px(p.x + 1, p.y + 1, Pal.SOOT)
	# chipped enamel where hands rest, and the lift's hydraulic line
	for q in [Vector2i(28, BAR.end.y + 2), Vector2i(29, BAR.end.y + 2), Vector2i(97, BAR.end.y + 3)]:
		_px(q.x, q.y, _c(SHADE))
		_px(q.x, q.y + 1, Pal.SOOT)
	_rect(Rect2i(150, 0, 3, 6), Pal.GUNMETAL)
	_rect(Rect2i(150, 0, 1, 6), Pal.STEEL)
	_rect(Rect2i(148, 5, 7, 3), Pal.GUNMETAL)
	_hline(148, 5, 7, Pal.STEEL)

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
	var working := s != null and s.live()
	_lamp(lamp, Pal.GREEN if s != null and s.cleared() else Pal.PINE, s != null and s.cleared())
	_lamp(lamp + Vector2i(8, 0), Pal.ORANGE, working and int(Time.get_ticks_msec() / 500) % 2 == 0)

func _lamp(p: Vector2i, c: Color, on: bool) -> void:
	_rect(Rect2i(p - Vector2i(1, 1), Vector2i(6, 6)), Pal.SOOT)
	_rect(Rect2i(p, Vector2i(4, 4)), c if on else Pal.GUNMETAL)
	if on:
		_px(p.x, p.y, Pal.BONE)

## The job: UNLOAD or LOAD, then one tag per gold crate in this batch,
## filled as each goes.
func _tally(r: Rect2i) -> void:
	_inset_box(r, Pal.SOOT, _c(SHADE), _c(LIGHT))
	if s == null:
		return
	var f := PixelFont.get_font()
	var moved := int(turn.get("total", 0)) - int(turn.get("left", 0)) + s.freed()
	var word := "RESTOW" if restow else "LOAD" if moved >= int(turn.get("unload", 0)) and int(turn.get("total", 0)) > 0 else "UNLOAD"
	draw_string(f, Vector2(r.position.x + 3, r.position.y + 3 + PixelFont.ASCENT), word, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MUSTARD)
	var x0 := r.position.x + 8 + int(f.get_string_size("RESTOW" if restow else "UNLOAD", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	var n: int = int(s.sizes[mini(s.batch, s.sizes.size() - 1)])
	var done: int = n - maxi(0, s.batch_left) if s.live() or s.cleared() else n - maxi(0, s.batch_left)
	var pitch := mini(11, (r.end.x - 4 - x0) / maxi(1, n))
	for i in n:
		var p := Vector2i(x0 + i * pitch, r.position.y + 3)
		var got := i < done
		_rect(Rect2i(p, Vector2i(8, 7)), Pal.UMBER if got else Pal.GUNMETAL)
		_rect(Rect2i(p + Vector2i(1, 1), Vector2i(6, 5)), Pal.GOLD if got else Pal.SOOT)
		if got:
			_px(p.x + 1, p.y + 1, Pal.IVORY)
			_hline(p.x + 2, p.y + 3, 4, Pal.BRASS)

## Crates still on her manifest this turnaround: the count, and a bar that
## is full when she's just in and empty when she can cast off. The notch is
## the turn from unloading to loading.
func _gauge(r: Rect2i) -> void:
	_inset_box(r, Pal.CHAR, Pal.VOID, Pal.GUNMETAL)
	var tot := int(turn.get("total", 0))
	if tot <= 0:
		return
	# what this shift has moved shows at once (it's settled when you hand in)
	var left := maxi(0, int(turn.get("left", 0)) - (s.freed() if s != null else 0))
	var f := PixelFont.get_font()
	var t := str(left)
	var tw := int(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	draw_string(f, Vector2(r.position.x + 3, r.position.y + 3 + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MUSTARD)
	var inner := Rect2i(r.position.x + tw + 5, r.position.y + 3, r.size.x - tw - 8, r.size.y - 6)
	_rect(inner, Pal.SOOT)
	var wid := roundi(inner.size.x * float(left) / tot)
	_rect(Rect2i(inner.position, Vector2i(wid, inner.size.y)), Pal.OCHRE)
	for x in range(inner.position.x + 2, inner.position.x + wid, 3):
		_rect(Rect2i(x, inner.position.y, 1, inner.size.y), Pal.UMBER)
	if wid > 0:
		_hline(inner.position.x, inner.position.y, wid, Pal.SAND)
	# the notch: once the bar drains past it, unloading is done
	var unload := int(turn.get("unload", 0))
	var nx := inner.position.x + roundi(inner.size.x * float(tot - unload) / tot)
	_rect(Rect2i(nx, r.position.y + 1, 1, r.size.y - 2), Pal.CREAM)

## A lamp per batch down the right of the well: lit once moved.
func _batches(p: Vector2i) -> void:
	if s == null:
		return
	for i in s.sizes.size():
		var q := p + Vector2i(i * 9, 0)
		var c := Pal.GUNMETAL
		if i < s.batch or s.cleared():
			c = Pal.GOLD
		elif i == s.batch:
			c = Pal.ORANGE if int(Time.get_ticks_msec() / 600) % 2 == 0 else Pal.EMBER
		_rect(Rect2i(q - Vector2i(1, 1), Vector2i(7, 7)), Pal.VOID)
		_rect(Rect2i(q, Vector2i(5, 5)), c)
		if c == Pal.GOLD:
			_px(q.x, q.y, Pal.IVORY)

func bar_word() -> String:
	if s == null or not s.live():
		return "" if s == null else ("ALL STOWED" if s.cleared() else "")
	return "HOLD TO PASS"

func _bar() -> void:
	var r := BAR
	var holding := _hold >= 0.0
	var down := 1 if holding or _flash > 0.0 else 0
	_rect(r.grow(1), Pal.SOOT)
	var live := s != null and s.live()
	var face := Pal.BRASS if live else Pal.STONE
	var top := Pal.GOLD if live else Pal.CHALK
	var low := Pal.RUST if live else Pal.ASH
	var ink := Pal.UMBER if live else Pal.CHAR
	var b := Rect2i(r.position + Vector2i(0, down), r.size - Vector2i(0, down))
	_rect(b, face)
	if holding:
		_rect(Rect2i(b.position, Vector2i(roundi(b.size.x * minf(1.0, _hold / HOLD_SECS)), b.size.y)), Pal.GOLD)
	_hline(b.position.x, b.position.y, b.size.x, top)
	_rect(Rect2i(b.position.x, b.position.y, 1, b.size.y), top)
	_hline(b.position.x, b.end.y - 1, b.size.x, low)
	_rect(Rect2i(b.end.x - 1, b.position.y, 1, b.size.y), low)
	for x in [b.position.x + 4, b.position.x + 7, b.end.x - 8, b.end.x - 5]:
		_rect(Rect2i(x, b.position.y + 3, 1, b.size.y - 6), low)
	var word := bar_word()
	var hf := HeadingFont.get_font()
	var ww := int(hf.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x)
	draw_string(hf, Vector2(b.position.x + (b.size.x - ww) / 2, b.position.y + 3 + HeadingFont.ASCENT), word, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, ink)

func _lip() -> void:
	_rect(Rect2i(3, H - 9, W - 6, 9), _c(SHADE))
	_hline(3, H - 9, W - 6, _c(LIGHT))
	for x in [24, 25, 26, 60, 61, 120, 121, 122, 123, 150]:
		_px(x, H - 9, Pal.STEEL)
	_hline(3, H - 1, W - 6, Pal.SOOT)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var on := Rect2(BAR.grow(3)).has_point(e.position)
		if e.pressed and on and s != null and s.live():
			_hold = 0.0
			accept_event()
		elif not e.pressed and _hold >= 0.0:
			if _hold < HOLD_SECS * 0.6:
				pass_tapped.emit()
			_hold = -1.0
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
