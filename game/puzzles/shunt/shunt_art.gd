class_name ShuntArt
extends RefCounted
## Pixel art for Shunt (art direction v2, "the inhabited machine"). Parts and
## sockets were drawn by Codex as character maps (13 Dec 2026): substantial
## little objects with volume, top-left light, a soot contact shadow and
## silver leads; each has its own silhouette, so colour is never the only cue.
## Power state reads at a glance (Tim, 13 Dec: tiny contacts were too hard
## to see; he preferred dimming). A part in a socket that still needs power
## is drawn dimmed, every colour stepped down its own ramp (DIM), in a cold
## navy well; once powered it is full brightness in a warm copper-lit well.
## Cells outside the job keep a neutral iron well. Dimming is a palette
## remap, never a dither, so silhouettes stay crisp.
##
## Maps: '.' transparent, every other char looked up in the entry's key.

const CELL := 26          # board cell pitch
const SOCK := 24          # socket face, drawn at (1,1) in the cell
const COMP := 18          # part sprite, centred in the cell
const INSET := (CELL - COMP) / 2

# PARTS index = tile colour in the engine. The first five (grades 1-29) were
# picked for the widest spread of hue and value.
const PARTS := [
	{
		"name": "RESISTOR",
		"map": [
			"..................",
			"..................",
			"..................",
			"..................",
			"...hhhddhhhhddh...",
			"..hfffddffffddff..",
			"..hfffddffffddff..",
			"pphfffddffffddffpp",
			"mmffffddffffddfsmm",
			"aaffffddffffddfsaa",
			"zzsfffddffffddsszz",
			"...sssddssssdds...",
			"...zzzzzzzzzzzz...",
			"..................",
			"..................",
			"..................",
			"..................",
			".................."
		],
		"key": {
			"a": "HAZE",
			"d": "UMBER",
			"f": "ORANGE",
			"h": "CREAM",
			"m": "MIST",
			"p": "PALE",
			"s": "COPPER",
			"z": "SOOT"
		}
	},
	{
		"name": "OSCILLATOR",
		"map": [
			"........pm........",
			"........hh........",
			".......hhff.......",
			"......hhffff......",
			".....hhffffff.....",
			"....hhffffffff....",
			"...hhfffdddffff...",
			"..hhffffdfdffffs..",
			".hfffdddfdfdddffs.",
			".ffffffffffddffss.",
			"..ffffffffffffss..",
			"...ffffffffffss...",
			"....ffffffffss....",
			".....ffffffss.....",
			"......ffffss......",
			".......ffss.......",
			"........ss........",
			"........zz........"
		],
		"key": {
			"d": "NIGHT",
			"f": "CYAN",
			"h": "BONE",
			"m": "MIST",
			"p": "PALE",
			"s": "PETROL",
			"z": "SOOT"
		}
	},
	{
		"name": "DIODE",
		"map": [
			"..................",
			"..................",
			"..h..........hh...",
			"..hhf........hfs..",
			"..hffff......hfs..",
			"..hffffff....hfs..",
			"..hffffffff..hfs..",
			"pphfffffffff.hfspp",
			"mmfffffffffs.hfsmm",
			"aafffffffffssffsaa",
			"zzffffffffss.ffszz",
			"..ffffffss...ffs..",
			"..ffffss.....ffs..",
			"..ffss.......ffs..",
			"..ss.........sss..",
			"..zz.........zzz..",
			"..................",
			".................."
		],
		"key": {
			"a": "HAZE",
			"f": "RED",
			"h": "APRICOT",
			"m": "MIST",
			"p": "PALE",
			"s": "WINE",
			"z": "SOOT"
		}
	},
	{
		"name": "TRANSISTOR",
		"map": [
			"..................",
			"......hhhhhh......",
			"....hhhfffffff....",
			"...hhfffffffffs...",
			"..hffffffffffffs..",
			"..hffffffffffffs..",
			"..hffffffffffffs..",
			"..ffffffffffffss..",
			"..ffffffffffffss..",
			"..fffffffffffsss..",
			"..ssssssssssssss..",
			"..zaazzzaazzzaaz..",
			"...pm...pm...pm...",
			"...pm...pm...pm...",
			"...ma...ma...ma...",
			"...ma...ma...ma...",
			"...zz...zz...zz...",
			".................."
		],
		"key": {
			"a": "HAZE",
			"f": "GREEN",
			"h": "CELADON",
			"m": "MIST",
			"p": "PALE",
			"s": "PINE",
			"z": "SOOT"
		}
	},
	{
		"name": "INDUCTOR",
		"map": [
			"..................",
			"..................",
			"..................",
			".mmm...mmm...mmm..",
			"pmfff.pmfff.pmfff.",
			"mfffsamfffsamfffsa",
			"mf..fsmf..fsmf..fs",
			"mf..fsmf..fsmf..fs",
			"mf..fsmf..fsmf..fs",
			"ff..fsff..fsff..fs",
			"ff..fsff..fsff..fs",
			"ff..faff..faff..fa",
			"fmaafffmaafffmaaff",
			".ffffs.ffffs.ffffs",
			".zzzzz.zzzzz.zzzzz",
			"..................",
			"..................",
			".................."
		],
		"key": {
			"a": "HAZE",
			"f": "VIOLET",
			"m": "MIST",
			"p": "PALE",
			"s": "DUSK",
			"z": "SOOT"
		}
	},
	{
		"name": "BATTERY",
		"map": [
			"....ppp....ppm....",
			"....mma....mma....",
			"....hhhhhhhhhh....",
			"...hffffffffffs...",
			"...hffffffffffs...",
			"...hffffffffffs...",
			"...fffffddffffs...",
			"...fffffddffffs...",
			"...fffddddddffs...",
			"...fffddddddffs...",
			"...fffffddffffs...",
			"...fffffddffffs...",
			"...fffffffffffs...",
			"...fffffffffffs...",
			"...ffffffffffss...",
			"...ssssssssssss...",
			"....aaaaaaaaaa....",
			"....zzzzzzzzzz...."
		],
		"key": {
			"a": "HAZE",
			"d": "UMBER",
			"f": "YELLOW",
			"h": "BONE",
			"m": "MIST",
			"p": "PALE",
			"s": "BRASS",
			"z": "SOOT"
		}
	},
	{
		"name": "CAPACITOR",
		"map": [
			"..................",
			"..................",
			"..ppppm....ppppm..",
			".pmmmmma..pmmmmma.",
			".maaaaaa..maaaaaa.",
			".hhffffs..hhffffs.",
			".hfffffs..hfffffs.",
			".hfffffs..hfffffs.",
			".ffffffs..ffffffs.",
			".ffffffs..ffffffs.",
			".ffffffs..ffffffs.",
			".ffffffs..ffffffs.",
			".fffffss..fffffss.",
			"..sssss....sssss..",
			"..zzpmz....zpmzz..",
			"....ma......ma....",
			"....zz......zz....",
			".................."
		],
		"key": {
			"a": "HAZE",
			"f": "BLUE",
			"h": "CYAN",
			"m": "MIST",
			"p": "PALE",
			"s": "ORBIT",
			"z": "SOOT"
		}
	}
]

