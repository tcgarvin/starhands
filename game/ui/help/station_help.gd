class_name StationHelp
extends RefCounted
## What the help book shows for each station: the basics, then every unlock
## up to your grade, each with a live demo and one line (docs/unlocks).
## Only what's in the game today; part 2's new mechanics join as they land.

const PAGES := {
	"electrical": [
		{"g": 1, "head": "PUSH A PART IN", "demo": "push", "line": "You hold one part. Drag it into a row or column; the part pushed out the far end is your next."},
		{"g": 1, "head": "FOUR TOUCHING POP", "demo": "pop", "line": "Four or more of a colour touching pop. What's above falls, and can pop again."},
		{"g": 1, "head": "LIGHT THE DARK", "demo": "light", "line": "Pops light the dark sockets under them. Light them all before the charge runs out."},
		{"g": 1, "head": "THE ARC", "demo": "arc", "line": "When the sockets spark, the panel's nearly live: a pop also lights the dark sockets beside it."},
		{"g": 2, "head": "STARS MATCH", "demo": "star", "line": "A star is a part of its colour. When it pops, every part of that colour pops with it."},
		{"g": 3, "head": "BOLT", "demo": "bolt", "line": "Push a bolt out and it blasts its whole line, lighting every socket in it."},
		{"g": 4, "head": "CROSS AND RING", "demo": "cross+ring", "line": "New panels go dark in new shapes."},
		{"g": 5, "head": "CELL", "demo": "cell", "line": "Push a cell out for charge back."},
		{"g": 7, "head": "CORNERS", "demo": "corners", "line": "Corner panels: the dark sits where pops are hardest to reach."},
		{"g": 9, "head": "ANCHOR", "demo": "anchor", "line": "An anchor locks its row and column. Pop beneath it to sink it to the bottom for charge."},
		{"g": 10, "head": "CHECKER AND STRIPES", "demo": "checker+stripes", "line": "More panel shapes join the rotation."},
		{"g": 14, "head": "BLACKOUT", "demo": "all", "line": "Sometimes the whole panel is dark."},
		{"g": 22, "head": "STONES", "demo": "stones", "line": "Stones never pop by colour. A pop right beside one breaks it."},
		{"g": 30, "head": "SIXTH COLOUR", "demo": "six", "line": "A sixth colour joins the panel, with more charge to match."},
	],
	"engine": [
		{"g": 1, "head": "TURN THE SECTIONS", "demo": "turn", "line": "Tap a section to turn it. Join the conduit before the burn lights."},
		{"g": 1, "head": "FEED THE DRIVE", "demo": "feed", "line": "The burn never stops. Turn sections ahead of it; every one it runs feeds the drive."},
		{"g": 1, "head": "OUT THE PORT", "demo": "port", "line": "Fill the drive and the exhaust port opens. Run the burn out through it."},
		{"g": 1, "head": "BOOST", "demo": "boost", "line": "BOOST races the burn along joined conduit. Longer boosts pay more."},
		{"g": 2, "head": "DOUBLE BENDS", "demo": "double", "line": "Two bends in one section. The burn can run both halves."},
		{"g": 4, "head": "BOLTED SECTIONS", "demo": "bolt", "line": "Bolted sections won't turn. Plan round them."},
		{"g": 9, "head": "SWAP", "demo": "swap", "line": "Run the burn through a swap token, then tap the swap key and two sections to trade them. Bolted ones too."},
		{"g": 14, "head": "SLAG", "demo": "slag", "line": "Slag is a dead section. Steer round it."},
	],
	"helm": [
		{"g": 1, "head": "COUNT THE CONTACTS", "demo": "count", "line": "A number counts the contacts in the eight sectors round it. Tap it to see which."},
		{"g": 1, "head": "MARK AND LOCK", "demo": "mark", "line": "Mark a contact and LOCK before the arm comes round. Each sweep brings new readings."},
		{"g": 1, "head": "MORE MARKS, MORE READINGS", "demo": "more", "line": "Every extra mark you lock buys two more readings next sweep."},
		{"g": 1, "head": "THE RECKONING", "demo": "reckon", "line": "Nothing is checked until the end. Find enough contacts to plot a course."},
		{"g": 2, "head": "ONE OR MORE", "demo": "oneplus", "line": "Fog beside a clear sector reads 1+: at least one contact round it."},
		{"g": 4, "head": "SIX CONTACTS", "demo": "six", "line": "Six contacts on the scope, five to find."},
		{"g": 16, "head": "WIDE SCOPE", "demo": "wide", "line": "The scope opens to seven by seven, with more contacts to find."},
	],
	"cargo": [
		{"g": 1, "head": "SLIDE A CRATE", "demo": "slide", "line": "Drag a crate along its tier. It stops at anything in the way; with nothing under it, it drops."},
		{"g": 1, "head": "FULL TIERS GO", "demo": "tier", "line": "Fill a tier wall to wall and the crane lifts it out. What's above drops, and can fill another."},
		{"g": 1, "head": "GOLD CRATES", "demo": "gold", "line": "Gold crates are her manifest. Clear one's tier to move it: one less for the robots, so she sails sooner."},
		{"g": 1, "head": "THE LIFT", "demo": "lift", "line": "Each move the lift brings up the waiting tier. Wait and it comes anyway; hold PASS to call it now."},
		{"g": 2, "head": "SLING", "demo": "sling", "line": "When a sling's tier goes, it takes the tiers above and below with it."},
		{"g": 3, "head": "CHAINS", "demo": "chain", "line": "Two clears from one move: the crane grabs the lowest gold crate too. Three clears, two more."},
		{"g": 5, "head": "BALLAST", "demo": "ballast", "line": "Ballast is bolted down: it won't slide. It drops, and goes with its tier."},
		{"g": 10, "head": "FIVE A BATCH", "demo": "five", "line": "Five gold crates a batch, and four tiers stay when the lift clears down."},
		{"g": 20, "head": "SIX A BATCH", "demo": "six", "line": "Six gold crates a batch."},
	],
	"mining": [
		{"g": 1, "head": "CUT A SEAM", "demo": "cut", "line": "Tap two or more blocks of one ore touching. The seam is cut into the hopper; the rest slides to the low side."},
		{"g": 1, "head": "BIG SEAMS PAY", "demo": "big", "line": "A seam is worth its size squared. Join ore up before you cut it. Every full hopper mark is a scoop for her hold."},
		{"g": 1, "head": "TURN THE ROCK", "demo": "turn", "line": "Swipe, or pull a TURN lever, to make another side the low side. Three turns a rock."},
		{"g": 1, "head": "EARN A TURN", "demo": "earn", "line": "Cut ten or more in one seam and you earn another turn, up to five. The grapple lets go when its lamps run out."},
		{"g": 3, "head": "BOLTS", "demo": "bolt", "line": "Bolts never move, and nothing slides past one."},
		{"g": 5, "head": "GEODES", "demo": "geode", "line": "A geode counts as any ore."},
		{"g": 8, "head": "FIFTH ORE", "demo": "five", "line": "A fifth ore runs through the rock."},
		{"g": 11, "head": "SLAG", "demo": "slag", "line": "Slag slides but never cuts. A cut beside it breaks it."},
		{"g": 20, "head": "SIXTH ORE", "demo": "six", "line": "A sixth ore runs through the rock."},
	],
}

const NAMES := {"electrical": "ELECTRICAL", "engine": "ENGINE", "helm": "HELM", "cargo": "CARGO", "mining": "MINING"}

## Pages up to this grade, in order.
static func pages(station: String, grade: int) -> Array:
	return PAGES.get(station, []).filter(func(p): return int(p.g) <= grade)

## The next page you haven't reached (or {}).
static func next_page(station: String, grade: int) -> Dictionary:
	for p in PAGES.get(station, []):
		if int(p.g) > grade:
			return p
	return {}

static func demo(station: String, id: String) -> HelpDemo:
	match station:
		"electrical": return ShuntDemos.make(id)
		"engine": return BurnDemos.make(id)
		"helm": return SweepDemos.make(id)
		"cargo": return HoistDemos.make(id)
		"mining": return HewDemos.make(id)
	return null
