class_name BurnArt
extends RefCounted
## Pixel art for Burn, the Engine station (art v4 rules: materials with
## four shades, collars where pipes meet, top-left light, a soot contact
## line under anything raised). Everything is painted into Images from
## palette colours, so it is always on the Spacehands 96 palette.
##
## A section is a 23 px iron plate with a 7 px conduit running across it.
## Cold conduit is pewter steel. Where the burn has run it glows: cream core,
## orange walls, ember edges. The three oldest runs cool to copper before the
## trail lets them go. Collars sit just inside each edge where sections meet.

const CELL := 23         # the help book's sections; the station's are bigger
const BAND := 7          # the conduit, centred across the cell (8..14 at 23)

# across the conduit, outside edge to outside edge
const COLD := ["SOOT", "PEWTER", "MIST", "MIST", "PEWTER", "IRON", "SOOT"]
const HOT := ["EMBER", "ORANGE", "CREAM", "CREAM", "ORANGE", "FLARE", "EMBER"]
const COOL := ["SOOT", "COPPER", "BRASS", "BRASS", "COPPER", "RUST", "SOOT"]
const COLLAR := ["SOOT", "STEEL", "HAZE", "HAZE", "STEEL", "SLATE", "SOOT"]

static var _cache := {}

static func _c(n: String) -> Color:
	return Pal.named(n)

