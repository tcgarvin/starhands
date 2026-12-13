class_name Crew
extends RefCounted
## Crew v3 (art direction v3): layered, Starbound-scale people. A 3/4-view
## figure facing right, about 31 px from crown to sole, in a 32x40 cell with
## the soles on row 38 and the anchor at (16, 39). The parts are ASCII maps
## of material codes (slot + shade) in res://art/chars/crew.json, written by
## tools/art_src/v3/chars.py; a look picks a palette ramp per slot. The
## outline is selective: each empty pixel touching the figure takes the
## darkest step of the material it touches. Mirrored to face left.
##
## look: {skin, hair, style, outfit, colour, trousers, beard, hat}. Older
## saves only have {skin, hair, style, outfit} as numbers; normalize() maps
## them onto the new options.

const W := 32
const H := 40
const ANCHOR := Vector2i(16, 39)
const FRAMES := ["idle", "breathe", "walk0", "walk1", "walk2", "walk3", "reach", "press"]

static var _data := {}
static var _cache := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://art/chars/crew.json"))
	return _data

static func default_look() -> Dictionary:
	return data().default.duplicate()

static func random_look(rng: RandomNumberGenerator) -> Dictionary:
	var d := data()
	var hats: Array = d.hat_order
	var beards: Array = d.beard_order
	return {
		"skin": rng.randi_range(0, d.skins.size() - 1),
		"hair": rng.randi_range(0, d.hairs.size() - 1),
		"style": d.hair_order[rng.randi_range(0, d.hair_order.size() - 1)],
		"outfit": d.style_order[rng.randi_range(0, d.style_order.size() - 1)],
		"colour": rng.randi_range(0, d.colours.size() - 1),
		"trousers": rng.randi_range(0, d.trousers.size() - 1),
		# most people go bare-headed and clean-shaven
		"beard": beards[rng.randi_range(0, beards.size() - 1)] if rng.randf() < 0.35 else "none",
		"hat": hats[rng.randi_range(1, hats.size() - 1)] if rng.randf() < 0.4 else "none",
	}

## Fill in missing keys and map v2 microsprite looks (all numbers) onto v3.
static func normalize(look: Dictionary) -> Dictionary:
	var d := data()
	var out := default_look()
	if look.is_empty():
		return out
	var old := look.get("style") is float or look.get("style") is int
	for k in look:
		out[k] = look[k]
	if old:
		# v2: style 0 crop, 1 goggles mop, 2 long, 3 bun; outfit = colour
		var st := int(look.get("style", 1))
		out.style = ["crop", "swept", "long", "bun"][st % 4]
		out.hat = "goggles" if st == 1 else "none"
		out.colour = [0, 1, 2, 3, 4][int(look.get("outfit", 1)) % 5]
		out.outfit = "jacket"
		out.hair = [1, 2, 4, 5, 3][int(look.get("hair", 1)) % 5]
	for k in ["skin", "hair", "colour", "trousers"]:
		out[k] = int(out[k])
	if not d.hair.has(out.style):
		out.style = "crop"
	if not d.styles.has(out.outfit):
		out.outfit = "jacket"
	if not d.beards.has(out.beard):
		out.beard = "none"
	if not d.hats.has(out.hat):
		out.hat = "none"
	return out

## One ramp step down, toward cool: how people look in an unlit room
## (art direction v3, "lit vs needs work"). Eyes keep their whites.
const DOWN := {"NIGHT": "VOID", "DUSK": "NIGHT", "SLATE": "DUSK", "STEEL": "SLATE", "HAZE": "STEEL",
	"MIST": "HAZE", "PALE": "MIST", "GUNMETAL": "SOOT", "SOOT": "VOID", "ENAMEL": "OXIDE", "OXIDE": "SOOT",
	"SEAFOAM": "ENAMEL", "CELADON": "SEAFOAM", "MAUVE": "PLUM", "PLUM": "VOID", "SIENNA": "CHESTNUT",
	"CHESTNUT": "ESPRESSO", "ESPRESSO": "UMBER", "UMBER": "VOID", "RUST": "UMBER", "COPPER": "RUST",
	"BRASS": "COPPER", "GOLD": "BRASS", "CREAM": "GOLD", "PEACH": "SIENNA", "APRICOT": "PEACH",
	"PETROL": "NIGHT", "PINE": "PETROL", "ORBIT": "ABYSS", "ABYSS": "VOID", "WINE": "PLUM",
	"RED": "WINE", "CYAN": "PETROL", "BLUE": "ORBIT", "YELLOW": "GOLD", "ORANGE": "BRASS"}

