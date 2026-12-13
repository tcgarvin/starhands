class_name World
extends RefCounted
## The shared world, shaped for an MMO from day one (Tim, 13 Dec 2026).
##
## Ships are entities with owners and timetables on the galaxy clock, not
## scenery generated for one player. A ship's position is a pure function of
## galaxy time, so every client (and later the server) agrees where it is
## without simulating ticks, and catching up after a week away is the same
## calculation as now. Each voyage has crew slots; NPC hands fill some of them
## on a schedule during the dwell before departure, in the same slots real
## players will fill later, so a berth can be gone before you get to it.
##
## Content lives here as data. Runtime state (who signed on where) lives in
## the game service.

const EPOCH := 1797000000          # galaxy time zero (unix seconds)

const PORTS := {
	"brassmoor": {"name": "BRASSMOOR", "kind": "HUB",
		"blurb": "A BUSY RING PORT. EVERYONE PASSES THROUGH BRASSMOOR SOONER OR LATER."},
	"kettle": {"name": "KETTLE REACH", "kind": "FRONTIER",
		"blurb": "A REFUELLING STATION ON THE EDGE OF THE BELT. QUIET, WARM, ONE GOOD CANTINA."},
}

const STATIONS := {
	"electrical": {"name": "ELECTRICAL", "puzzle": "shunt", "open": true},
	"cargo": {"name": "CARGO", "puzzle": "", "open": false},
	"helm": {"name": "HELM", "puzzle": "", "open": false},
	"engine": {"name": "ENGINE", "puzzle": "", "open": false},
}

## Ships run a two-port shuttle: dwell at A, fly to B, dwell, fly back.
## leg and dwell are in seconds; phase offsets the timetable.
const SHIPS := {
	"molly": {"name": "MOLLY'S FOLLY", "hull": "FREIGHTER", "owner": "npc:molly",
		"route": ["brassmoor", "kettle"], "leg": 1200, "dwell": 900, "phase": 0,
		"slots": ["electrical", "cargo", "helm", "engine"], "wage": 1.5},
	"tern": {"name": "GREY TERN", "hull": "COURIER", "owner": "npc:okafor",
		"route": ["kettle", "brassmoor"], "leg": 720, "dwell": 600, "phase": 500,
		"slots": ["electrical", "helm"], "wage": 2.0},
	"bucket": {"name": "BUCKET OF BOLTS", "hull": "TUG", "owner": "npc:rasp",
		"route": ["brassmoor", "kettle"], "leg": 1800, "dwell": 1200, "phase": 1300,
		"slots": ["electrical", "cargo", "engine"], "wage": 1.25},
	"lantern": {"name": "LANTERN", "hull": "HAULER", "owner": "npc:vey",
		"route": ["kettle", "brassmoor"], "leg": 1500, "dwell": 900, "phase": 2100,
		"slots": ["electrical", "cargo", "helm", "engine"], "wage": 1.5},
	"wick": {"name": "SLOW WICK", "hull": "BARGE", "owner": "npc:hollis",
		"route": ["brassmoor", "kettle"], "leg": 2400, "dwell": 1200, "phase": 3000,
		"slots": ["electrical", "cargo", "cargo", "engine"], "wage": 1.0},
	"dart": {"name": "PAPER DART", "hull": "SKIFF", "owner": "npc:imre",
		"route": ["kettle", "brassmoor"], "leg": 600, "dwell": 900, "phase": 800,
		"slots": ["electrical", "helm"], "wage": 2.5},
}

const NPC_HANDS := ["ODA", "PIP", "MARLOW", "JUN", "TESS", "BRAM", "NELL", "KIT", "SOLA", "DEX",
	"RUE", "HOB", "IVY", "LARK", "MOSS", "WREN", "ABEL", "CORA", "FINN", "GUS"]

const TUG_PRICE := 7500

static func cycle(ship: Dictionary) -> int:
	return (ship.leg + ship.dwell) * 2

## Where a ship is at galaxy time t:
## {state: "docked"|"transit", at, from, to, voyage, depart, arrive, progress}
## voyage = index of the next (or current) departure; it counts up forever.
static func ship_at(id: String, t: int) -> Dictionary:
	var sh: Dictionary = SHIPS[id]
	var c := cycle(sh)
	var since := t - EPOCH + int(sh.phase)
	var n := floori(float(since) / c)
	var into: int = since - n * c
	var half: int = sh.leg + sh.dwell
	var leg_i := 0 if into < half else 1
	var in_leg := into - leg_i * half
	var start := t - in_leg                 # start of this dwell
	var voyage := n * 2 + leg_i
	var a: String = sh.route[leg_i]
	var b: String = sh.route[1 - leg_i]
	var depart := start + int(sh.dwell)
	var arrive := depart + int(sh.leg)
	if in_leg < sh.dwell:
		return {"state": "docked", "at": a, "from": a, "to": b, "voyage": voyage,
			"depart": depart, "arrive": arrive, "progress": 0.0}
	return {"state": "transit", "at": "", "from": a, "to": b, "voyage": voyage,
		"depart": depart, "arrive": arrive, "progress": float(t - depart) / sh.leg}

## The departure/arrival times of a given voyage index.
static func voyage_times(id: String, voyage: int) -> Dictionary:
	var sh: Dictionary = SHIPS[id]
	var half: int = sh.leg + sh.dwell
	var dwell_start := EPOCH - int(sh.phase) + voyage * half
	var depart := dwell_start + int(sh.dwell)
	return {"dwell_start": dwell_start, "depart": depart, "arrive": depart + int(sh.leg),
		"from": sh.route[voyage % 2], "to": sh.route[(voyage + 1) % 2]}

## NPC crew for a voyage: for each slot, whether an NPC takes it and when
## (seconds into the dwell). Deterministic per (ship, voyage).
static func npc_crew(id: String, voyage: int) -> Array:
	var sh: Dictionary = SHIPS[id]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s:%d" % [id, voyage])
	var out := []
	for i in sh.slots.size():
		var takes := rng.randf() < 0.6
		out.append({"slot": i, "station": sh.slots[i], "npc": takes,
			"name": NPC_HANDS[rng.randi_range(0, NPC_HANDS.size() - 1)],
			"at": rng.randi_range(0, int(sh.dwell * 0.9))})
	return out

static func ships_at_port(port: String, t: int) -> Array:
	var out := []
	for id in SHIPS:
		var w := ship_at(id, t)
		if w.state == "docked" and w.at == port:
			out.append(id)
	return out

static func port_name(id: String) -> String:
	return PORTS[id].name if PORTS.has(id) else id.to_upper()
