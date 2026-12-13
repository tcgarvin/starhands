class_name PixelFont
extends RefCounted
## A hand-made 3x5 bitmap font, built into a FontFile at runtime so every
## Label, Button and LineEdit uses real pixels (no smooth system font).
## Lowercase is drawn as uppercase. Glyphs are trimmed to their ink, so
## the font is proportional; digits stay 3 wide so numbers line up.

const SIZE := 5          # font size key and glyph height
const ASCENT := 5
const DESCENT := 2       # gives a 7px line
const SPACE_ADVANCE := 3

const GLYPHS := {
	"A": [".#.", "#.#", "###", "#.#", "#.#"],
	"B": ["##.", "#.#", "##.", "#.#", "##."],
	"C": [".##", "#..", "#..", "#..", ".##"],
	"D": ["##.", "#.#", "#.#", "#.#", "##."],
	"E": ["###", "#..", "##.", "#..", "###"],
	"F": ["###", "#..", "##.", "#..", "#.."],
	"G": [".##", "#..", "#.#", "#.#", ".##"],
	"H": ["#.#", "#.#", "###", "#.#", "#.#"],
	"I": ["###", ".#.", ".#.", ".#.", "###"],
	"J": ["..#", "..#", "..#", "#.#", ".#."],
	"K": ["#.#", "#.#", "##.", "#.#", "#.#"],
	"L": ["#..", "#..", "#..", "#..", "###"],
	"M": ["#.#", "###", "###", "#.#", "#.#"],
	"N": ["##.", "#.#", "#.#", "#.#", "#.#"],
	"O": [".#.", "#.#", "#.#", "#.#", ".#."],
	"P": ["##.", "#.#", "##.", "#..", "#.."],
	"Q": [".#.", "#.#", "#.#", "##.", ".##"],
	"R": ["##.", "#.#", "##.", "#.#", "#.#"],
	"S": [".##", "#..", ".#.", "..#", "##."],
	"T": ["###", ".#.", ".#.", ".#.", ".#."],
	"U": ["#.#", "#.#", "#.#", "#.#", "###"],
	"V": ["#.#", "#.#", "#.#", "#.#", ".#."],
	"W": ["#.#", "#.#", "###", "###", "#.#"],
	"X": ["#.#", "#.#", ".#.", "#.#", "#.#"],
	"Y": ["#.#", "#.#", ".#.", ".#.", ".#."],
	"Z": ["###", "..#", ".#.", "#..", "###"],
	"0": ["###", "#.#", "#.#", "#.#", "###"],
	"1": [".#.", "##.", ".#.", ".#.", "###"],
	"2": ["##.", "..#", ".#.", "#..", "###"],
	"3": ["##.", "..#", ".#.", "..#", "##."],
	"4": ["#.#", "#.#", "###", "..#", "..#"],
	"5": ["###", "#..", "##.", "..#", "##."],
	"6": [".##", "#..", "###", "#.#", "###"],
	"7": ["###", "..#", ".#.", ".#.", ".#."],
	"8": ["###", "#.#", "###", "#.#", "###"],
	"9": ["###", "#.#", "###", "..#", "##."],
	".": ["...", "...", "...", "...", ".#."],
	",": ["...", "...", "...", ".#.", "#.."],
	":": ["...", ".#.", "...", ".#.", "..."],
	";": ["...", ".#.", "...", ".#.", "#.."],
	"!": [".#.", ".#.", ".#.", "...", ".#."],
	"?": ["##.", "..#", ".#.", "...", ".#."],
	"-": ["...", "...", "###", "...", "..."],
	"+": ["...", ".#.", "###", ".#.", "..."],
	"/": ["..#", "..#", ".#.", "#..", "#.."],
	"'": [".#.", ".#.", "...", "...", "..."],
	"\"": ["#.#", "#.#", "...", "...", "..."],
	"(": ["..#", ".#.", ".#.", ".#.", "..#"],
	")": ["#..", ".#.", ".#.", ".#.", "#.."],
	"%": ["#.#", "..#", ".#.", "#..", "#.#"],
	"=": ["...", "###", "...", "###", "..."],
	"<": ["..#", ".#.", "#..", ".#.", "..#"],
	">": ["#..", ".#.", "..#", ".#.", "#.."],
	"*": ["...", "#.#", ".#.", "#.#", "..."],
	"_": ["...", "...", "...", "...", "###"],
	"#": ["#.#", "###", "#.#", "###", "#.#"],
	"$": [".##", "##.", ".#.", ".##", "##."],
}

const MONO := "0123456789"

static var _font: FontFile

static func get_font() -> FontFile:
	if _font == null:
		_font = _build()
	return _font

## Trimmed [x0, width] of a glyph's ink.
static func _ink(rows: Array) -> Vector2i:
	var lo := 3
	var hi := -1
	for r in rows:
		for x in 3:
			if r[x] == "#":
				lo = mini(lo, x)
				hi = maxi(hi, x)
	if hi < 0:
		return Vector2i(0, 0)
	return Vector2i(lo, hi - lo + 1)

static func _build() -> FontFile:
	var keys := GLYPHS.keys()
	var cell := 4
	var img := Image.create_empty(cell * keys.size(), SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var f := FontFile.new()
	f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	f.hinting = TextServer.HINTING_NONE
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	f.fixed_size = SIZE
	f.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_INTEGER_ONLY
	f.allow_system_fallback = false
	var sz := Vector2i(SIZE, 0)
	f.set_cache_ascent(0, SIZE, ASCENT)
	f.set_cache_descent(0, SIZE, DESCENT)
	var i := 0
	var placed := {}
	for k in keys:
		var rows: Array = GLYPHS[k]
		var ink := _ink(rows)
		var x0: int = 0 if MONO.contains(k) else ink.x
		var w: int = 3 if MONO.contains(k) else ink.y
		for y in SIZE:
			for x in w:
				if rows[y][x0 + x] == "#":
					img.set_pixel(i * cell + x, y, Color.WHITE)
		placed[k] = Rect2(i * cell, 0, w, SIZE)
		i += 1
	f.set_texture_image(0, sz, 0, img)
	for k in keys:
		var r: Rect2 = placed[k]
		var codes := [k.unicode_at(0)]
		var lower: String = k.to_lower()
		if lower != k:
			codes.append(lower.unicode_at(0))
		for code in codes:
			f.set_glyph_texture_idx(0, sz, code, 0)
			f.set_glyph_uv_rect(0, sz, code, r)
			f.set_glyph_size(0, sz, code, r.size)
			f.set_glyph_offset(0, sz, code, Vector2(0, -ASCENT))
			f.set_glyph_advance(0, SIZE, code, Vector2(r.size.x + 1, 0))
	var space := " ".unicode_at(0)
	f.set_glyph_advance(0, SIZE, space, Vector2(SPACE_ADVANCE, 0))
	f.set_glyph_size(0, sz, space, Vector2.ZERO)
	f.set_glyph_uv_rect(0, sz, space, Rect2())
	return f
