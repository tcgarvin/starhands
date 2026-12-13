class_name Pal
extends RefCounted
## "Spacehands 96": the one fixed palette (art direction v3, 13 Dec 2026).
## 24 material ramps of 4 colours, darkest first: [outline, shadow, base,
## light]. The 40 colours of Spacehands 40 keep their exact values; 56 were
## added to give every material its own ramp. Every pixel the game draws
## must be one of these (tools/art_lint.sh checks). Lighting moves colours
## along ramps (darker/lighter) or across them (warmer/cooler) with the
## step functions below, never with transparency.
## Swatches: docs/art/v3/palette96.png. Rules: docs/art-direction-v3.md.

# NAVY: hull navy: the structural backbone, most pixels on most screens
const VOID := Color("090c21")  # deep space, recesses, darkest outlines
const NIGHT := Color("111735")  # console wells, puzzle sockets
const DUSK := Color("1c274b")  # main navy panels
const SLATE := Color("30416a")  # raised navy surfaces, workwear

# STEEL: painted steel and chrome; lifts out of NAVY
const STEEL := Color("4d6086")  # painted steel, panel edges
const HAZE := Color("7788a8")  # unpowered pipes, hull faces
const MIST := Color("abb9cc")  # steel highlights, secondary text
const PALE := Color("d9dfdc")  # chrome, small markings

# IRON: dark iron, rubber, gunmetal fittings (cool neutral)
const SOOT := Color("171b29")  # rubber, machine recesses, dark iron
const GUNMETAL := Color("343945")  # worn iron, mounting plates, sockets
const IRON := Color("555b69")  # new
const PEWTER := Color("8a8b90")  # new

# ASH: true neutral grey: soot-stained concrete, ash, worn paint
const CHAR := Color("2a221f")  # new
const ASH := Color("514540")  # new
const STONE := Color("6f6963")  # new
const CHALK := Color("a59e94")  # new

# SAND: canvas, paper, cargo sacks, dust; ends in BONE (text, glints)
const DUNE := Color("5e462c")  # new
const SAND := Color("84694a")  # new
const PARCHMENT := Color("c4ac80")  # new
const BONE := Color("fff3d6")  # primary text, brightest reflections

# BRASS: foundry brass, the signature material and UI frame
const RUST := Color("773329")  # brass underside, worn fittings
const COPPER := Color("b85627")  # bevel shadows, heated pipe edges
const BRASS := Color("dc842d")  # main gold frame surface, credits
const GOLD := Color("f5bd4d")  # lit brass edges, active controls

# FLAME: heat and warm emissive: resistor, lamp bands, hot cores
const EMBER := Color("6e2214")  # new
const FLARE := Color("d4481a")  # new
const ORANGE := Color("ffa336")  # resistor, heat
const CREAM := Color("ffe39a")  # glints, hot pipe cores

# YELLOW: battery, hazard paint, blond hair, sodium light
const OCHRE := Color("7a5a18")  # new
const MUSTARD := Color("bc9a2a")  # new
const LEMON := Color("e8d04a")  # new
const YELLOW := Color("fff188")  # battery, charge

# SHELL: fair skin, pink-cream upholstery
const CLAY := Color("9a4a4a")  # new
const BLUSH := Color("cc8678")  # new
const SHELL := Color("efb9a3")  # new
const IVORY := Color("ffe0cc")  # new

# PEACH: warm skin, light leather
const CHESTNUT := Color("854333")
const SIENNA := Color("bd6c48")
const PEACH := Color("efa477")
const APRICOT := Color("ffce96")  # D. Deep space & utility

# COCOA: brown skin, leather, polished wood
const ESPRESSO := Color("4b2935")
const COCOA := Color("6c4232")  # new
const BRONZE := Color("9a6340")  # new
const TAWNY := Color("c69261")  # new

# DEEP: deep skin, dark wood, dark hair
const SABLE := Color("1f1016")  # new
const UMBER := Color("402039")  # metal shadows, dark leather, hair
const MAHOGANY := Color("633129")  # new
const MOCHA := Color("905a50")  # new

# PLUM: warm interior shadow, furniture, dusk light
const PLUM := Color("35243f")  # warm interior shadow
const MAUVE := Color("67405a")  # furniture, dusk light
const ORCHID := Color("966282")  # new
const LILAC := Color("c69ab4")  # new

# VIOLET: inductor, dyed cloth
const GRAPE := Color("260f35")  # new
const INDIGO := Color("392064")  # new
const VIOLET := Color("6333a2")  # inductor
const AMETHYST := Color("9a6ad8")  # new

