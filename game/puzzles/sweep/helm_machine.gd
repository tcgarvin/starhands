class_name HelmMachine
extends Control
## The Helm station as one physical machine (art direction v2, "the
## inhabited machine"): a steel-blue enamel casting with a riveted
## nameplate, the contact tally and the sweep counter behind glass, the
## scanner scope in a soot well, and a long brass LOCK bar under it. The
## housing and instruments are code-drawn; the scope is SweepBoard.

signal lock_pressed

const W := 180
## The scope takes the machine's whole width but a thin lip (Tim, 16 Dec:
## use the 180 to the hilt), as big as the phone's height allows (max_h).
const RIM := 1
var H := 241
var WELL := Rect2i(6, 40, 168, 168)
var BAR := Rect2i(10, 211, 160, 16)
var dy := 0                # how far the bar deck sits below its old place
var max_h := 1 << 20       # the tallest the machine may be (set before bind)

# the enamel: steel blue, deep-sea shadow, frost light, ice wear
const FACE := "GLASS"
const SHADE := "DEEPSEA"
const LIGHT := "FROST"
const WORN := "ICE"
const DEEP := "ABYSS"

var board: SweepBoard
var title := "HELM"
var ore := false           # on a mining field: the scanner hunts ore (helm.gd)
var grade := 1
var s: Sweep
var reveal_n := -1        # the reveal's progress through the locked marks
var bar_kick := 0.0
var plotted := false      # the course is plotted (shift cleared)

func _init() -> void:
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_PASS
	board = SweepBoard.new()
	add_child(board)

func bind(engine: Sweep) -> void:
	s = engine
	board.bind(engine)
	var n := engine.w
	var floor_c := board.cell
	var c := (W - 4 - RIM * 2) / n
	while c > floor_c and _height(RIM * 2 + c * n) > max_h:
		c -= 1
	board.set_cell(c, RIM)
	var sd := board.side()
	board.position = Vector2((W - sd) / 2, 41)
	WELL = Rect2i(int(board.position.x) - 1, 40, sd + 2, sd + 2)
	dy = WELL.end.y - 208
	BAR = Rect2i(10, 211 + dy, 160, 16)
	H = _height(sd)
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	queue_redraw()

func _height(sd: int) -> int:
	return 40 + sd + 2 + 33

func _process(d: float) -> void:
	if bar_kick > 0.0:
		bar_kick = maxf(0.0, bar_kick - d)
	queue_redraw()

func _c(n: String) -> Color:
	return Pal.named(n)

func _draw() -> void:
	_housing()
	_nameplate()
	_tally(Rect2i(8, 23, 112, 13))
	_sweeps(Rect2i(122, 23, 50, 13))
	_bar()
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
	_hline(3, 38, W - 6, _c(SHADE))
	_hline(3, 39, W - 6, _c(LIGHT))
	_hline(3, 208 + dy, W - 6, _c(SHADE))
	_hline(3, 209 + dy, W - 6, _c(LIGHT))
	# the scope's bezel: a round-cornered soot well
	_rect(WELL, Pal.SOOT)
	for k in 2:
		_px(WELL.position.x + k, WELL.position.y, _c(FACE))
		_px(WELL.end.x - 1 - k, WELL.position.y, _c(FACE))
		_px(WELL.position.x + k, WELL.end.y - 1, _c(FACE))
		_px(WELL.end.x - 1 - k, WELL.end.y - 1, _c(FACE))
	_px(WELL.position.x, WELL.position.y + 1, _c(FACE))
	_px(WELL.end.x - 1, WELL.position.y + 1, _c(FACE))
	_px(WELL.position.x, WELL.end.y - 2, _c(FACE))
	_px(WELL.end.x - 1, WELL.end.y - 2, _c(FACE))
	# bearing ticks round the scope, every 30 degrees
	var c := Vector2(WELL.position) + Vector2(WELL.size) / 2.0
	for k in 12:
		var a := TAU * k / 12.0
		var dir := Vector2(sin(a), -cos(a))
		var t := dir / maxf(absf(dir.x), absf(dir.y)) * (WELL.size.x / 2.0 - 1.0)
		_px(int(c.x + t.x), int(c.y + t.y), Pal.LEAF if k % 3 else Pal.MINT)
	for p in [Vector2i(5, 5), Vector2i(W - 7, 5), Vector2i(5, 32), Vector2i(W - 7, 32),
			Vector2i(4, 211 + dy), Vector2i(W - 6, 211 + dy), Vector2i(4, 223 + dy), Vector2i(W - 6, 223 + dy)]:
		_screw(p)
	# wear: chipped enamel where hands rest on the bar, a scuffed corner
	for q in [Vector2i(30, 228 + dy), Vector2i(31, 228 + dy), Vector2i(90, 229 + dy), Vector2i(148, 228 + dy),
			Vector2i(3, 120), Vector2i(3, 121), Vector2i(W - 4, 70)]:
		_px(q.x, q.y, _c(DEEP))
		_px(q.x, q.y + 1, Pal.SOOT)
	# the scanner feed coming down from the bridge into the housing
	_rect(Rect2i(146, 0, 3, 6), Pal.GUNMETAL)
	_rect(Rect2i(146, 0, 1, 6), Pal.STEEL)
	_rect(Rect2i(144, 5, 7, 3), Pal.GUNMETAL)
	_hline(144, 5, 7, Pal.STEEL)
	_hline(144, 8, 7, Pal.SOOT)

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
	var scanning := s != null and s.live()
	_lamp(lamp, Pal.GREEN if plotted else Pal.PINE, plotted)
	_lamp(lamp + Vector2i(8, 0), Pal.ORANGE, scanning and int(Time.get_ticks_msec() / 500) % 2 == 0)