const SPECIALS := {
	"star": {
		"name": "STAR",
		"map": [
			"............vvv...",
			"............vwv...",
			".........vvvweevvv",
			".........vweeeeeev",
			"..........vweeetv.",
			"...........veetv..",
			"..........vwetetv.",
			"..........vevvvtv.",
			"..........vv...vv.",
			"..................",
			"..................",
			"..................",
			"..................",
			"..................",
			"..................",
			"..................",
			"..................",
			".................."
		],
		"key": {
			"e": "CREAM",
			"t": "GOLD",
			"v": "VOID",
			"w": "BONE"
		}
	},
	"bolt": {
		"name": "BOLT",
		"map": [
			".......ppmm.......",
			".......aaaa.......",
			".....weeeett......",
			"....weeeett.......",
			"...weeeett........",
			"...weeeett........",
			"..weeeett.........",
			"..weeeeeeeeeett...",
			"..weeeeeeeeett....",
			"..tttttweeett.....",
			"......weeett......",
			"......weett.......",
			".....weett........",
			".....wett.........",
			"....wet...........",
			"....et............",
			"...et.............",
			"...z.............."
		],
		"key": {
			"a": "HAZE",
			"e": "CREAM",
			"m": "MIST",
			"p": "PALE",
			"t": "GOLD",
			"w": "BONE",
			"z": "SOOT"
		}
	},
	"cell": {
		"name": "CELL",
		"map": [
			"..................",
			"......ppppmm......",
			".....aaaaaaaa.....",
			"...ppmmmmmmmmma...",
			"...akkkkkkkkkka...",
			"...akwwffffffka...",
			"...akeeeeeettka...",
			"...akkkkkkkkkka...",
			"...akwwffffffka...",
			"...akeeeeeettka...",
			"...akkkkkkkkkka...",
			"...akwwffffffka...",
			"...akeeeeeettka...",
			"...akkkkkkkkkka...",
			"...mmaaaaaaaaaa...",
			"....kkkkkkkkkk....",
			"....zzzzzzzzzz....",
			".................."
		],
		"key": {
			"a": "HAZE",
			"e": "CREAM",
			"f": "YELLOW",
			"k": "STEEL",
			"m": "MIST",
			"p": "PALE",
			"t": "GOLD",
			"w": "BONE",
			"z": "SOOT"
		}
	},
	"anchor": {
		"name": "ANCHOR",
		"map": [
			"..................",
			"akkkk........akkkk",
			"akggg........akggg",
			"akggz........akggz",
			"akggz........akggz",
			"akggz........akggz",
			"akggkkkkkkkkkkkggz",
			"akgggggggggggggggz",
			"akgggggzzzzggggggz",
			"akggggzkkaazgggggz",
			"akggggzakkkzgggggz",
			"akggggzkkkgzgggggz",
			"akgggggzzzzggggggz",
			"akgggggggggggggggz",
			"kkkkkggggggggkkkkk",
			"gggggzzzzzzzzggggg",
			"zzzzz........zzzzz",
			".................."
		],
		"key": {
			"a": "HAZE",
			"g": "GUNMETAL",
			"k": "STEEL",
			"z": "SOOT"
		}
	},
	"stone": {
		"name": "STONE",
		"map": [
			"..................",
			"..................",
			".....ggg...gg.....",
			"....gggggcgggg....",
			"...gggggccgggg....",
			"..gggggzccggggg...",
			"..gggggzzggggggg..",
			".ggggggzgggggcggg.",
			".gggggggzgggccggg.",
			".ggcggggzzzzggggg.",
			"gccgggggzgggggggz.",
			"gggggggzzggggcczz.",
			"ggggggzzggccccczz.",
			".ccggggzcccczzzzz.",
			"..ccccczzzzzzzzz..",
			"...zzzzzzzzzzzz...",
			"..................",
			".................."
		],
		"key": {
			"c": "UMBER",
			"g": "GUNMETAL",
			"z": "SOOT"
		}
	}
}