# NEBULA: blue-violet: space haze, holograms, night signage
const NEBULA := Color("2a1b66")  # new
const COBALT := Color("343681")  # new
const PERIWINKLE := Color("5a5cba")  # new
const LAVENDER := Color("9a9ce8")  # new

# BLUE: capacitor, glass, planets, blue cloth
const ABYSS := Color("10245c")  # planet shadow, nebulae
const ORBIT := Color("19469a")  # planet surface, glass
const BLUE := Color("2864d9")  # capacitor
const SKY := Color("6ea0f2")  # new

# ICE: cool light: windows, frost, screen glow, coolant glass
const DEEPSEA := Color("17395e")  # new
const GLASS := Color("4a7a98")  # new
const FROST := Color("80c4d8")  # new
const ICE := Color("d2eef2")  # new

# CYAN: oscillator, electricity, coolant, teal paint
const PETROL := Color("12505f")  # coolant, cyan shadows
const TEAL := Color("1b7d88")  # new
const AQUA := Color("36b2c0")  # new
const CYAN := Color("6be4f2")  # oscillator, electricity

# ENAMEL: green machine enamel
const OXIDE := Color("224348")  # enamel shadow edge
const ENAMEL := Color("367069")  # green machine paint
const SEAFOAM := Color("65a28a")  # enamel facing up
const CELADON := Color("a5c6a2")  # worn enamel edges, stencils

# GREEN: transistor, success, hydroponic leaves
const PINE := Color("246044")  # success shadow, vegetation
const LEAF := Color("368a4f")  # new
const GREEN := Color("50b56b")  # transistor, good
const MINT := Color("a2e6a0")  # new

# MOSS: olive drab, moss, khaki workwear
const BOG := Color("262c1a")  # new
const MOSS := Color("485428")  # new
const OLIVE := Color("788436")  # new
const LICHEN := Color("acb468")  # new

# LIME: acid, chemical hazard, alien growth
const FERN := Color("2c4612")  # new
const ACID := Color("5a8616")  # new
const LIME := Color("94c824")  # new
const CHARTREUSE := Color("d2f05e")  # new

# RED: diode, danger, red cloth
const WINE := Color("7e2748")  # warning shadows
const CRIMSON := Color("b23a54")  # new
const RED := Color("e95669")  # diode, danger
const ROSE := Color("ff9ca2")  # new

# NEON: magenta neon signs, dyed hair, nightlife
const BERRY := Color("561848")  # new
const MAGENTA := Color("a02882")  # new
const PINK := Color("e052b4")  # new
const BUBBLEGUM := Color("ff9ee0")  # new

## Spacehands 40 first, in their old order, then the 56 added in Spacehands 96.
const ALL: Array[Color] = [
	VOID, NIGHT, DUSK, SLATE, STEEL, HAZE, MIST, PALE,
	BONE, UMBER, RUST, COPPER, BRASS, GOLD, CREAM, ESPRESSO,
	CHESTNUT, SIENNA, PEACH, APRICOT, ABYSS, ORBIT, PETROL, PINE,
	WINE, VIOLET, BLUE, RED, GREEN, ORANGE, CYAN, YELLOW,
	SOOT, GUNMETAL, OXIDE, ENAMEL, SEAFOAM, CELADON, PLUM, MAUVE,
	IRON, PEWTER, CHAR, ASH, STONE, CHALK, DUNE, SAND,
	PARCHMENT, EMBER, FLARE, OCHRE, MUSTARD, LEMON, CLAY, BLUSH,
	SHELL, IVORY, COCOA, BRONZE, TAWNY, SABLE, MAHOGANY, MOCHA,
	ORCHID, LILAC, GRAPE, INDIGO, AMETHYST, NEBULA, COBALT, PERIWINKLE,
	LAVENDER, SKY, DEEPSEA, GLASS, FROST, ICE, TEAL, AQUA,
	LEAF, MINT, BOG, MOSS, OLIVE, LICHEN, FERN, ACID,
	LIME, CHARTREUSE, CRIMSON, ROSE, BERRY, MAGENTA, PINK, BUBBLEGUM,
]

const NAMES := [
	"VOID", "NIGHT", "DUSK", "SLATE", "STEEL", "HAZE", "MIST", "PALE",
	"BONE", "UMBER", "RUST", "COPPER", "BRASS", "GOLD", "CREAM", "ESPRESSO",
	"CHESTNUT", "SIENNA", "PEACH", "APRICOT", "ABYSS", "ORBIT", "PETROL", "PINE",
	"WINE", "VIOLET", "BLUE", "RED", "GREEN", "ORANGE", "CYAN", "YELLOW",
	"SOOT", "GUNMETAL", "OXIDE", "ENAMEL", "SEAFOAM", "CELADON", "PLUM", "MAUVE",
	"IRON", "PEWTER", "CHAR", "ASH", "STONE", "CHALK", "DUNE", "SAND",
	"PARCHMENT", "EMBER", "FLARE", "OCHRE", "MUSTARD", "LEMON", "CLAY", "BLUSH",
	"SHELL", "IVORY", "COCOA", "BRONZE", "TAWNY", "SABLE", "MAHOGANY", "MOCHA",
	"ORCHID", "LILAC", "GRAPE", "INDIGO", "AMETHYST", "NEBULA", "COBALT", "PERIWINKLE",
	"LAVENDER", "SKY", "DEEPSEA", "GLASS", "FROST", "ICE", "TEAL", "AQUA",
	"LEAF", "MINT", "BOG", "MOSS", "OLIVE", "LICHEN", "FERN", "ACID",
	"LIME", "CHARTREUSE", "CRIMSON", "ROSE", "BERRY", "MAGENTA", "PINK", "BUBBLEGUM",
]

## The ramps: name: [[darkest, shadow, base, light], below, above, warm, cool].
## "below"/"above" are the colours one step past either end; "warm"/"cool" name
## the ramp a colour moves to when warmed (lamp light) or cooled (shade, night).
## tools/art_src/v3 reads this table too, so keep one ramp per line.
const RAMPS := {
	"NAVY": [["VOID", "NIGHT", "DUSK", "SLATE"], "VOID", "STEEL", "PLUM", "BLUE"],
	"STEEL": [["STEEL", "HAZE", "MIST", "PALE"], "SLATE", "BONE", "SAND", "ICE"],
	"IRON": [["SOOT", "GUNMETAL", "IRON", "PEWTER"], "VOID", "MIST", "ASH", "NAVY"],
	"ASH": [["CHAR", "ASH", "STONE", "CHALK"], "VOID", "PALE", "SAND", "IRON"],
	"SAND": [["DUNE", "SAND", "PARCHMENT", "BONE"], "UMBER", "BONE", "PEACH", "ASH"],
	"BRASS": [["RUST", "COPPER", "BRASS", "GOLD"], "UMBER", "CREAM", "FLAME", "SAND"],
	"FLAME": [["EMBER", "FLARE", "ORANGE", "CREAM"], "UMBER", "BONE", "FLAME", "BRASS"],
	"YELLOW": [["OCHRE", "MUSTARD", "LEMON", "YELLOW"], "DUNE", "BONE", "BRASS", "LIME"],
	"SHELL": [["CLAY", "BLUSH", "SHELL", "IVORY"], "MAUVE", "BONE", "PEACH", "PLUM"],
	"PEACH": [["CHESTNUT", "SIENNA", "PEACH", "APRICOT"], "ESPRESSO", "CREAM", "SAND", "SHELL"],
	"COCOA": [["ESPRESSO", "COCOA", "BRONZE", "TAWNY"], "UMBER", "APRICOT", "PEACH", "DEEP"],
	"DEEP": [["SABLE", "UMBER", "MAHOGANY", "MOCHA"], "VOID", "BRONZE", "COCOA", "PLUM"],
	"PLUM": [["PLUM", "MAUVE", "ORCHID", "LILAC"], "VOID", "PALE", "DEEP", "VIOLET"],
	"VIOLET": [["GRAPE", "INDIGO", "VIOLET", "AMETHYST"], "VOID", "LILAC", "PLUM", "NEBULA"],
	"NEBULA": [["NEBULA", "COBALT", "PERIWINKLE", "LAVENDER"], "VOID", "PALE", "VIOLET", "BLUE"],
	"BLUE": [["ABYSS", "ORBIT", "BLUE", "SKY"], "VOID", "FROST", "NEBULA", "ICE"],
	"ICE": [["DEEPSEA", "GLASS", "FROST", "ICE"], "NIGHT", "BONE", "STEEL", "CYAN"],
	"CYAN": [["PETROL", "TEAL", "AQUA", "CYAN"], "NIGHT", "ICE", "ENAMEL", "ICE"],
	"ENAMEL": [["OXIDE", "ENAMEL", "SEAFOAM", "CELADON"], "SOOT", "PALE", "MOSS", "CYAN"],
	"GREEN": [["PINE", "LEAF", "GREEN", "MINT"], "PETROL", "BONE", "LIME", "ENAMEL"],
	"MOSS": [["BOG", "MOSS", "OLIVE", "LICHEN"], "VOID", "CELADON", "SAND", "ENAMEL"],
	"LIME": [["FERN", "ACID", "LIME", "CHARTREUSE"], "BOG", "YELLOW", "YELLOW", "GREEN"],
	"RED": [["WINE", "CRIMSON", "RED", "ROSE"], "PLUM", "BONE", "FLAME", "NEON"],
	"NEON": [["BERRY", "MAGENTA", "PINK", "BUBBLEGUM"], "PLUM", "BONE", "RED", "VIOLET"],
}

