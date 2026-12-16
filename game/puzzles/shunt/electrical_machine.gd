class_name ElectricalMachine
extends Control
## The Electrical station as one physical machine (art direction v2, "the
## inhabited machine"): a chipped green enamel housing with a riveted
## nameplate, two instrument windows (charge and clock), the Shunt board in
## an iron well, and an insertion tray holding the module in hand. The
## housing and instruments are code-drawn; the parts are sprites.

const W := 180
## The board takes the machine's whole width but a thin lip (Tim, 16 Dec:
## use the 180 to the hilt): 6 cells of up to 29px, as big as the phone's
## height allows (fit). The tray deck below follows the board down by dy.
const CELL_MAX := (W - 4) / 6
const RIM := 1
var H := 256
var BOARD_POS := Vector2i(9, 40)
var TRAY := Rect2i(75, 208, 30, 30)
var dy := 0                   # how far the tray deck sits below its old place

var board: ShuntBoard
var title := "ELECTRICAL"
var grade := 1
var charge := 0
var charge_max := 30
var clock := 1.0              # 1 = a full think period left
var lit := 0
var lit_of := 16
var hand := {}                # the module in the tray
var tray_kick := 0.0          # >0 while the tray jolts after a push
var power := 0.0              # 0..1, how restored the panel is (lamps)

func _init() -> void:
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_PASS
	board = ShuntBoard.new()
	board.position = Vector2(BOARD_POS)
	add_child(board)
	fit(1 << 20)

## Size the board's cells: the widest that fits 180, smaller only when the
## machine would be taller than max_h.
func fit(max_h: int) -> void:
	var c := CELL_MAX
	while c > ShuntArt.CELL and _height(c) > max_h:
		c -= 1
	board.set_cell(c, RIM)
	var side := board.side_w()
	BOARD_POS = Vector2i((W - side) / 2, 40)
	board.position = Vector2(BOARD_POS)
	board.size = Vector2(side, side)
	dy = BOARD_POS.y + side - 202
	TRAY = Rect2i(75, 208 + dy, 30, 30)
	H = _height(c)
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	queue_redraw()

func _height(c: int) -> int:
	return 40 + RIM * 2 + c * 6 + 54

func _process(d: float) -> void:
	if board._drag.get("axis", "") != "":
		queue_redraw()
	if tray_kick > 0.0:
		tray_kick = maxf(0.0, tray_kick - d)
		queue_redraw()

func _draw() -> void:
	_housing()
	_nameplate()
	_gauge(Rect2i(8, 23, 81, 13), "CHARGE", float(charge) / maxf(1.0, charge_max), Pal.PETROL, Pal.CYAN, Pal.BONE, 20)
	_gauge(Rect2i(91, 23, 81, 13), "CLOCK", clock, Pal.RUST, Pal.ORANGE, Pal.CREAM, 12)
	_well(Rect2i(BOARD_POS.x - 1, BOARD_POS.y - 1, board.side_w() + 2, board.side_h() + 2))
	_tray()
	_counter()
	_lip()

