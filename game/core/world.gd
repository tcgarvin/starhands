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
	"brassmoor": {"name": "Brassmoor", "kind": "HUB",
		"blurb": "A busy ring port. Everyone passes through Brassmoor sooner or later."},
	"kettle": {"name": "Kettle Reach", "kind": "FRONTIER",
		"blurb": "A refuelling station on the edge of the belt. Quiet, warm, one good cantina."},
}

const STATIONS := {
	"electrical": {"name": "Electrical", "puzzle": "shunt", "open": true},
	"cargo": {"name": "Cargo", "puzzle": "", "open": false},
	"helm": {"name": "Helm", "puzzle": "", "open": false},
	"engine": {"name": "Engine", "puzzle": "", "open": false},
}

## Ships run a two-port shuttle: dwell at A, fly to B, dwell, fly back.
## leg and dwell are in seconds; phase offsets the timetable. wage is the
## berth wage per minute in flight; rate multiplies shift pay aboard; grade
## is the Electrical grade a ship asks of a hand who joins underway.
const SHIPS := {
	"molly": {"name": "Molly's Folly", "hull": "freighter", "owner": "npc:molly",
		"route": ["brassmoor", "kettle"], "leg": 1200, "dwell": 900, "phase": 0,
		"slots": ["electrical", "cargo", "helm", "engine"], "wage": 1.5, "rate": 1.0, "grade": 1},
	"tern": {"name": "Grey Tern", "hull": "courier", "owner": "npc:okafor",
		"route": ["kettle", "brassmoor"], "leg": 720, "dwell": 600, "phase": 500,
		"slots": ["electrical", "helm"], "wage": 2.0, "rate": 1.2, "grade": 3},
	"bucket": {"name": "Bucket of Bolts", "hull": "tug", "owner": "npc:rasp",
		"route": ["brassmoor", "kettle"], "leg": 1800, "dwell": 1200, "phase": 1300,
		"slots": ["electrical", "cargo", "engine"], "wage": 1.25, "rate": 1.0, "grade": 1},
	"lantern": {"name": "Lantern", "hull": "hauler", "owner": "npc:vey",
		"route": ["kettle", "brassmoor"], "leg": 1500, "dwell": 900, "phase": 2100,
		"slots": ["electrical", "cargo", "helm", "engine"], "wage": 1.5, "rate": 1.1, "grade": 2},
	"wick": {"name": "Slow Wick", "hull": "barge", "owner": "npc:hollis",
		"route": ["brassmoor", "kettle"], "leg": 2400, "dwell": 1200, "phase": 3000,
		"slots": ["electrical", "cargo", "cargo", "engine"], "wage": 1.0, "rate": 0.9, "grade": 1},
	"dart": {"name": "Paper Dart", "hull": "skiff", "owner": "npc:imre",
		"route": ["kettle", "brassmoor"], "leg": 600, "dwell": 900, "phase": 800,
		"slots": ["electrical", "helm"], "wage": 2.5, "rate": 1.3, "grade": 4},
	"magpie": {"name": "Magpie", "hull": "salvager", "owner": "npc:quill",
		"route": ["brassmoor", "kettle"], "leg": 2700, "dwell": 900, "phase": 400,
		"slots": ["electrical", "cargo", "engine"], "wage": 1.25, "rate": 1.05, "grade": 1},
	"hearth": {"name": "Hearthstone", "hull": "liner", "owner": "npc:adaeze",
		"route": ["kettle", "brassmoor"], "leg": 3600, "dwell": 1500, "phase": 1700,
		"slots": ["electrical", "electrical", "helm", "engine"], "wage": 1.75, "rate": 1.15, "grade": 2},
	"thimble": {"name": "Thimble", "hull": "shuttle", "owner": "npc:bo",
		"route": ["brassmoor", "kettle"], "leg": 900, "dwell": 600, "phase": 2500,
		"slots": ["electrical", "helm"], "wage": 1.5, "rate": 1.0, "grade": 1},
	"auger": {"name": "Long Auger", "hull": "miner", "owner": "npc:sev",
		"route": ["kettle", "brassmoor"], "leg": 4200, "dwell": 1200, "phase": 3300,
		"slots": ["electrical", "cargo", "cargo", "engine"], "wage": 1.1, "rate": 1.25, "grade": 6},
}

