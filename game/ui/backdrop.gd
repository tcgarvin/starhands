class_name Backdrop
extends Node2D
## The room around the game: riveted hull plating, ribs and pipe runs, kept
## to the low navy values so panels and puzzles stay the brightest thing on
## screen (art direction: backgrounds quieter than the play layer). A few
## indicator lamps blink so the room feels powered and lived in.
## Styles: "hull" (aboard ship), "port" (a station concourse, warmer trim),
## "title" (hull with a big porthole onto space).

var style := "hull":
	set(v):
		if v != style:
			style = v
			_tex = null
			queue_redraw()

var _tex: ImageTexture
var _size := Vector2i.ZERO
var _lamps: Array = []     # [pos, colour_on, period, phase]
var _t := 0.0

func _process(d: float) -> void:
	_t += d
	var s := Vector2i(get_viewport_rect().size)
	if s != _size:
		_size = s
		_tex = null
	queue_redraw()

func _draw() -> void:
	if _tex == null:
		_build()
	draw_texture(_tex, Vector2.ZERO)
	for l in _lamps:
		var on: bool = fmod(_t + l[3], l[2]) < l[2] * 0.6
		draw_rect(Rect2(l[0], Vector2(2, 2)), l[1] if on else Pal.UMBER)

func _build() -> void:
	var w := maxi(1, _size.x)
	var h := maxi(1, _size.y)
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Pal.VOID)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(style)
	_lamps = []
	var trim := Pal.RUST if style == "port" else Pal.SLATE
	# hull plates on a square grid (staggered rows read as brickwork)
	var pw := 42
	var ph := 36
	for row in range(0, h / ph + 1):
		for col in range(0, w / pw + 2):
			_plate(img, 6 + col * pw, row * ph, pw, ph, rng)
	# vertical ribs at the sides, where the screen edge frames the content
	for x in [0, w - 6]:
		_fill(img, x, 0, 6, h, Pal.DUSK)
		_fill(img, x + 1, 0, 1, h, Pal.SLATE)
		_fill(img, x + 5, 0, 1, h, Pal.NIGHT)
		for y in range(10, h, 24):
			_fill(img, x + 2, y, 2, 2, trim)
			_px(img, x + 2, y, Pal.STEEL if style != "port" else Pal.COPPER)
	# a pipe run near the bottom with brass couplings, and a cable tray up top
	var py := h - 14
	_fill(img, 0, py, w, 5, Pal.DUSK)
	_fill(img, 0, py, w, 1, Pal.STEEL)
	_fill(img, 0, py + 4, w, 1, Pal.NIGHT)
	for x in range(18, w, 52):
		_fill(img, x, py - 1, 4, 7, Pal.RUST)
		_fill(img, x, py - 1, 4, 1, Pal.COPPER)
		_fill(img, x + 1, py, 1, 4, Pal.COPPER)
	_fill(img, 0, 3, w, 2, Pal.NIGHT)
	for x in range(6, w, 9):
		_px(img, x, 2, Pal.DUSK)
	# indicator lamps on the ribs
	for i in 3:
		var lx := 2 if i % 2 == 0 else w - 4
		var ly := 30 + i * (h / 3)
		_fill(img, lx - 1, ly - 1, 4, 4, Pal.NIGHT)
		_lamps.append([Vector2(lx, ly), [Pal.GREEN, Pal.GOLD, Pal.CYAN][i], rng.randf_range(1.6, 3.5), rng.randf() * 3.0])
	if style == "title":
		_porthole(img, w / 2, 62, 38)
	_tex = ImageTexture.create_from_image(img)

func _plate(img: Image, x: int, y: int, pw: int, ph: int, rng: RandomNumberGenerator) -> void:
	_fill(img, x, y, pw, ph, Pal.NIGHT)
	_fill(img, x, y, pw - 1, 1, Pal.DUSK)      # light catches the top edge
	_fill(img, x, y + ph - 1, pw, 1, Pal.VOID) # seams
	_fill(img, x + pw - 1, y, 1, ph, Pal.VOID)
	if rng.randf() < 0.15:
		# an access hatch: a recessed panel with a little brass latch
		_fill(img, x + 8, y + 9, pw - 17, ph - 19, Pal.VOID)
		_fill(img, x + 9, y + 10, pw - 19, ph - 21, Pal.NIGHT)
		_fill(img, x + 9, y + ph - 12, pw - 19, 1, Pal.DUSK)
		_px(img, x + pw / 2, y + 10, Pal.RUST)
	for c in [Vector2i(2, 3), Vector2i(pw - 4, 3)]:
		_px(img, x + c.x, y + c.y, Pal.SLATE)
		_px(img, x + c.x, y + c.y + 1, Pal.VOID)

func _porthole(img: Image, cx: int, cy: int, r: int) -> void:
	for y in range(-r - 4, r + 5):
		for x in range(-r - 4, r + 5):
			var d := sqrt(x * x + y * y)
			var col: Color
			if d <= r:
				col = Pal.VOID
			elif d <= r + 1:
				col = Pal.RUST
			elif d <= r + 3:
				col = Pal.BRASS if (x + y) < 0 else Pal.COPPER
			elif d <= r + 4:
				col = Pal.VOID
			else:
				continue
			_px(img, cx + x, cy + y, col)
	# stars and a planet limb through the glass
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 40:
		var a := rng.randf() * TAU
		var rr := sqrt(rng.randf()) * (r - 2)
		_px(img, cx + int(cos(a) * rr), cy + int(sin(a) * rr), Pal.MIST if i % 4 == 0 else Pal.STEEL)
	for y in range(0, r):
		for x in range(-r, r):
			var px := cx + x
			var py := cy + y
			var pd := sqrt(pow(x + 10, 2) + pow(y - r - 30, 2))
			if pd < r + 22 and sqrt(x * x + y * y) <= r:
				_px(img, px, py, Pal.ORBIT if pd < r + 19 else Pal.BLUE)
	for i in 3:
		_px(img, cx - r / 2 + i, cy - r / 2 - i, Pal.STEEL)   # glint on the glass

func _fill(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	var r := Rect2i(x, y, w, h).intersection(Rect2i(0, 0, img.get_width(), img.get_height()))
	if r.size.x > 0 and r.size.y > 0:
		img.fill_rect(r, c)

func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)