# --- housing ---------------------------------------------------------------
func _housing() -> void:
	# chamfered enamel slab, light from the top-left
	var r := Rect2i(1, 0, W - 2, H)
	for y in r.size.y:
		var inset := maxi(0, 3 - y)
		_hline(r.position.x + inset, r.position.y + y, r.size.x - inset * 2, Pal.ENAMEL)
	_rect(Rect2i(0, 3, 1, H - 3), Pal.VOID)
	_rect(Rect2i(W - 1, 3, 1, H - 3), Pal.VOID)
	for i in 3:
		_px(1 + i, 2 - i, Pal.VOID)
		_px(W - 2 - i, 2 - i, Pal.VOID)
	_hline(4, 0, W - 8, Pal.VOID)
	# bevel: seafoam top/left, oxide bottom/right
	_hline(4, 1, W - 8, Pal.CELADON)
	_hline(3, 2, W - 6, Pal.SEAFOAM)
	_rect(Rect2i(1, 3, 1, H - 3), Pal.SEAFOAM)
	_rect(Rect2i(2, 3, 1, H - 3), Pal.SEAFOAM)
	_rect(Rect2i(W - 2, 3, 1, H - 3), Pal.OXIDE)
	_rect(Rect2i(W - 3, 3, 1, H - 3), Pal.OXIDE)
	# a seam between the instrument deck and the board deck
	_hline(3, 38, W - 6, Pal.OXIDE)
	_hline(3, 39, W - 6, Pal.SEAFOAM)
	_hline(3, 204 + dy, W - 6, Pal.OXIDE)
	_hline(3, 205 + dy, W - 6, Pal.SEAFOAM)
	# screws in the corners of each deck
	for p in [Vector2i(5, 5), Vector2i(W - 7, 5), Vector2i(5, 32), Vector2i(W - 7, 32),
			Vector2i(4, 208 + dy), Vector2i(W - 6, 208 + dy), Vector2i(4, 236 + dy), Vector2i(W - 6, 236 + dy)]:
		_screw(p)
	# wear where hands go: chipped paint around the tray and the left edge
	for c in [Vector2i(70, 206 + dy), Vector2i(71, 206 + dy), Vector2i(108, 241 + dy), Vector2i(109, 241 + dy), Vector2i(110, 241 + dy),
			Vector2i(3, 120), Vector2i(3, 121), Vector2i(3, 150), Vector2i(66, 239 + dy), Vector2i(115, 207 + dy)]:
		_px(c.x, c.y, Pal.GUNMETAL)
		_px(c.x, c.y + 1, Pal.SOOT)
	# the copper feed coming down from the room above into the housing
	_rect(Rect2i(145, 0, 3, 6), Pal.COPPER)
	_rect(Rect2i(145, 0, 1, 6), Pal.BRASS)
	_rect(Rect2i(147, 0, 1, 6), Pal.RUST)
	_rect(Rect2i(143, 5, 7, 3), Pal.GUNMETAL)
	_hline(143, 5, 7, Pal.STEEL)
	_hline(143, 8, 7, Pal.SOOT)

func _screw(p: Vector2i) -> void:
	_rect(Rect2i(p, Vector2i(2, 2)), Pal.GUNMETAL)
	_px(p.x, p.y, Pal.MIST)
	_px(p.x + 1, p.y + 1, Pal.SOOT)