const SOCKETS := {
	"outer": {
		"name": "OUTER",
		"map": [
			"zzzzzzzzzzzzzzzzzzzzzzzg",
			"zvvvvvvvvvvvvvvvvvvvvvvg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"zvzzzzzzzzzzzzzzzzzzzzzg",
			"gggggggggggggggggggggggg"
		],
		"key": {
			"g": "GUNMETAL",
			"v": "VOID",
			"z": "SOOT"
		}
	},
	"dark": {
		"name": "DARK",
		"map": [
			"vvvvvvvvvvvvvvvvvvvvvvvv",
			"vrrnnnnnnnnnnnnnnnnnnrrs",
			"vrnnnnnnnnnnnnnnnnnnnnrs",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vnnnnnnnnnnnnnnnnnnnnnns",
			"vrnnnnnnnnnnnnnnnnnnnnrs",
			"vrrnnnnnnnnnnnnnnnnnnrrs",
			"ssssssssssssssssssssssss"
		],
		"key": {
			"n": "NIGHT",
			"r": "RUST",
			"s": "SLATE",
			"v": "VOID"
		}
	},
	"lit": {
		"name": "LIT",
		"map": [
			"uuuuuuuuuuuuuuuuuuuuuuuu",
			"uttrrrrrrrrrrrrrrrrrrttc",
			"utrrrrrrrrrrrrrrrrrrrrtc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"urrrrrrrrrrrrrrrrrrrrrrc",
			"utrrrrrrrrrrrrrrrrrrrrtc",
			"uttrrrrrrrrrrrrrrrrrrttc",
			"cccccccccccccccccccccccc"
		],
		"key": {
			"c": "COPPER",
			"r": "RUST",
			"t": "GOLD",
			"u": "UMBER"
		}
	}
}