## A section's texture. k: I L X D S #; r: turn; hot/cool: channel bit masks
## (channel index as in Burn.chans); bolt: bolted.
## n: the section's size (odd or even; everything is laid out from it).
static func tile(k: String, r: int, hot := 0, cool := 0, bolt := false, n := CELL) -> ImageTexture:
	var key := "%s%d:%d:%d:%s:%d" % [k, r, hot, cool, bolt, n]
	if _cache.has(key):
		return _cache[key]
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	_plate(img, k == "#", bolt)
	if k == "#":
		_slag(img)
	elif k == "S":
		_socket(img, r, true)
	elif k == "E":
		_port(img, r, hot)
	else:
		var ch := Burn.chans(k, r)
		# a cross: the second channel (across) goes under the first (up/down)
		var order := range(ch.size())
		if k == "X":
			order = [1, 0]
		for i in order:
			var pal: Array = HOT if (hot >> i) & 1 else (COOL if (cool >> i) & 1 else COLD)
			_channel(img, ch[i][0], ch[i][1], pal, k == "X" and i == 0)
	if bolt:
		_bolts(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

## The iron plate a section is mounted on: seam on the top and left (the
## neighbour's shadow), a lit bevel, a dark return on the bottom and right.
static func _plate(img: Image, slag: bool, bolt: bool) -> void:
	var N := img.get_width()
	var face := "CHAR" if slag else ("IRON" if bolt else "GUNMETAL")
	var lit := "ASH" if slag else ("PEWTER" if bolt else "IRON")
	img.fill(_c(face))
	for i in N:
		img.set_pixel(i, 0, _c("VOID"))
		img.set_pixel(0, i, _c("VOID"))
		img.set_pixel(i, N - 1, _c("SOOT"))
		img.set_pixel(N - 1, i, _c("SOOT"))
	for i in range(1, N - 1):
		img.set_pixel(i, 1, _c(lit))
		img.set_pixel(1, i, _c(lit))
	# a little wear: scuffs in the corners where hands go
	for p in [Vector2i(3, N - 3), Vector2i(4, N - 3), Vector2i(N - 4, 3), Vector2i(N - 3, N - 5)]:
		img.set_pixelv(p, _c("SOOT" if not slag else "VOID"))

## One channel between two sides. Straights run edge to edge; bends arc
## round the corner they share. over: draw soot under it where it crosses.
static func _channel(img: Image, a: int, b: int, pal: Array, over: bool) -> void:
	var N := img.get_width()
	var BAND0 := (N - BAND) / 2
	var straight := (a + 2) % 4 == b
	for y in N:
		for x in N:
			var idx := -1
			var flange := false
			if straight:
				var u := x if a % 2 == 0 else y      # across
				var v := y if a % 2 == 0 else x      # along
				var near_end := v == 1 or v == 2 or v == N - 2 or v == N - 3
				if u >= BAND0 and u < BAND0 + BAND:
					idx = u - BAND0
				elif near_end and (u == BAND0 - 1 or u == BAND0 + BAND):
					idx = 0 if u < BAND0 else BAND - 1
					flange = true
				if idx >= 0 and near_end:
					flange = true
				if over and idx < 0 and (u == BAND0 - 1 or u == BAND0 + BAND):
					img.set_pixel(x, y, _c("SOOT"))
			else:
				var corner := _corner(a, b, N)
				var d := Vector2(x + 0.5, y + 0.5).distance_to(corner)
				var near_end := _near_side(x, y, a, N) or _near_side(x, y, b, N)
				if d >= BAND0 and d < BAND0 + BAND:
					idx = int(d - BAND0)
				elif near_end and d >= BAND0 - 1 and d < BAND0 + BAND + 1:
					idx = 0 if d < BAND0 else BAND - 1
				if idx >= 0 and near_end:
					flange = true
			if idx < 0:
				continue
			var col: String = pal[idx]
			if flange and pal == COLD:
				col = COLLAR[idx]
			elif flange:
				col = pal[mini(idx + 1, BAND - 1)] if idx < 2 else pal[maxi(idx - 1, 0)]
			img.set_pixel(x, y, _c(col))

static func _corner(a: int, b: int, N: int) -> Vector2:
	var s := [a, b]
	var nx := 1 in s
	var ny := 2 in s
	return Vector2(N if nx else 0, N if ny else 0)

static func _near_side(x: int, y: int, side: int, N: int) -> bool:
	match side:
		0: return y == 1 or y == 2
		1: return x == N - 2 or x == N - 3
		2: return y == N - 2 or y == N - 3
		3: return x == 1 or x == 2
	return false

## Four hex bolt heads in the corners, on a paler plate: will not turn.
static func _bolts(img: Image) -> void:
	var f := img.get_width() - 6
	for o in [Vector2i(3, 3), Vector2i(f, 3), Vector2i(3, f), Vector2i(f, f)]:
		var m := [".ab.", "abbc", "bbcd", ".cd."]
		var k := {"a": "MIST", "b": "PEWTER", "c": "IRON", "d": "SOOT"}
		for j in 4:
			for i in 4:
				var ch: String = m[j][i]
				if ch != ".":
					img.set_pixel(o.x + i, o.y + j, _c(k[ch]))

## Slag: a fused lump that no burn can pass, with a dull ember seam.
static func _slag(img: Image) -> void:
	var m := [
		"......aab.......",
		"....aabbbcc.....",
		"...abbbcbccc....",
		"..abbcbbcccdd...",
		".abbbccbcceddd..",
		".abcccbcceeddd..",
		"abbccccceeedddd.",
		"abcccdccefeddddd",
		"bcccddcefgedddd.",
		".cccddceffeddd..",
		".ccddddeeedddd..",
		"..cdddddddddd...",
		"...hhhhhhhhh....",
	]
	var k := {"a": "CHALK", "b": "STONE", "c": "ASH", "d": "CHAR", "e": "EMBER", "f": "FLARE", "g": "ORANGE", "h": "VOID"}
	var o := (img.get_width() - CELL) / 2
	for j in m.size():
		for i in 16:
			var ch: String = m[j][i]
			if ch != ".":
				img.set_pixel(4 + o + i, 5 + o + j, _c(k[ch]))

## The injector socket the burn starts from (and pools in when a breaker
## trips): a brass ring on a stub of hot conduit pointing the way out.
static func _socket(img: Image, out: int, lit: bool) -> void:
	_channel_half(img, out, HOT if lit else COLD)
	var N := img.get_width()
	var c := Vector2(N / 2.0, N / 2.0)
	for y in N:
		for x in N:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			var col := ""
			if d < 2.2:
				col = "CREAM" if lit else "STEEL"
			elif d < 4.2:
				col = "ORANGE" if lit else "SLATE"
			elif d < 5.0:
				col = "NIGHT"
			elif d < 6.2:
				# brass ring, lit from the top left
				col = "GOLD" if (x + y) < N - 2 else "BRASS"
			elif d < 7.4:
				col = "RUST" if (x + y) >= N else "COPPER"
			elif d < 8.2:
				col = "SOOT"
			if col != "":
				img.set_pixel(x, y, _c(col))

## The exhaust port on the rim, where the burn leaves once the drive is full:
## a square throat in a hazard-striped collar (mustard, like the housing),
## facing the floor (r: the side it faces). Shut, a louvred shutter and a red
## telltale; open (glow 1 or 2, for a pulse), a blue-white blast cone with a
## chevron pointing out through the hull. The burn may come in any side.
static func _port(img: Image, face: int, glow: int) -> void:
	var open := glow > 0
	var out := (face + 2) % 4
	var n := img.get_width()
	var e := n - 2                 # 21 at 23
	var m := (n - 1) / 2           # the middle pixel
	for y in range(1, e + 1):
		for x in range(1, e + 1):
			var edge := mini(mini(x - 1, e - x), mini(y - 1, e - y))
			var col := ""
			if edge == 0:
				col = "SOOT"
			elif edge <= 2:
				# hazard collar, lit top-left
				var band := ((x + y) / 3) % 2 == 0
				if (x + y) < n - 1:
					col = "LEMON" if band else "CHAR"
				else:
					col = "MUSTARD" if band else "SOOT"
			elif edge == 3:
				col = "SOOT"
			elif edge == 4:
				col = "STEEL" if (x + y) < n - 1 else "NIGHT"
			elif open:
				col = ["ABYSS", "BLUE", "SKY", "ICE", "PALE", "PALE"][mini(edge - 5, 5)] if glow == 1 \
					else ["BLUE", "SKY", "ICE", "PALE", "PALE", "PALE"][mini(edge - 5, 5)]
			else:
				var row := (y - 5) % 3 if face % 2 == 0 else (x - 5) % 3
				col = ["MIST", "PEWTER", "SOOT"][row]
			if col != "":
				img.set_pixel(x, y, _c(col))
	if open:
		# a chevron pointing out through the hull
		for i in range(-3, 4):
			for t in 2:
				var a := 3 - absi(i) + t
				var pt: Vector2i
				match out:
					0: pt = Vector2i(m + i, m + 2 - a)
					2: pt = Vector2i(m + i, m - 2 + a)
					1: pt = Vector2i(m - 2 + a, m + i)
					_: pt = Vector2i(m + 2 - a, m + i)
				if pt.x >= m - 5 and pt.x <= m + 5 and pt.y >= m - 5 and pt.y <= m + 5:
					img.set_pixel(pt.x, pt.y, _c("COBALT" if t == 0 else "INDIGO"))
	else:
		# the telltale: a red lamp in the collar, lit while the port is shut
		for q in [Vector2i(m, 2), Vector2i(m + 1, 2), Vector2i(m, 3), Vector2i(m + 1, 3)]:
			var r: Vector2i = q
			match face:   # sit it on the side facing the floor
				2: r = Vector2i(q.x, n - 1 - q.y)
				1: r = Vector2i(n - 1 - q.y, q.x)
				3: r = Vector2i(q.y, q.x)
			img.set_pixel(r.x, r.y, _c("RED" if q.y == 2 and q.x == m else "CRIMSON"))

static func _channel_half(img: Image, side: int, pal: Array) -> void:
	var N := img.get_width()
	var BAND0 := (N - BAND) / 2
	for y in N:
		for x in N:
			var u := x if side % 2 == 0 else y
			var v := y if side % 2 == 0 else x
			var reach := v <= N / 2 + 1 if side == 0 or side == 3 else v >= N / 2
			if reach and u >= BAND0 and u < BAND0 + BAND:
				img.set_pixel(x, y, _c(pal[u - BAND0]))

## A fuel cell: a stubby yellow canister with a steel cap, 8x10.
static func cell_sprite(glow: bool) -> ImageTexture:
	var key := "fuel:%s" % glow
	if _cache.has(key):
		return _cache[key]
	var m := [
		"..aaaa..",
		".abbbbc.",
		".dddddd.",
		"deeefffd",
		"deghfffd",
		"degffffd",
		"deeffffd",
		"deefffid",
		".diiiid.",
		"..dddd..",
	]
	var k := {"a": "MIST", "b": "PEWTER", "c": "IRON", "d": "SOOT", "e": "LEMON" if glow else "MUSTARD",
		"f": "YELLOW" if glow else "LEMON", "g": "BONE", "h": "BONE", "i": "MUSTARD" if glow else "OCHRE"}
	var img := Image.create_empty(8, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for j in 10:
		for i in 8:
			var ch: String = m[j][i]
			if ch != ".":
				img.set_pixel(i, j, _c(k[ch]))
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

## A swap token: a teal chip with two arrows passing, 10x10 (Tim, 17 Dec
## 2026). Run the burn through it to hold a swap. lit: brighter (it pulses
## on the floor, and the key shows it lit while a swap is held).
static func swap_sprite(lit: bool) -> ImageTexture:
	var key := "swap:%s" % lit
	if _cache.has(key):
		return _cache[key]
	var m := [
		"..dddddd..",
		".deeeeeed.",
		"deeeeegeed",
		"dhggggggfd",
		"deeeeegeed",
		"deegeeeeed",
		"dfgggggggd",
		"deegeeeeed",
		".deeeeeed.",
		"..dddddd..",
	]
	var k := {"d": "SOOT", "e": "TEAL" if lit else "PETROL", "g": "BONE" if lit else "ICE",
		"f": "CYAN" if lit else "AQUA", "h": "CYAN" if lit else "AQUA"}
	var img := Image.create_empty(10, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for j in 10:
		for i in 10:
			var ch: String = m[j][i]
			if ch != ".":
				img.set_pixel(i, j, _c(k[ch]))
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex
