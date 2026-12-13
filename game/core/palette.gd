class_name Pal
extends RefCounted
## "Spacehands 40": the one fixed palette. Codex's Spacehands 32 (art
## direction v1) plus eight material and atmosphere colours for the
## "inhabited machine" direction (v2, 13 Dec 2026): enamel machinery, iron
## wells and warm plum interiors. Every pixel
## the game draws must be one of these (tools/art_lint.sh checks).
## Style sentence for every asset brief: see docs/art-direction.md.

# A. Midnight & steel: the structural backbone, most pixels on most screens
const VOID := Color("090c21")    # deep space, recesses, darkest outlines
const NIGHT := Color("111735")   # console wells, puzzle sockets
const DUSK := Color("1c274b")    # main navy panels
const SLATE := Color("30416a")   # raised navy surfaces, workwear
const STEEL := Color("4d6086")   # painted steel, panel edges
const HAZE := Color("7788a8")    # unpowered pipes, hull faces
const MIST := Color("abb9cc")    # steel highlights, secondary text
const PALE := Color("d9dfdc")    # chrome, small markings
const BONE := Color("fff3d6")    # primary text, brightest reflections

# B. Foundry brass: the signature material, and hot machinery
const UMBER := Color("402039")   # metal shadows, dark leather, hair
const RUST := Color("773329")    # brass underside, worn fittings
const COPPER := Color("b85627")  # bevel shadows, heated pipe edges
const BRASS := Color("dc842d")   # main gold frame surface, credits
const GOLD := Color("f5bd4d")    # lit brass edges, active controls
const CREAM := Color("ffe39a")   # glints, hot pipe cores

# C. Crew & leather: microsprite skin, hair, leather
const ESPRESSO := Color("4b2935")
const CHESTNUT := Color("854333")
const SIENNA := Color("bd6c48")
const PEACH := Color("efa477")
const APRICOT := Color("ffce96")

# D. Deep space & utility
const ABYSS := Color("10245c")   # planet shadow, nebulae
const ORBIT := Color("19469a")   # planet surface, glass
const PETROL := Color("12505f")  # coolant, cyan shadows
const PINE := Color("246044")    # success shadow, vegetation
const WINE := Color("7e2748")    # warning shadows

# E. Shunt electrical components: the most saturated colours, a value ladder
const VIOLET := Color("6333a2")  # inductor
const BLUE := Color("2864d9")    # capacitor
const RED := Color("e95669")     # diode, danger
const GREEN := Color("50b56b")   # transistor, good
const ORANGE := Color("ffa336")  # resistor, heat
const CYAN := Color("6be4f2")    # oscillator, electricity
const YELLOW := Color("fff188")  # battery, charge

# F. Materials & atmosphere (v2)
const SOOT := Color("171b29")     # rubber, machine recesses, dark iron
const GUNMETAL := Color("343945") # worn iron, mounting plates, sockets
const OXIDE := Color("224348")    # enamel shadow edge
const ENAMEL := Color("367069")   # green machine paint
const SEAFOAM := Color("65a28a")  # enamel facing up
const CELADON := Color("a5c6a2")  # worn enamel edges, stencils
const PLUM := Color("35243f")     # warm interior shadow
const MAUVE := Color("67405a")    # furniture, dusk light

const ALL: Array[Color] = [
	VOID, NIGHT, DUSK, SLATE, STEEL, HAZE, MIST, PALE, BONE,
	UMBER, RUST, COPPER, BRASS, GOLD, CREAM,
	ESPRESSO, CHESTNUT, SIENNA, PEACH, APRICOT,
	ABYSS, ORBIT, PETROL, PINE, WINE,
	VIOLET, BLUE, RED, GREEN, ORANGE, CYAN, YELLOW,
	SOOT, GUNMETAL, OXIDE, ENAMEL, SEAFOAM, CELADON, PLUM, MAUVE,
]

const NAMES := ["VOID", "NIGHT", "DUSK", "SLATE", "STEEL", "HAZE", "MIST", "PALE", "BONE",
	"UMBER", "RUST", "COPPER", "BRASS", "GOLD", "CREAM",
	"ESPRESSO", "CHESTNUT", "SIENNA", "PEACH", "APRICOT",
	"ABYSS", "ORBIT", "PETROL", "PINE", "WINE",
	"VIOLET", "BLUE", "RED", "GREEN", "ORANGE", "CYAN", "YELLOW",
	"SOOT", "GUNMETAL", "OXIDE", "ENAMEL", "SEAFOAM", "CELADON", "PLUM", "MAUVE"]

## A palette colour by its name, e.g. Pal.named("BRASS").
static func named(n: String) -> Color:
	var i := NAMES.find(n)
	assert(i >= 0, "no palette colour " + n)
	return ALL[i]

static func contains(c: Color) -> bool:
	return rgb_keys().has(c.to_html(false))

static func rgb_keys() -> Dictionary:
	var d := {}
	for p in ALL:
		d[p.to_html(false)] = true
	return d