## A palette colour by its name, e.g. Pal.named("BRASS").
static func named(n: String) -> Color:
	var i := NAMES.find(n)
	assert(i >= 0, "no palette colour " + n)
	return ALL[i]

## The name of a palette colour, or "" if it is not one.
static func name_of(c: Color) -> String:
	return str(_index().by_rgb.get(c.to_html(false), ""))

static func contains(c: Color) -> bool:
	return rgb_keys().has(c.to_html(false))

static func rgb_keys() -> Dictionary:
	var d := {}
	for p in ALL:
		d[p.to_html(false)] = true
	return d

## The ramp a colour belongs to, e.g. "BRASS" for "GOLD".
static func ramp_of(n: String) -> String:
	return str(_index().ramp.get(n, ""))

## Steps along a ramp: n < 0 darker, n > 0 lighter. Past either end it
## continues into the ramp's below/above colour. VOID is the floor.
static func step(n: String, k: int) -> String:
	var out := n
	for i in absi(k):
		out = str(_index().darker[out] if k < 0 else _index().lighter[out])
	return out

static func darker(n: String) -> String:
	return step(n, -1)

static func lighter(n: String) -> String:
	return step(n, 1)

## Across ramps at the same lightness: lamp light (warmer), shade (cooler).
static func warmer(n: String) -> String:
	return str(_index().warmer[n])

static func cooler(n: String) -> String:
	return str(_index().cooler[n])

## A whole step table as Color -> Color, for recolouring images:
## table("darker"), table("lighter"), table("warmer"), table("cooler").
static func table(kind: String) -> Dictionary:
	var src: Dictionary = _index()[kind]
	var d := {}
	for n in src:
		d[named(n)] = named(src[n])
	return d

## Perceived lightness (OKLab L, 0..1): how warmer/cooler pick a partner.
static func lightness(c: Color) -> float:
	var r := c.srgb_to_linear()
	var l := pow(0.4122214708 * r.r + 0.5363325363 * r.g + 0.0514459929 * r.b, 1.0 / 3.0)
	var m := pow(0.2119034982 * r.r + 0.6806995451 * r.g + 0.1073969566 * r.b, 1.0 / 3.0)
	var s := pow(0.0883024619 * r.r + 0.2817188376 * r.g + 0.6299787005 * r.b, 1.0 / 3.0)
	return 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s

static var _idx := {}

static func _index() -> Dictionary:
	if not _idx.is_empty():
		return _idx
	var ramp := {}
	var darker := {}
	var lighter := {}
	var warmer := {}
	var cooler := {}
	var by_rgb := {}
	for i in ALL.size():
		by_rgb[ALL[i].to_html(false)] = NAMES[i]
	for r in RAMPS:
		var e: Array = RAMPS[r]
		var cols: Array = e[0]
		for i in cols.size():
			ramp[cols[i]] = r
			darker[cols[i]] = cols[i - 1] if i > 0 else e[1]
			lighter[cols[i]] = cols[i + 1] if i < cols.size() - 1 else e[2]
	for r in RAMPS:
		var e: Array = RAMPS[r]
		warmer.merge(_match(e[0], RAMPS[e[3]][0]))
		cooler.merge(_match(e[0], RAMPS[e[4]][0]))
	_idx = {"ramp": ramp, "darker": darker, "lighter": lighter, "warmer": warmer,
		"cooler": cooler, "by_rgb": by_rgb}
	return _idx

## Map a ramp onto its partner ramp: order kept (darker stays darker), each
## colour to a partner of near lightness; two steps merge into one only when
## that is clearly closer (it costs 0.08 of lightness). Same rule as
## tools/art_src/v3/ramps.py.
static func _match(src: Array, dst: Array) -> Dictionary:
	var best := [0, 0, 0, 0]
	var best_cost := 1e9
	for a in 4:
		for b in range(a, 4):
			for c in range(b, 4):
				for d in range(c, 4):
					var js := [a, b, c, d]
					var cost := 0.0
					var used := {}
					for i in 4:
						cost += absf(lightness(named(src[i])) - lightness(named(dst[js[i]])))
						used[js[i]] = true
					cost += 0.08 * (4 - used.size())
					if cost < best_cost:
						best = js
						best_cost = cost
	var out := {}
	for i in 4:
		out[src[i]] = dst[best[i]]
	return out