## Stations a hand can work. Only Electrical has a puzzle so far.
const STATION_INFO := {
	"electrical": {"blurb": "Keep the ship's power up: push modules into the panel and match four alike to light the sockets."},
	"cargo": {"blurb": "Stow the hold so nothing shifts in flight. Coming soon."},
	"helm": {"blurb": "Hold the course through traffic and debris. Coming soon."},
	"engine": {"blurb": "Keep the drive in balance and the heat down. Coming soon."},
}

const NPC_HANDS := ["Oda", "Pip", "Marlow", "Jun", "Tess", "Bram", "Nell", "Kit", "Sola", "Dex",
	"Rue", "Hob", "Ivy", "Lark", "Moss", "Wren", "Abel", "Cora", "Finn", "Gus"]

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
		var roll := rng.randf()
		# Electrical is always short-handed: fewer NPCs want the job
		var takes := roll < (0.35 if sh.slots[i] == "electrical" else 0.6)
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

## Who's about a port at galaxy time t, by venue (no players yet: NPC hands).
## Crews of ships at the dock stand at the Docks ("ships"); hands between
## berths loaf in the social venue; traders fill the exchange ("trade").
## Deterministic per 15-minute window, so every client sees the same crowd.
## [{name, venue, ship ("" if none), seed (for their look)}]
static func crowd(port: String, t: int) -> Array:
	var out := []
	var used := {}
	for id in ships_at_port(port, t):
		var w := ship_at(id, t)
		var vt := voyage_times(id, int(w.voyage))
		for c in npc_crew(id, int(w.voyage)):
			if c.npc and t >= vt.dwell_start + int(c.at) and not used.has(c.name):
				used[c.name] = true
				out.append({"name": c.name, "venue": "ships", "ship": id, "seed": hash(c.name)})
	var win := floori(float(t - EPOCH) / 900.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s:%d" % [port, win])
	var hub: bool = PORTS.get(port, {}).get("kind", "") == "HUB"
	var loafers := rng.randi_range(3, 7) if hub else rng.randi_range(1, 3)
	var free := NPC_HANDS.filter(func(n): return not used.has(n))
	for i in mini(loafers, free.size()):
		var n: String = free[rng.randi_range(0, free.size() - 1)]
		free.erase(n)
		out.append({"name": n, "venue": "social", "ship": "", "seed": hash(n)})
	# dock hands working the berths (anonymous: crowd specks at the docks)
	for i in (rng.randi_range(5, 9) if hub else rng.randi_range(2, 4)):
		out.append({"name": "Docker %d" % i, "venue": "ships", "ship": "", "seed": hash("dock:%s:%d:%d" % [port, win, i])})
	var traders := rng.randi_range(9, 16) if hub else rng.randi_range(2, 5)
	for i in traders:
		out.append({"name": "Trader %d" % i, "venue": "trade", "ship": "", "seed": hash("%s:%d:%d" % [port, win, i])})
	return out

## Port traffic from the timetables: arrivals and departures at a port
## between `since` and t, newest first. [{t, text}]
static func port_traffic(port: String, t: int, since: int) -> Array:
	var out := []
	for id in SHIPS:
		var w := ship_at(id, t)
		for v in range(int(w.voyage) - 6, int(w.voyage) + 1):
			var vt := voyage_times(id, v)
			if vt.to == port and vt.arrive <= t and vt.arrive >= since:
				out.append({"t": vt.arrive, "ship": SHIPS[id].name, "what": "Docked from %s" % port_name(vt.from),
					"text": "%s docked from %s." % [SHIPS[id].name, port_name(vt.from)]})
			if vt.from == port and vt.depart <= t and vt.depart >= since:
				out.append({"t": vt.depart, "ship": SHIPS[id].name, "what": "Cast off for %s" % port_name(vt.to),
					"text": "%s cast off for %s." % [SHIPS[id].name, port_name(vt.to)]})
	out.sort_custom(func(a, b): return a.t > b.t)
	return out
