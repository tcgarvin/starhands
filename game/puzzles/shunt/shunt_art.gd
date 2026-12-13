class_name ShuntArt
extends RefCounted
## Pixel art for Shunt, hand-authored as character maps and built once into
## textures. Each tile is a replaceable electrical module plugged into a dark
## switchboard socket (art direction v1). Every colour has its own silhouette,
## so colour is never the only cue.
##
## Map legend: . empty  # face  s shadow  h highlight  m mark  t terminal  T terminal glint

const CELL := 24          # board cell
const COMP := 16          # component envelope, centred in the cell
const INSET := (CELL - COMP) / 2

# Index = tile colour in the engine. The first five (grades 1-29) were picked
# for the widest spread of hue and value.
const COMPONENTS := [
	{"name": "RESISTOR", "face": "ORANGE", "s": "COPPER", "h": "CREAM", "m": "NIGHT", "map": [
		"................",
		"................",
		"................",
		"................",
		"...hhhhhhhhhh...",
		"..h##mm##mm##s..",
		"..h##mm##mm##s..",
		"tth##mm##mm##stt",
		"TTh##mm##mm##sTT",
		"..h##mm##mm##s..",
		"..h##mm##mm##s..",
		"...ssssssssss...",
		"................",
		"................",
		"................",
		"................"]},
	{"name": "OSCILLATOR", "face": "CYAN", "s": "PETROL", "h": "BONE", "m": "NIGHT", "map": [
		"................",
		".......h#.......",
		"......h###......",
		".....h#####.....",
		"....h#######....",
		"...h#########...",
		"..h##mmm#mmm##..",
		".h###m#m#m#m###.",
		".##mmm#mmm#mm#s.",
		"..###########s..",
		"...#########s...",
		"....#######s....",
		".....#####s.....",
		"......###s......",
		".......#s.......",
		"................"]},
	{"name": "DIODE", "face": "RED", "s": "WINE", "h": "APRICOT", "m": "NIGHT", "map": [
		"................",
		"............hh..",
		"..h.........#s..",
		"..h##.......#s..",
		"..h####.....#s..",
		"..h######...#s..",
		"..h########.#s..",
		"..h########.#s..",
		"..########s.#s..",
		"..######s...#s..",
		"..####s.....#s..",
		"..##s.......#s..",
		"..s.........#s..",
		"............ss..",
		"................",
		"................"]},
	{"name": "TRANSISTOR", "face": "GREEN", "s": "PINE", "h": "YELLOW", "m": "NIGHT", "map": [
		"................",
		"................",
		".....hhhhhh.....",
		"....h######s....",
		"...h########s...",
		"...h########s...",
		"...h##mmmm##s...",
		"...h########s...",
		"...h########s...",
		"...ssssssssss...",
		"....t..t..t.....",
		"....t..t..t.....",
		"....t..t..t.....",
		"....T..T..T.....",
		"................",
		"................"]},
	{"name": "INDUCTOR", "face": "VIOLET", "s": "DUSK", "h": "MIST", "m": "MIST", "map": [
		"................",
		"................",
		"................",
		"................",
		"...hh..hh..hh...",
		"..h##hh##hh##s..",
		"..#mm##mm##mm#..",
		"..#mm##mm##mm#..",
		"tt############tt",
		"..###########s..",
		"..sssssssssss...",
		"................",
		"................",
		"................",
		"................",
		"................"]},
	{"name": "BATTERY", "face": "YELLOW", "s": "BRASS", "h": "BONE", "m": "NIGHT", "map": [
		"................",
		"......hhhh......",
		"......h##s......",
		"...hhhhhhhhhh...",
		"...h########s...",
		"...h###mm###s...",
		"...h###mm###s...",
		"...h#mmmmmm#s...",
		"...h#mmmmmm#s...",
		"...h###mm###s...",
		"...h###mm###s...",
		"...h########s...",
		"...h########s...",
		"...ssssssssss...",
		"................",
		"................"]},
	{"name": "CAPACITOR", "face": "BLUE", "s": "ABYSS", "h": "CYAN", "m": "NIGHT", "map": [
		"................",
		"................",
		"...hhhh..hhhh...",
		"...h##s..h##s...",
		"...h##s..h##s...",
		"...h##s..h##s...",
		"...h##s..h##s...",
		"ttth##s..h##sttt",
		"TTTh##s..h##sTTT",
		"...h##s..h##s...",
		"...h##s..h##s...",
		"...h##s..h##s...",
		"...h##s..h##s...",
		"...ssss..ssss...",
		"................",
		"................"]},
]

