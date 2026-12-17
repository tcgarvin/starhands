class_name EngineMachine
extends Control
## The Engine station as one physical machine (art direction v2, "the
## inhabited machine"; Codex: a chunky mustard-enamel casting): a riveted
## nameplate, the drive gauge and the breaker lamps behind glass, the
## conduit in a soot well, and a long brass boost bar under it. The housing
## and instruments are code-drawn; the conduit is BurnBoard.

signal boost_pressed
signal swap_pressed

const W := 180
## The conduit takes the machine's whole width but a thin rim (Tim, 16 Dec:
## use the 180 to the hilt), as big as the phone's height allows (max_h).
const RIM := 1
var H := 241
var BOARD_POS := Vector2i(6, 40)
var BAR := Rect2i(10, 211, 160, 16)
var dy := 0                  # how far the bar deck sits below its old place
var max_h := 1 << 20         # the tallest the machine may be (set before bind)

# the enamel: mustard, ochre shadow, lemon light, parchment wear
const FACE := "MUSTARD"
const SHADE := "OCHRE"
const LIGHT := "LEMON"
const WORN := "PARCHMENT"
const DEEP := "DUNE"

var board: BurnBoard
var title := "ENGINE"
var grade := 1
var drive := 0.0             # 0..1 of the gauge
var breakers := 2
var breakers_max := 2
var mult := 1                # boost multiplier now (1 = not boosting)
var bar_mode := "light"      # light, boost, boosting, short, off
var bar_kick := 0.0
var lit := false             # the drive is lit (shift cleared)
## The swap key, right of the boost bar, from the grade that deals swap
## tokens (has_swap, set before bind). swap: none, held or armed.
var has_swap := false
var swap := "none"
var KEY := Rect2i()
var key_kick := 0.0

func _init() -> void:
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_PASS
	board = BurnBoard.new()
	board.position = Vector2(BOARD_POS)
	add_child(board)

## Lay the machine out round its conduit (after board.bind: it needs the size).
func bind(engine: Burn) -> void:
	board.bind(engine)
	var c := (W - 2 - RIM * 2) / maxi(engine.w, 1)
	while c > BurnArt.CELL and _height(RIM * 2 + c * engine.h) > max_h:
		c -= 1
	board.set_cell(c, RIM)
	BOARD_POS = Vector2i((W - board.side_w()) / 2, 40)
	board.position = Vector2(BOARD_POS)
	dy = BOARD_POS.y + board.side_h() + 1 - 208
	BAR = Rect2i(10, 211 + dy, 160, 16)
	if has_swap:
		BAR = Rect2i(10, 211 + dy, 126, 16)
		KEY = Rect2i(140, 211 + dy, 30, 16)
	H = _height(board.side_h())
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	queue_redraw()

func _height(sh: int) -> int:
	return 40 + sh + 1 + 33

func _process(d: float) -> void:
	if bar_kick > 0.0:
		bar_kick = maxf(0.0, bar_kick - d)
	if key_kick > 0.0:
		key_kick = maxf(0.0, key_kick - d)
	queue_redraw()

func _c(n: String) -> Color:
	return Pal.named(n)

func _draw() -> void:
	_housing()
	_nameplate()
	_gauge(Rect2i(8, 23, 118, 13))
	_breakers(Rect2i(128, 23, 44, 13))
	_bar()
	if has_swap:
		_key()
	_lip()

# --- housing ---------------------------------------------------------------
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
	# decks: instruments, conduit, boost bar
	_hline(3, 38, W - 6, _c(SHADE))
	_hline(3, 39, W - 6, _c(LIGHT))
	_hline(3, 208 + dy, W - 6, _c(SHADE))
	_hline(3, 209 + dy, W - 6, _c(LIGHT))
	for p in [Vector2i(5, 5), Vector2i(W - 7, 5), Vector2i(5, 32), Vector2i(W - 7, 32),
			Vector2i(4, 211 + dy), Vector2i(W - 6, 211 + dy), Vector2i(4, 223 + dy), Vector2i(W - 6, 223 + dy)]:
		_screw(p)
	# heat: the enamel is scorched brown round the conduit well and chipped
	# where hands rest on the bar
	for x in range(maxi(3, BOARD_POS.x - 2), mini(W - 3, BOARD_POS.x + board.side_w() + 3), 7):
		_px(x, BOARD_POS.y - 2, _c(SHADE))
		_px(x + 3, BOARD_POS.y + board.side_h() + 2 if board.s else 169, _c(SHADE))
	for c in [Vector2i(30, 228 + dy), Vector2i(31, 228 + dy), Vector2i(90, 228 + dy), Vector2i(148, 228 + dy), Vector2i(149, 228 + dy),
			Vector2i(3, 100), Vector2i(3, 101), Vector2i(3, 170), Vector2i(W - 4, 60)]:
		_px(c.x, c.y, _c(DEEP))
		_px(c.x, c.y + 1, Pal.SOOT)
	# the fuel line coming down from the room into the housing
	_rect(Rect2i(30, 0, 4, 6), Pal.COPPER)
	_rect(Rect2i(30, 0, 1, 6), Pal.BRASS)
	_rect(Rect2i(33, 0, 1, 6), Pal.RUST)
	_rect(Rect2i(28, 5, 8, 3), Pal.GUNMETAL)
	_hline(28, 5, 8, Pal.STEEL)
	_hline(28, 8, 8, Pal.SOOT)

