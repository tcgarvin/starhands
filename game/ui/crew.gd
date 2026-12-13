class_name Crew
extends RefCounted
## Crew v4. Parts in res://art/chars/crew.json are written by
## tools/art_src/v4/chars.py and robot.py in cell coordinates, facing right. Each
## ASCII code selects a material slot and one of its four shades.
## Preserve the default build for v3 looks and map numeric v2 looks.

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

static func robot_look(i: int) -> Dictionary:
	return {"kind": "robot", "variant": posmod(i, data().robot.variants.size())}

static func random_robot(rng: RandomNumberGenerator) -> Dictionary:
	return robot_look(rng.randi_range(0, data().robot.variants.size() - 1))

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
		"body": d.body_order[rng.randi_range(0, d.body_order.size() - 1)],
		"hat": hats[rng.randi_range(1, hats.size() - 1)] if rng.randf() < 0.4 else "none",
	}

## Fill in missing keys and map v2 microsprite looks (all numbers) onto the current options.
static func normalize(look: Dictionary) -> Dictionary:
	if look.get("kind") == "robot":
		return robot_look(int(look.get("variant", 0)))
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
	if not d.bodies.has(out.body):
		out.body = d.default.body
	if not d.hair.has(out.style):
		out.style = "crop"
	if not d.styles.has(out.outfit):
		out.outfit = "jacket"
	if not d.beards.has(out.beard):
		out.beard = "none"
	if not d.hats.has(out.hat):
		out.hat = "none"
	return out

## Dim (unlit rooms, art direction v3 "lit vs needs work"): every colour one
## ramp step darker (Pal.darker), except for human eyes and robot lamps.
static func texture(look: Dictionary, frame := "idle", blink := false, dim := false) -> ImageTexture:
	var l := normalize(look)
	var key := "%s:%s:%s:%s" % [JSON.stringify(l), frame, blink, dim]
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(image(l, frame, blink, dim))
	return _cache[key]

static func _ramps(l: Dictionary) -> Dictionary:
	var d := data()
	if l.get("kind") == "robot":
		return d.robot.variants[l.variant].ramps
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

static func _human_layers(l: Dictionary, f: Array, blink: bool) -> Array:
	var d := data()
	var hdy: int = f[3]
	var bdy: int = f[4]
	var body: Dictionary = d.bodies[l.get("body", d.default.body)]
	var hair: Dictionary = d.tucked if l.hat in d.covered else d.hair
	var parts := [d.head, d.neck, body.torso]
	parts.append_array(body.arms[f[2]])
	parts.append_array(d.styles[l.outfit].parts)
	parts.append_array(hair[l.style])
	parts.append_array(d.beards[l.beard])
	parts.append_array(d.hats[l.hat])
	var layered := []
	for p in parts:
		var dy := hdy if p.group == "head" else bdy
		layered.append([int(p.layer), int(p.x), int(p.y) + dy, p.rows])
	var legs: Array = body.legs[f[1]]
	for i in legs.size():
		layered.append([20 if i == 0 else 25, -1, 0, legs[i]])
	layered.sort_custom(func(a, b): return a[0] < b[0])
	if blink:
		var b: Dictionary = d.blink
		layered.append([0, int(b.x), int(b.y) + hdy, b.rows])
	return layered

static func _robot_layers(variant: Dictionary, f: Array) -> Array:
	var r: Dictionary = data().robot
	var arms: Array = r.arms[f[2]]
	var shape: Array = r.shapes[variant.shape]
	var parts: Array = [arms[0]] + variant.extras + r.legs[f[1]] + [
		shape[0], r.collar, shape[1], arms[1], r.shoulder]
	var shift := {"head": int(f[3]), "body": int(f[4]), "legs": 0}
	var layered := []
	for p in parts:
		layered.append([0, int(p.x), int(p.y) + shift[p.group], p.rows])
	return layered

## The figure's material grid: [slot, shade] or null per pixel.
static func grid(l: Dictionary, frame := "idle", blink := false) -> Array:
	var d := data()
	var f := _frame(frame)
	var codes: Dictionary = d.codes
	var layered: Array
	var robot: bool = l.get("kind") == "robot"
	if robot:
		var variant: Dictionary = d.robot.variants[normalize(l).variant]
		layered = _robot_layers(variant, f)
		codes = d.robot.blink if blink else d.robot.codes
	else:
		layered = _human_layers(l, f, blink)
	var g := []
	for y in H:
		var row := []
		row.resize(W)
		g.append(row)
	var put := func(x: int, y: int, ch: String) -> void:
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
	# Robot silhouettes already include hand-drawn contours and cable gaps.
	if robot:
		return g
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
					# Break above highlights. The boot tread is its own contour.
					var slot: String = g[v][u][0]
					var shade: int = g[v][u][1]
					if slot == "boots" and (o.y == -1 or shade == 0):
						break
					if o.y == 1 and shade == 3 and not (g[y][x - 1] or g[y][x + 1]
							or (y > 0 and g[y - 1][x])):
						break
					var lit: bool = (o.y == 1 or o.x == 1) and shade >= 2
					out[y][x] = [slot, 1 if lit else 0]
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
					n = Pal.darker(n)
				img.set_pixel(x, y, Pal.named(n))
	return img