## One step down each colour's own ramp: how a part looks while its socket
## is still unpowered.
const DIM := {
	"VOID": "VOID",
	"NIGHT": "VOID",
	"DUSK": "NIGHT",
	"SLATE": "DUSK",
	"STEEL": "SLATE",
	"HAZE": "STEEL",
	"MIST": "HAZE",
	"PALE": "STEEL",
	"BONE": "HAZE",
	"UMBER": "PLUM",
	"RUST": "UMBER",
	"COPPER": "RUST",
	"BRASS": "COPPER",
	"GOLD": "COPPER",
	"CREAM": "BRASS",
	"ESPRESSO": "UMBER",
	"CHESTNUT": "ESPRESSO",
	"SIENNA": "CHESTNUT",
	"PEACH": "SIENNA",
	"APRICOT": "PEACH",
	"ABYSS": "NIGHT",
	"ORBIT": "ABYSS",
	"PETROL": "NIGHT",
	"PINE": "OXIDE",
	"WINE": "UMBER",
	"VIOLET": "PLUM",
	"BLUE": "ABYSS",
	"RED": "WINE",
	"GREEN": "PINE",
	"ORANGE": "COPPER",
	"CYAN": "PETROL",
	"YELLOW": "BRASS",
	"SOOT": "VOID",
	"GUNMETAL": "SOOT",
	"OXIDE": "SOOT",
	"ENAMEL": "OXIDE",
	"SEAFOAM": "ENAMEL",
	"CELADON": "SEAFOAM",
	"PLUM": "UMBER",
	"MAUVE": "PLUM",
}


static var _cache := {}

static func _paint(e: Dictionary, n: int, dim := false) -> Image:
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var lut := {}
	for k in e.key:
		lut[k] = Pal.named(DIM[e.key[k]] if dim else e.key[k])
	for y in n:
		var row: String = e.map[y]
		for x in n:
			var ch := row[x]
			if ch != "." and lut.has(ch):
				img.set_pixel(x, y, lut[ch])
	return img

## The part texture for a tile: colour index c, or a special kind. A star is
## a badge on a coloured part (sc).
static func tile(c: int, k := "", sc := -1, dim := false) -> ImageTexture:
	var key := "%d:%s:%d:%s" % [c, k, sc, dim]
	if not _cache.has(key):
		var img: Image
		if c == Shunt.STONE:
			img = _paint(SPECIALS.stone, COMP, dim)
		elif c == Shunt.SPECIAL:
			if k == "star":
				img = _paint(PARTS[maxi(0, sc)], COMP, dim)
				img.blend_rect(_paint(SPECIALS.star, COMP, dim), Rect2i(0, 0, COMP, COMP), Vector2i.ZERO)
			else:
				img = _paint(SPECIALS[k], COMP, dim)
		else:
			img = _paint(PARTS[c], COMP, dim)
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]

## A socket: "outer" (neutral iron well, not part of the job), "dark" (needs
## power: a cold navy well with dull copper corners, waiting to light) or "lit" (powered: a warm copper-lit well).
static func socket(state: String) -> ImageTexture:
	var key := "socket:" + state
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(_paint(SOCKETS[state], SOCK))
	return _cache[key]