static func texture(look: Dictionary, frame := "idle", blink := false, dim := false) -> ImageTexture:
	var l := normalize(look)
	var key := "%s:%s:%s:%s" % [JSON.stringify(l), frame, blink, dim]
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(image(l, frame, blink, dim))
	return _cache[key]

static func _ramps(l: Dictionary) -> Dictionary:
	var d := data()
	var r: Dictionary = d.fixed.duplicate()
	r.skin = d.skins[l.skin % d.skins.size()]
	r.hair = d.hairs[l.hair % d.hairs.size()]
	r.torso = d.colours[l.colour % d.colours.size()]
	r.sleeve = r.torso
	r.outfit = r.torso
	r.legs = d.trousers[l.trousers % d.trousers.size()]
	var hat_i: int = d.hat_order.find(l.hat)
	r.hat = d.hats_ramp[hat_i] if hat_i > 0 else r.torso
	if l.hat == "cap":
		r.hat = r.torso if not l.colour in [0, 4] else d.hats_ramp[1]
	var alias: Dictionary = d.styles[l.outfit].alias
	for slot in alias:
		r[slot] = r[alias[slot]]
	return r

static func _frame(name: String) -> Array:
	for f in data().frames:
		if f[0] == name:
			return f
	return data().frames[0]

## The figure's material grid: [slot, shade] or null per pixel.
static func grid(l: Dictionary, frame := "idle", blink := false) -> Array:
	var d := data()
	var f := _frame(frame)
	var hdy: int = f[3]
	var bdy: int = f[4]
	var parts := [d.head, d.neck, d.torso]
	parts.append_array(d.arms[f[2]])
	parts.append_array(d.styles[l.outfit].parts)
	parts.append_array(d.hair[l.style])
	parts.append_array(d.beards[l.beard])
	parts.append_array(d.hats[l.hat])
	var layered := []
	for p in parts:
		var dy := hdy if p.group == "head" else bdy
		if p == d.neck:
			dy = maxi(hdy, bdy)
		layered.append([int(p.layer), int(p.x), int(p.y) + dy, p.rows])
	var legs: Array = d.legs[f[1]]
	for i in legs.size():
		layered.append([20 if i == 0 else 25, -1, 0, legs[i]])
	layered.sort_custom(func(a, b): return a[0] < b[0])
	var g := []
	for y in H:
		var row := []
		row.resize(W)
		g.append(row)
	var codes: Dictionary = d.codes
	var put := func(x: int, y: int, ch: String) -> void:
		y -= 1   # authored with the soles on row 39; the outline needs that row
		if ch != "." and ch != " " and x >= 0 and x < W and y >= 0 and y < H:
			g[y][x] = codes[ch]
	for lay in layered:
		if lay[1] == -1:
			for seg in lay[3]:
				var s: String = seg[2]
				for i in s.length():
					put.call(int(seg[0]) + i, int(seg[1]), s[i])
		else:
			var rows: Array = lay[3]
			for j in rows.size():
				var row: String = rows[j]
				for i in row.length():
					put.call(lay[1] + i, lay[2] + j, row[i])
	if blink:
		var b: Dictionary = d.blink
		for j in b.rows.size():
			var row: String = b.rows[j]
			for i in row.length():
				put.call(int(b.x) + i, int(b.y) + j + hdy, row[i])
	var out := []
	for y in H:
		out.append(g[y].duplicate())
	for y in H:
		for x in W:
			if g[y][x] != null:
				continue
			for o in [Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1)]:
				var u: int = x + o.x
				var v: int = y + o.y
				if u >= 0 and u < W and v >= 0 and v < H and g[v][u] != null and g[v][u][0] != "eye":
					out[y][x] = [g[v][u][0], 0]
					break
	return out

static func image(look: Dictionary, frame := "idle", blink := false, dim := false) -> Image:
	var l := normalize(look)
	var r := _ramps(l)
	var g := grid(l, frame, blink)
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in H:
		for x in W:
			var c = g[y][x]
			if c != null:
				var n: String = r[c[0]][int(c[1])]
				if dim and c[0] != "eye":
					n = DOWN.get(n, n)
				img.set_pixel(x, y, Pal.named(n))
	return img