func _lamp(p: Vector2i, c: Color, on: bool) -> void:
	_rect(Rect2i(p - Vector2i(1, 1), Vector2i(6, 6)), Pal.SOOT)
	_rect(Rect2i(p, Vector2i(4, 4)), c if on else Pal.GUNMETAL)
	if on:
		_px(p.x, p.y, Pal.BONE)

## The contact tally: one diamond per contact the scanner has. Hollow while
## in hand, ringed while marked, amber once locked; at the reveal each turns
## gold or red. A notch after the goal.
func _tally(r: Rect2i) -> void:
	_inset_box(r, Pal.SOOT, _c(SHADE), _c(LIGHT))
	var f := PixelFont.get_font()
	draw_string(f, Vector2(r.position.x + 3, r.position.y + 3 + PixelFont.ASCENT), "ORE" if ore else "CONTACTS", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.FROST)
	if s == null:
		return
	var x0 := r.position.x + 6 + int(f.get_string_size("ORE" if ore else "CONTACTS", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	var pitch := mini(8, (r.end.x - 4 - x0) / maxi(1, s.mines))
	for i in s.mines:
		var m := Vector2i(x0 + i * pitch + 3, r.position.y + 6)
		var c := Pal.GUNMETAL
		var hi := Pal.GUNMETAL
		var filled := false
		if i < s.locked.size():
			var k: Dictionary = s.locked[i]
			filled = true
			c = Pal.BRASS
			hi = Pal.CREAM
			if int(k.i) < 0:
				c = Pal.ASH
				hi = Pal.STONE
			elif reveal_n > i:
				var ok: bool = s.rev.get(int(k.i), 0) == 1
				c = Pal.GOLD if ok else Pal.RED
				hi = Pal.YELLOW if ok else Pal.ROSE
		elif i < s.locked.size() + s.pending.size():
			c = Pal.ORANGE
			hi = Pal.ORANGE
		for y in range(-3, 4):
			var hw := 3 - absi(y)
			if filled or absi(y) == 3 or hw == 0:
				_hline(m.x - hw, m.y + y, hw * 2 + 1, c)
			else:
				_px(m.x - hw, m.y + y, c)
				_px(m.x + hw, m.y + y, c)
		if filled:
			_px(m.x - 1, m.y - 1, hi)
		if i == s.target - 1 and s.target < s.mines:
			_rect(Rect2i(m.x + pitch / 2 + 1, r.position.y + 2, 1, r.size.y - 4), Pal.MIST)

## Which sweep this is, and the sweep clock draining under it.
func _sweeps(r: Rect2i) -> void:
	_inset_box(r, Pal.SOOT, _c(SHADE), _c(LIGHT))
	if s == null:
		return
	var f := PixelFont.get_font()
	var t := "%d/%d" % [s.turn, s.waves]
	draw_string(f, Vector2(r.position.x + 3, r.position.y + 2 + PixelFont.ASCENT), "SWP", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.FROST)
	var tw := int(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	draw_string(f, Vector2(r.end.x - 3 - tw, r.position.y + 2 + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MINT if s.last_wave() else Pal.BONE)
	var bw := r.size.x - 6
	var k := roundi(bw * (s.clock_share() if s.live() else 0.0))
	_hline(r.position.x + 3, r.end.y - 3, bw, Pal.GUNMETAL)
	var col := Pal.GREEN if s.clock_share() > 0.25 else Pal.ORANGE
	_hline(r.position.x + 3, r.end.y - 3, k, col)

func bar_word() -> String:
	if s == null:
		return ""
	if not s.live():
		if ore:
			return "ORE LOCATED" if plotted else ("ASSAYING" if reveal_n >= 0 else "")
		return "COURSE PLOTTED" if plotted else ("PLOTTING" if reveal_n >= 0 else "")
	var np := s.pending.size()
	if s.last_wave():
		var more := s.hand() - np
		return ("LOCK & ASSAY" if ore else "LOCK & PLOT") if more <= 0 else "MARK %d MORE" % more
	if np == 0:
		return "MARK SOME ORE" if ore else "MARK A CONTACT"
	if np == 1:
		return "LOCK 1 MARK"
	return "LOCK %d  +%d READINGS" % [np, Sweep.CFG.bonus * (np - 1)]

func bar_ready() -> bool:
	if s == null or not s.live():
		return false
	if s.last_wave():
		return s.pending.size() >= s.hand()
	return s.pending.size() > 0

## The LOCK bar: a long brass push-bar under the scope. Its word says what
## it does now.
func _bar() -> void:
	var r := BAR
	var down := 1 if bar_kick > 0.06 else 0
	_rect(r.grow(1), Pal.SOOT)
	var face := Pal.BRASS
	var top := Pal.GOLD
	var low := Pal.RUST
	var ink := Pal.UMBER
	if not bar_ready():
		face = Pal.STONE
		top = Pal.CHALK
		low = Pal.ASH
		ink = Pal.CHAR
	elif s.last_wave():
		face = Pal.GOLD
		top = Pal.CREAM
		low = Pal.BRASS
	var b := Rect2i(r.position + Vector2i(0, down), r.size - Vector2i(0, down))
	_rect(b, face)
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
	_rect(Rect2i(3, H - 11, W - 6, 11), _c(SHADE))
	_hline(3, H - 11, W - 6, _c(LIGHT))
	for x in [24, 25, 26, 60, 61, 120, 121, 122, 123, 150]:
		_px(x, H - 11, Pal.STEEL)
	_hline(3, H - 1, W - 6, Pal.SOOT)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if Rect2(BAR.grow(3)).has_point(e.position):
			bar_kick = 0.12
			lock_pressed.emit()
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
