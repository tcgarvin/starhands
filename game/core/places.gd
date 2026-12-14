class_name Places
extends RefCounted
## Locations (ports, planets, stations) and their three venues (Tim, 13 Dec
## 2026, docs/location-screens.md). Every location has the same three slots
## with fixed jobs and local names:
##   social  people, crews hiring, guilds, comms, the locker (Noodle Bar)
##   ships   work, berths and arrivals, the chart (Docks)
##   trade   prices, the tug for sale (Freight Exchange)
## A location may mark a slot dark ("No market at Kettle Reach"). Each venue
## has its own painting, never tappable; a button band across its bottom
## 24 px moves between venues, drawn from the location's skin.
##
## Data: res://data/locations/<port>.json. A venue's "art" names a painting
## in res://art/rooms/ (216 wide, bottom-anchored, its own band backing in
## the bottom 24 px) with a sibling json {feet, crowd, lanes}. Until the
## painting exists, "placeholder" builds one from another painting (a crop,
## a zoom, a palette shift) and supplies the spots itself.

const SLOTS := ["social", "ships", "trade"]
const BAND := 24
const ROOMS := "res://art/rooms/%s"

static var _data := {}
static var _tex := {}

static func data(port: String) -> Dictionary:
	if not _data.has(port):
		var p := "res://data/locations/%s.json" % port
		var j = JSON.parse_string(FileAccess.get_file_as_string(p)) if FileAccess.file_exists(p) else null
		_data[port] = j if j is Dictionary else {"name": World.port_name(port), "venues": {}}
	return _data[port]

static func venue(port: String, slot: String) -> Dictionary:
	return data(port).get("venues", {}).get(slot, {"name": slot.capitalize(), "dark": true})

static func venue_name(port: String, slot: String) -> String:
	return str(venue(port, slot).get("name", slot.capitalize()))

static func is_dark(port: String, slot: String) -> bool:
	return bool(venue(port, slot).get("dark", false))

static func dark_note(port: String, slot: String) -> String:
	return str(venue(port, slot).get("note", "Nothing here at %s" % World.port_name(port)))

## The venue to open: the saved one, unless it's dark here (then Ships).
static func resolve(port: String, slot: String) -> String:
	if slot in SLOTS and not is_dark(port, slot):
		return slot
	return "ships"

## Button-band skin: {font, backing: [3 colours], normal/pressed/dark: {edge,
## face, light, shade, text}} with palette colours resolved.
static func skin(port: String) -> Dictionary:
	var s: Dictionary = data(port).get("skin", {})
	var out := {"font": s.get("font", "pixel"), "backing": []}
	for n in s.get("backing", ["VOID", "SOOT", "GUNMETAL"]):
		out.backing.append(Pal.named(n))
	var fallback := {"edge": "VOID", "face": "SLATE", "light": "HAZE", "shade": "VOID", "text": "BONE"}
	for state in ["normal", "pressed", "dark"]:
		var st: Dictionary = s.get(state, fallback)
		var c := {}
		for k in fallback:
			c[k] = Pal.named(st.get(k, fallback[k]))
		out[state] = c
	return out

## Whether the venue's real painting is in yet.
static func has_art(port: String, slot: String) -> bool:
	var a = venue(port, slot).get("art")
	return a != null and ResourceLoader.exists(ROOMS % (str(a) + ".png"))

## {tex, band (true: the painting carries its own band backing), size
## ("full": only 32x40 people; "mixed": people at the feet spots and crowd
## specks on the lanes behind them), feet: [Vector2i], crowd: [[facing, action]], lanes:
## [[x0, x1, y]], placeholder: bool}.
static func art(port: String, slot: String) -> Dictionary:
	var v := venue(port, slot)
	var out := {"tex": null, "band": false, "size": v.get("size", "full"), "feet": [], "crowd": [],
		"lanes": [], "windows": [], "placeholder": false}
	var notes := {}
	if has_art(port, slot):
		out.tex = load(ROOMS % (str(v.art) + ".png"))
		out.band = true
		notes = _json(ROOMS % (str(v.art) + ".json"))
	elif v.has("placeholder"):
		var ph: Dictionary = v.placeholder
		out.tex = _placeholder(port, slot, ph)
		out.placeholder = true
		out.band = bool(ph.get("band", false))
		notes = ph
		if ph.has("notes"):
			notes = _json(ROOMS % (str(ph.notes) + ".json"))
			for k in ph:
				if k in ["feet", "crowd", "lanes"]:
					notes[k] = ph[k]
	for p in notes.get("feet", []):
		out.feet.append(Vector2i(int(p[0]), int(p[1])))
	out.crowd = notes.get("crowd", [])
	out.lanes = notes.get("lanes", [])
	out.windows = notes.get("windows", []) if not out.placeholder else []
	return out

