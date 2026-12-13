class_name Microsprite
extends RefCounted
## Tiny 9x12 characters (Tim picked the microsprite style). One body map,
## recoloured per look: skin, hair colour, hair style and outfit. Faces read
## from two eye pixels and the hair silhouette, so keep those clean.
##
## Legend: . empty  H hair  h hair shadow  S skin  s skin shadow  E eye
##         C coat  c coat shadow  P trousers  B boots  W belt/trim

const BODY := [
	".........",
	".........",
	"...SSS...",
	"..SESEs..",
	"..SSSSs..",
	"...sss...",
	"..WCCCc..",
	".SCCCCcs.",
	".s.CCc.s.",
	"...PPP...",
	"...P.P...",
	"..BB.BB..",
]
const BLINK_ROW := 3
const BLINK := "..SsSss.."

const HAIR_STYLES := [
	# short crop
	["...HHH...", "..HHHHh..", "..H...h.."],
	# goggles mop (the reference sheet's hero)
	["..HHHHH..", ".HHWWWhh.", ".H.....h."],
	# long, past the ears
	["...HHH...", "..HHHHh..", "..H...h..", "..H...h..", "..h...h.."],
	# tied up, with a bun
	["....HH...", "...HHHh..", "..HHHHh..", "..H...h.."],
]

const SKINS := [["APRICOT", "PEACH"], ["PEACH", "SIENNA"], ["SIENNA", "CHESTNUT"], ["CHESTNUT", "ESPRESSO"]]
const HAIRS := [["UMBER", "ESPRESSO"], ["CHESTNUT", "ESPRESSO"], ["GOLD", "BRASS"], ["MIST", "STEEL"], ["COPPER", "RUST"]]
const OUTFITS := [["SLATE", "DUSK"], ["COPPER", "RUST"], ["PINE", "PETROL"], ["WINE", "UMBER"], ["STEEL", "SLATE"]]

const W := 9
const H := 12

static var _cache := {}

static func default_look() -> Dictionary:
	return {"skin": 1, "hair": 1, "style": 1, "outfit": 1}

static func random_look(rng: RandomNumberGenerator) -> Dictionary:
	return {"skin": rng.randi_range(0, SKINS.size() - 1), "hair": rng.randi_range(0, HAIRS.size() - 1),
		"style": rng.randi_range(0, HAIR_STYLES.size() - 1), "outfit": rng.randi_range(0, OUTFITS.size() - 1)}

## Frame 0 = eyes open, 1 = blink.
static func texture(look: Dictionary, frame := 0) -> ImageTexture:
	var key := "%s:%d" % [JSON.stringify(look), frame]
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(image(look, frame))
	return _cache[key]

static func image(look: Dictionary, frame := 0) -> Image:
	var l := default_look()
	l.merge(look, true)
	var skin: Array = SKINS[int(l.skin) % SKINS.size()]
	var hair: Array = HAIRS[int(l.hair) % HAIRS.size()]
	var coat: Array = OUTFITS[int(l.outfit) % OUTFITS.size()]
	var lut := {"S": Pal.named(skin[0]), "s": Pal.named(skin[1]), "E": Pal.VOID,
		"H": Pal.named(hair[0]), "h": Pal.named(hair[1]), "C": Pal.named(coat[0]), "c": Pal.named(coat[1]),
		"P": Pal.DUSK, "B": Pal.UMBER, "W": Pal.BRASS}
	var rows := BODY.duplicate()
	if frame == 1:
		rows[BLINK_ROW] = BLINK
	var hair_rows: Array = HAIR_STYLES[int(l.style) % HAIR_STYLES.size()]
	# hair sits from row 0 (bun) or row 1, over the head
	var top := 0 if int(l.style) == 3 else 1
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in H:
		for x in W:
			var ch: String = rows[y][x]
			var hy := y - top
			if hy >= 0 and hy < hair_rows.size() and hair_rows[hy][x] != ".":
				ch = hair_rows[hy][x]
			if lut.has(ch):
				img.set_pixel(x, y, lut[ch])
	return img