## A riveted iron nameplate with stencilled capitals, and the grade.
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
	# grade printed straight onto the enamel
	var g := "GRADE %d" % grade
	var gw := int(f.get_string_size(g, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	draw_string(f, Vector2(W - 9 - gw, 9 + PixelFont.ASCENT), g, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.OXIDE)
	draw_string(f, Vector2(W - 10 - gw, 8 + PixelFont.ASCENT), g, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.CELADON)
	# two indicator lamps: amber while the panel is dark, green once restored
	var lamp := Vector2i(plate.end.x + 6, 10)
	_lamp(lamp, Pal.GREEN if power >= 1.0 else Pal.PINE, power >= 1.0)
	_lamp(lamp + Vector2i(8, 0), Pal.ORANGE, power < 1.0)

func _lamp(p: Vector2i, c: Color, on: bool) -> void:
	_rect(Rect2i(p - Vector2i(1, 1), Vector2i(6, 6)), Pal.SOOT)
	_rect(Rect2i(p, Vector2i(4, 4)), c if on else Pal.GUNMETAL)
	if on:
		_px(p.x, p.y, Pal.BONE)

## An instrument window: a recessed glass with a stencilled label and a row
## of segment lamps.
func _gauge(r: Rect2i, text: String, v: float, dim: Color, lit_c: Color, hot: Color, segs: int) -> void:
	_inset_box(r, Pal.SOOT, Pal.OXIDE, Pal.SEAFOAM)
	var f := PixelFont.get_font()
	draw_string(f, Vector2(r.position.x + 3, r.position.y + 3 + PixelFont.ASCENT), text, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.SEAFOAM)
	var tw := int(f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	var x0 := r.position.x + 5 + tw
	var avail := r.end.x - 3 - x0
	var pitch := maxi(2, avail / segs)
	var n := roundi(clampf(v, 0.0, 1.0) * segs)
	for i in segs:
		var on := i < n
		var c := lit_c if on else dim
		if on and i == n - 1:
			c = hot
		_rect(Rect2i(x0 + i * pitch, r.position.y + 3, pitch - 1, r.size.y - 6), c if on else Pal.GUNMETAL)
		if on:
			_hline(x0 + i * pitch, r.position.y + r.size.y - 4, pitch - 1, dim)

## The bed the board sits in: the housing's own enamel, no dark frame, so
## the cells that still need power are the only dark thing on the machine
## (Tim, 13 Dec: the navy border said nothing and distracted).
func _well(r: Rect2i) -> void:
	_rect(r.grow(1), Pal.ENAMEL)

## The insertion tray: a deep slot with the module waiting in it.
func _tray() -> void:
	var r := TRAY
	_rect(r.grow(2), Pal.OXIDE)
	_hline(r.position.x - 2, r.end.y + 1, r.size.x + 4, Pal.CELADON)
	_rect(Rect2i(r.end.x + 1, r.position.y - 2, 1, r.size.y + 4), Pal.SEAFOAM)
	# a deeper green slot, not a black hole: only unpowered cells read dark
	_rect(r.grow(1), Pal.PINE)
	_rect(r, Pal.OXIDE)
	_hline(r.position.x, r.position.y, r.size.x, Pal.PINE)
	_rect(Rect2i(r.position.x, r.position.y, 1, r.size.y), Pal.PINE)
	# guide rails
	_hline(r.position.x + 2, r.end.y - 2, r.size.x - 4, Pal.ENAMEL)
	var f := PixelFont.get_font()
	draw_string(f, Vector2(15, r.position.y + 11 + PixelFont.ASCENT), "IN HAND", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.OXIDE)
	draw_string(f, Vector2(14, r.position.y + 10 + PixelFont.ASCENT), "IN HAND", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.CELADON)
	# an arrow etched from the tray toward the board
	for i in 3:
		_hline(r.position.x - 9 + i, r.position.y + 13 + i, 5 - i * 2, Pal.OXIDE)
	var dragging: bool = board._drag.get("axis", "") != "" and absf(board._drag.get("amt", 0.0)) > 0.0
	if not hand.is_empty() and not dragging:
		var jolt := 1 if tray_kick > 0.06 else 0
		var tex := ShuntArt.tile(hand.c, hand.get("k", ""), hand.get("sc", -1))
		var o := r.position + (r.size - Vector2i(ShuntArt.COMP, ShuntArt.COMP)) / 2 + Vector2i(0, jolt)
		draw_texture(tex, o)

## Lit counter: brass digits behind glass, like a meter's odometer.
func _counter() -> void:
	var r := Rect2i(113, TRAY.position.y + 7, 59, 16)
	_inset_box(r, Pal.SOOT, Pal.OXIDE, Pal.SEAFOAM)
	var f := PixelFont.get_font()
	var t := "%d/%d" % [lit, lit_of]
	var tw := int(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	draw_string(f, Vector2(r.end.x - 4 - tw, r.position.y + 4 + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)
	draw_string(f, Vector2(r.position.x + 4, r.position.y + 4 + PixelFont.ASCENT), "LIT", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.COPPER)

func _lip() -> void:
	# the worn bottom lip where tools get rested: bare metal shows through
	_hline(3, H - 12, W - 6, Pal.OXIDE)
	_rect(Rect2i(3, H - 11, W - 6, 11), Pal.OXIDE)
	_hline(3, H - 11, W - 6, Pal.SEAFOAM)
	for x in [24, 25, 26, 60, 61, 120, 121, 122, 123, 150]:
		_px(x, H - 11, Pal.STEEL)
	_hline(3, H - 1, W - 6, Pal.SOOT)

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