static func _json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var j = JSON.parse_string(FileAccess.get_file_as_string(path))
	return j if j is Dictionary else {}

## Stand-in painting: a region of another painting, zoomed by whole steps
## (nearest, so it stays on the palette) and palette-shifted.
static func _placeholder(port: String, slot: String, ph: Dictionary) -> Texture2D:
	var key := "%s:%s" % [port, slot]
	if _tex.has(key):
		return _tex[key]
	var src: Texture2D = load(ROOMS % (str(ph.get("src", "brassmoor")) + ".png"))
	var img := src.get_image()
	img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if ph.has("region"):
		var r: Array = ph.region
		img = img.get_region(Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3])))
	var z := int(ph.get("zoom", 1))
	if z > 1:
		img.resize(img.get_width() * z, img.get_height() * z, Image.INTERPOLATE_NEAREST)
	var m: Dictionary = MAPS.get(ph.get("map", ""), {})
	if not m.is_empty():
		var lut := {}
		for a in m:
			lut[Pal.named(a).to_html(false)] = Pal.named(m[a])
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.5:
					var k := c.to_html(false)
					if lut.has(k):
						img.set_pixel(x, y, lut[k])
	var t := ImageTexture.create_from_image(img)
	_tex[key] = t
	return t

## Palette shifts for placeholder paintings.
const MAPS := {
	# a warmer, browner hall: navy steel turned to plum and umber
	"warm": {"NIGHT": "PLUM", "DUSK": "UMBER", "SLATE": "MAUVE", "STEEL": "MAUVE", "ABYSS": "PLUM",
		"ORBIT": "WINE", "OXIDE": "ESPRESSO", "ENAMEL": "CHESTNUT", "SEAFOAM": "SIENNA", "CELADON": "PEACH"},
	# a cold green-teal outpost
	"cool": {"DUSK": "OXIDE", "SLATE": "PETROL", "STEEL": "ENAMEL", "HAZE": "SEAFOAM", "MIST": "CELADON",
		"RED": "SEAFOAM", "WINE": "OXIDE", "BRASS": "SEAFOAM", "COPPER": "ENAMEL", "RUST": "OXIDE",
		"GOLD": "CELADON", "ABYSS": "SOOT", "ORBIT": "PETROL"},
}

# --- prices ------------------------------------------------------------------

const GOODS := ["fuel", "rations", "parts"]
const GOOD_NAMES := {"fuel": "Fuel", "rations": "Rations", "parts": "Parts"}
const GOOD_UNITS := {"fuel": "per tonne", "rations": "per crate", "parts": "per crate"}

## Price of a good at a port at galaxy time t: the port's base price
## drifting on two slow swells. Deterministic, so every client agrees.
static func price(port: String, good: String, t: int) -> int:
	var base := float(data(port).get("goods", {}).get(good, 10))
	var h := float(t - World.EPOCH) / 3600.0
	var ph := float(hash(port + good) % 1000) / 1000.0 * TAU
	var f := 1.0 + 0.12 * sin(TAU * h / 7.0 + ph) + 0.05 * sin(TAU * h / 1.7 + ph * 2.0)
	return maxi(1, roundi(base * f))

## [{good, name, unit, price, trend (-1, 0, 1)}] at a port now.
static func prices(port: String, t: int) -> Array:
	var out := []
	for g in GOODS:
		var p := price(port, g, t)
		var before := price(port, g, t - 1800)
		out.append({"good": g, "name": GOOD_NAMES[g], "unit": GOOD_UNITS[g], "price": p,
			"trend": signi(p - before)})
	return out