const SPECIALS := {
	"star": [
		"................",
		"................",
		".......hh.......",
		".......##.......",
		"......h##s......",
		"..hhhhh##sssss..",
		"...h########s...",
		"....h######s....",
		".....h####s.....",
		".....h####s.....",
		"....h##ss##s....",
		"....h#s..h#s....",
		"...h#s....h#s...",
		"...ss......ss...",
		"................",
		"................"],
	"bolt": [
		"................",
		".........hhh....",
		"........h##s....",
		".......h##s.....",
		"......h##s......",
		".....h##s.......",
		"....h#######s...",
		"....ssss##s.....",
		".......h#s......",
		"......h#s.......",
		".....h#s........",
		"....h#s.........",
		"....#s..........",
		"....s...........",
		"................",
		"................"],
	"cell": [
		"................",
		"................",
		".....hhhhhh.....",
		"....h######s....",
		"....h#mmmm#s....",
		"....h#mmmm#s....",
		"....h######s....",
		"....h#mmmm#s....",
		"....h#mmmm#s....",
		"....h######s....",
		"....h#mmmm#s....",
		"....h#mmmm#s....",
		"....h######s....",
		".....ssssss.....",
		"................",
		"................"],
	"anchor": [
		"................",
		"......hhhh......",
		"......h..s......",
		"......hhss......",
		".......hs.......",
		"....hhh##sss....",
		".......#s.......",
		".......#s.......",
		".......#s.......",
		"..h....#s....s..",
		"..h#...#s...#s..",
		"...h#..#s..#s...",
		"....h######s....",
		"......ssss......",
		"................",
		"................"],
}

static var _cache := {}

static func col(name: String) -> Color:
	return Pal.named(name)

## The component texture for a tile: colour index c, or a special kind.
static func tile(c: int, k := "", sc := -1) -> ImageTexture:
	var key := "%d:%s:%d" % [c, k, sc]
	if not _cache.has(key):
		var img: Image
		if c == Shunt.STONE:
			img = _stone()
		elif c == Shunt.SPECIAL:
			var ramp := {"face": "GOLD", "s": "COPPER", "h": "CREAM", "m": "PETROL"}
			if k == "star" and sc >= 0:
				ramp = COMPONENTS[sc]
			elif k == "cell":
				ramp = {"face": "CYAN", "s": "PETROL", "h": "BONE", "m": "GREEN"}
			elif k == "anchor":
				ramp = {"face": "MIST", "s": "STEEL", "h": "BONE", "m": "NIGHT"}
			img = _paint(SPECIALS[k], ramp)
		else:
			img = _paint(COMPONENTS[c].map, COMPONENTS[c])
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]

static func _paint(rows: Array, ramp: Dictionary) -> Image:
	var img := Image.create_empty(COMP, COMP, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var lut := {"#": col(ramp.face), "s": col(ramp.s), "h": col(ramp.h), "m": col(ramp.m),
		"t": Pal.HAZE, "T": Pal.PALE}
	for y in COMP:
		var row: String = rows[y]
		for x in COMP:
			var ch := row[x]
			if lut.has(ch):
				img.set_pixel(x, y, lut[ch])
	return img

static func _stone() -> Image:
	var img := Image.create_empty(COMP, COMP, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(1, 15):
		for x in range(1, 15):
			if (x == 1 or x == 14) and (y == 1 or y == 14):
				continue
			var c := Pal.STEEL
			if x == 1 or y == 1:
				c = Pal.HAZE
			elif x == 14 or y == 14:
				c = Pal.SLATE
			img.set_pixel(x, y, c)
	for p in [[4, 5], [5, 5], [10, 9], [9, 10], [6, 11]]:
		img.set_pixel(p[0], p[1], Pal.SLATE)
	return img

## The socket a component sits in. Lit sockets glow warm brass; dark ones are
## cold recesses. 22x22 with a 1px gap between neighbours.
static func socket(lit: bool) -> ImageTexture:
	var key := "socket:%s" % lit
	if not _cache.has(key):
		var img := Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		for y in range(1, CELL - 1):
			for x in range(1, CELL - 1):
				var c: Color
				if lit:
					# a warm, lit recess: dark enough that components still pop
					c = Pal.RUST
					if x == 1 or y == 1:
						c = Pal.UMBER      # recessed: top-left in shadow
					elif x == CELL - 2 or y == CELL - 2:
						c = Pal.COPPER     # bottom-right catches the glow
				else:
					c = Pal.NIGHT
					if x == 1 or y == 1:
						c = Pal.VOID
					elif x == CELL - 2 or y == CELL - 2:
						c = Pal.DUSK
				img.set_pixel(x, y, c)
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]

## Ordered dither laid over components in dark cells, anchored to the cell
## grid so it never swims. 25% VOID.
static func shade() -> ImageTexture:
	if not _cache.has("shade"):
		var img := Image.create_empty(COMP, COMP, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		for y in COMP:
			for x in COMP:
				if (x % 2 == 0) and ((y + (x / 2)) % 2 == 0):
					img.set_pixel(x, y, Pal.VOID)
		_cache["shade"] = ImageTexture.create_from_image(img)
	return _cache["shade"]
