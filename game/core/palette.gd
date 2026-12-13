class_name Pal
extends RefCounted
## The one fixed palette. Every pixel the game draws must be one of these
## colours (tools/art_lint.sh checks sprites and rendered frames).
## Ramps shift hue: darks lean purple/blue, lights lean warm.

# Space / neutral ramp (UI chrome, hull, text)
const VOID := Color("0b0a14")
const NIGHT := Color("161527")
const DUSK := Color("23213b")
const SLATE := Color("343252")
const STEEL := Color("4a4a6e")
const HAZE := Color("6a6d93")
const MIST := Color("959ab8")
const PALE := Color("c8ccdf")
const BONE := Color("f2f0e6")

# Amber ramp (reactor, highlights, credits)
const RUST := Color("3b1d1a")
const EMBER := Color("6e2f20")
const COPPER := Color("a84a26")
const ORANGE := Color("d9772c")
const AMBER := Color("f2a93b")
const GOLD := Color("fbd46a")
const CREAM := Color("fff2a8")

# Teal ramp (electrical, tech)
const DEEP := Color("0f2b33")
const SEA := Color("14505a")
const TEAL := Color("1d7f80")
const JADE := Color("33b0a4")
const MINT := Color("6fdcc0")
const FOAM := Color("b8f5df")

# Red ramp (danger)
const WINE := Color("4a1530")
const CRIMSON := Color("8a1f3b")
const RED := Color("c9374a")
const CORAL := Color("f0686a")

# Green ramp (good)
const MOSS := Color("1f3a24")
const FERN := Color("2f6b34")
const LEAF := Color("5aa83f")
const LIME := Color("a5d65a")

# Blue ramp (shields, sky)
const NAVY := Color("1a2c6b")
const BLUE := Color("2f58b5")

const ALL: Array[Color] = [
	VOID, NIGHT, DUSK, SLATE, STEEL, HAZE, MIST, PALE, BONE,
	RUST, EMBER, COPPER, ORANGE, AMBER, GOLD, CREAM,
	DEEP, SEA, TEAL, JADE, MINT, FOAM,
	WINE, CRIMSON, RED, CORAL,
	MOSS, FERN, LEAF, LIME,
	NAVY, BLUE,
]

static func contains(c: Color) -> bool:
	var key := c.to_rgba32() | 0xff
	for p in ALL:
		if (p.to_rgba32() | 0xff) == key:
			return true
	return false

static func rgb_keys() -> Dictionary:
	var d := {}
	for p in ALL:
		d[p.to_html(false)] = true
	return d