func _screw(p: Vector2i) -> void:
	_rect(Rect2i(p, Vector2i(2, 2)), Pal.GUNMETAL)
	_px(p.x, p.y, Pal.MIST)
	_px(p.x + 1, p.y + 1, Pal.SOOT)

func _nameplate() -> void:
	var f := PixelFont.get_font()
	var hf := HeadingFont.get_font()
	var tw := int(hf.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x)
	var plate := Rect2i(9, 5, tw + 12, 15)
	_inset_box(plate, Pal.GUNMETAL, Pal.STEEL, Pal.SOOT)
	_px(plate.position.x + 2, plate.position.y + 2, Pal.MIST)
	_px(plate.end.x - 3, plate.position.y + 2, Pal.MIST)
	_px(plate.position.x + 2, plate.end.y - 3, Pal.HAZE)
	_px(plate.end.x - 3, plate.end.y - 3, Pal.HAZE)
	draw_string(hf, Vector2(plate.position.x + 6, plate.position.y + 3 + HeadingFont.ASCENT), title, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.CREAM)
	var g := "GRADE %d" % grade
	var gw := int(f.get_string_size(g, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	draw_string(f, Vector2(W - 9 - gw, 9 + PixelFont.ASCENT), g, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, _c(WORN))
	draw_string(f, Vector2(W - 10 - gw, 8 + PixelFont.ASCENT), g, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, _c(DEEP))
	var lamp := Vector2i(plate.end.x + 6, 10)
	_lamp(lamp, Pal.GREEN if lit else Pal.PINE, lit)
	_lamp(lamp + Vector2i(8, 0), Pal.ORANGE, not lit)

func _lamp(p: Vector2i, c: Color, on: bool) -> void:
	_rect(Rect2i(p - Vector2i(1, 1), Vector2i(6, 6)), Pal.SOOT)
	_rect(Rect2i(p, Vector2i(4, 4)), c if on else Pal.GUNMETAL)
	if on:
		_px(p.x, p.y, Pal.BONE)

## The drive gauge: a row of segments that warm from ember to cream as the
## drive comes up, and the boost multiplier while boosting.
func _gauge(r: Rect2i) -> void:
	_inset_box(r, Pal.SOOT, _c(SHADE), _c(LIGHT))
	var f := PixelFont.get_font()
	var text := "DRIVE"
	draw_string(f, Vector2(r.position.x + 3, r.position.y + 3 + PixelFont.ASCENT), text, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.COPPER)
	var tw := int(f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	var x0 := r.position.x + 5 + tw
	var right := r.end.x - 3
	if mult > 1:
		var m := "x%d" % mult
		var mw := int(f.get_string_size(m, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
		draw_string(f, Vector2(right - mw, r.position.y + 3 + PixelFont.ASCENT), m, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)
		right -= mw + 3
	var segs := 16
	var pitch := maxi(2, (right - x0) / segs)
	var n := roundi(clampf(drive, 0.0, 1.0) * segs)
	var ramp := [Pal.EMBER, Pal.FLARE, Pal.ORANGE, Pal.GOLD, Pal.CREAM]
	for i in segs:
		var on := i < n
		var c: Color = ramp[mini(4, i * 5 / segs)] if on else Pal.GUNMETAL
		if on and i == n - 1:
			c = Pal.BONE
		_rect(Rect2i(x0 + i * pitch, r.position.y + 3, pitch - 1, r.size.y - 6), c)
		if on:
			_hline(x0 + i * pitch, r.position.y + r.size.y - 4, pitch - 1, Pal.EMBER)

## Breaker lamps: red while armed, dark once tripped.
func _breakers(r: Rect2i) -> void:
	_inset_box(r, Pal.SOOT, _c(SHADE), _c(LIGHT))
	var f := PixelFont.get_font()
	draw_string(f, Vector2(r.position.x + 3, r.position.y + 3 + PixelFont.ASCENT), "BRK", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.COPPER)
	for i in breakers_max:
		var p := Vector2i(r.end.x - 9 - i * 8, r.position.y + 4)
		var on := i < breakers
		_rect(Rect2i(p, Vector2i(5, 5)), Pal.WINE if on else Pal.GUNMETAL)
		_rect(Rect2i(p + Vector2i(1, 1), Vector2i(3, 3)), Pal.RED if on else Pal.SOOT)
		if on:
			_px(p.x + 1, p.y + 1, Pal.ROSE)

## The boost bar: a long brass push-bar under the conduit. Its word says
## what it does now.
func _bar() -> void:
	var r := BAR
	var down := 1 if bar_kick > 0.06 or bar_mode == "boosting" else 0
	_rect(r.grow(1), Pal.SOOT)
	var face := Pal.BRASS
	var top := Pal.GOLD
	var low := Pal.RUST
	var ink := Pal.UMBER
	match bar_mode:
		"light":
			face = Pal.FLARE
			top = Pal.ORANGE
			low = Pal.EMBER
			ink = Pal.BONE
		"boosting":
			face = Pal.GOLD
			top = Pal.CREAM
			low = Pal.BRASS
		"short", "off":
			face = Pal.STONE
			top = Pal.CHALK
			low = Pal.ASH
			ink = Pal.CHAR
	var b := Rect2i(r.position + Vector2i(0, down), r.size - Vector2i(0, down))
	_rect(b, face)
	_hline(b.position.x, b.position.y, b.size.x, top)
	_rect(Rect2i(b.position.x, b.position.y, 1, b.size.y), top)
	_hline(b.position.x, b.end.y - 1, b.size.x, low)
	_rect(Rect2i(b.end.x - 1, b.position.y, 1, b.size.y), low)
	# grip ridges at both ends
	for x in [b.position.x + 4, b.position.x + 7, b.end.x - 8, b.end.x - 5]:
		_rect(Rect2i(x, b.position.y + 3, 1, b.size.y - 6), low)
	var word: String = {"light": "LIGHT IT NOW", "boost": "BOOST", "boosting": "BOOSTING  x%d" % mult,
		"short": "BOOST", "off": ""}.get(bar_mode, "")
	var hf := HeadingFont.get_font()
	var ww := int(hf.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x)
	draw_string(hf, Vector2(b.position.x + (b.size.x - ww) / 2, b.position.y + 3 + HeadingFont.ASCENT), word, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, ink)

## The swap key: dark with a dim token when no swap is held, teal and lit
## when one is, pressed in and flashing while armed.
func _key() -> void:
	var r := KEY
	var down := 1 if key_kick > 0.06 or swap == "armed" else 0
	_rect(r.grow(1), Pal.SOOT)
	var face := Pal.GUNMETAL
	var top := Pal.STEEL
	var low := Pal.SOOT
	match swap:
		"held":
			face = Pal.PETROL
			top = Pal.TEAL
			low = Pal.DEEPSEA
		"armed":
			var on := int(Time.get_ticks_msec() / 150) % 2 == 0
			face = Pal.TEAL if on else Pal.PETROL
			top = Pal.CYAN
			low = Pal.DEEPSEA
	var b := Rect2i(r.position + Vector2i(0, down), r.size - Vector2i(0, down))
	_rect(b, face)
	_hline(b.position.x, b.position.y, b.size.x, top)
	_rect(Rect2i(b.position.x, b.position.y, 1, b.size.y), top)
	_hline(b.position.x, b.end.y - 1, b.size.x, low)
	_rect(Rect2i(b.end.x - 1, b.position.y, 1, b.size.y), low)
	var tex := BurnArt.swap_sprite(swap != "none")
	var at := b.position + Vector2i((b.size.x - 10) / 2, (b.size.y - 10) / 2)
	if swap == "none":
		# no swap held: just the socket the token sits in
		_rect(Rect2i(at + Vector2i(1, 1), Vector2i(8, 8)), Pal.SOOT)
		_rect(Rect2i(at + Vector2i(2, 2), Vector2i(6, 6)), Pal.IRON)
	else:
		draw_texture(tex, Vector2(at))

func _lip() -> void:
	_rect(Rect2i(3, H - 11, W - 6, 11), _c(SHADE))
	_hline(3, H - 11, W - 6, _c(LIGHT))
	for x in [24, 25, 26, 60, 61, 120, 121, 122, 123, 150]:
		_px(x, H - 11, Pal.STEEL)
	_hline(3, H - 1, W - 6, Pal.SOOT)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if Rect2(BAR.grow(3)).has_point(e.position):
			bar_kick = 0.12
			boost_pressed.emit()
			accept_event()
		elif has_swap and Rect2(KEY.grow(3)).has_point(e.position):
			key_kick = 0.12
			swap_pressed.emit()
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
