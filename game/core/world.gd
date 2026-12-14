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
	"electrical": {"name": "Electrical", "puzzle": "shunt", "open": true, "screen": "electrical"},
	"cargo": {"name": "Cargo", "puzzle": "", "open": false},
	"helm": {"name": "Helm", "puzzle": "sweep", "open": true, "screen": "helm"},
	"engine": {"name": "Engine", "puzzle": "burn", "open": true, "screen": "engine"},
}

## Ships run a two-port route: dwell at A, fly to B, dwell, fly back.
## leg is the crossing in seconds with only her robots working (x1); hands
## make her faster (ShipStats). dwell is in seconds; phase offsets the
## timetable. fare is the berth pay for a whole leg (paid by the share of
## the distance you were aboard for, so a fast ship never pays less); rate
## multiplies shift pay aboard; grade is the Electrical grade a ship asks of
## a hand who joins underway (at any station). slots are seats: one hand per seat, and the
## ship's robot works any seat no hand holds.
const SHIPS := {
	"molly": {"name": "Molly's Folly", "hull": "freighter", "owner": "npc:molly",
		"route": ["brassmoor", "kettle"], "leg": 4800, "dwell": 900, "phase": 0,
		"slots": ["electrical", "cargo", "helm", "engine"], "fare": 30, "rate": 1.0, "grade": 1},
	"tern": {"name": "Grey Tern", "hull": "courier", "owner": "npc:okafor",
		"route": ["kettle", "brassmoor"], "leg": 2880, "dwell": 600, "phase": 500,
		"slots": ["electrical", "helm"], "fare": 24, "rate": 1.2, "grade": 3},
	"bucket": {"name": "Bucket of Bolts", "hull": "tug", "owner": "npc:rasp",
		"route": ["brassmoor", "kettle"], "leg": 7200, "dwell": 1200, "phase": 1300,
		"slots": ["electrical", "cargo", "helm", "engine"], "fare": 38, "rate": 1.0, "grade": 1},
	"lantern": {"name": "Lantern", "hull": "hauler", "owner": "npc:vey",
		"route": ["kettle", "brassmoor"], "leg": 6000, "dwell": 900, "phase": 2100,
		"slots": ["electrical", "cargo", "helm", "engine"], "fare": 38, "rate": 1.1, "grade": 2},
	"wick": {"name": "Slow Wick", "hull": "barge", "owner": "npc:hollis",
		"route": ["brassmoor", "kettle"], "leg": 9600, "dwell": 1200, "phase": 3000,
		"slots": ["electrical", "cargo", "cargo", "engine"], "fare": 40, "rate": 0.9, "grade": 1},
	"dart": {"name": "Paper Dart", "hull": "skiff", "owner": "npc:imre",
		"route": ["kettle", "brassmoor"], "leg": 2400, "dwell": 900, "phase": 800,
		"slots": ["electrical", "helm"], "fare": 25, "rate": 1.3, "grade": 4},
	"magpie": {"name": "Magpie", "hull": "salvager", "owner": "npc:quill",
		"route": ["brassmoor", "kettle"], "leg": 10800, "dwell": 900, "phase": 400,
		"slots": ["electrical", "cargo", "engine"], "fare": 56, "rate": 1.05, "grade": 1},
	"hearth": {"name": "Hearthstone", "hull": "liner", "owner": "npc:adaeze",
		"route": ["kettle", "brassmoor"], "leg": 14400, "dwell": 1500, "phase": 1700,
		"slots": ["electrical", "electrical", "helm", "engine"], "fare": 105, "rate": 1.15, "grade": 2},
	"thimble": {"name": "Thimble", "hull": "shuttle", "owner": "npc:bo",
		"route": ["brassmoor", "kettle"], "leg": 3600, "dwell": 600, "phase": 2500,
		"slots": ["electrical", "helm"], "fare": 23, "rate": 1.0, "grade": 1},
	"auger": {"name": "Long Auger", "hull": "miner", "owner": "npc:sev",
		"route": ["kettle", "brassmoor"], "leg": 16800, "dwell": 1200, "phase": 3300,
		"slots": ["electrical", "cargo", "cargo", "engine"], "fare": 77, "rate": 1.25, "grade": 6},
}

## Stations a hand can work. Electrical (Shunt), Engine (Burn) and Helm (Sweep) have puzzles.
const STATION_INFO := {
	"electrical": {"blurb": "Keep the ship's power up: push modules into the panel and match four alike to light the sockets."},
	"cargo": {"blurb": "Stow the hold so nothing shifts in flight. Coming soon."},
	"helm": {"blurb": "Plot a course through the drift: read the scanner's sweeps, mark the contacts, lock them in before the next sweep."},
	"engine": {"blurb": "Keep the drive lit: turn the conduit ahead of the burn, fill the gauge, then run it out the exhaust port."},
}

const NPC_HANDS := ["Oda", "Pip", "Marlow", "Jun", "Tess", "Bram", "Nell", "Kit", "Sola", "Dex",
	"Rue", "Hob", "Ivy", "Lark", "Moss", "Wren", "Abel", "Cora", "Finn", "Gus"]

const TUG_PRICE := 7500

## Runtime timetable state, set by the authority (GameService today, the
## server later). Ships nobody has worked on run the closed-form robot
## timetable. Per ship: {av, as: the voyage the timetable is anchored at and
## its dwell start; ev: {voyage: [shift events]}; done: {voyage: times} for
## worked voyages already folded into the anchor}.
static var fleet := {}

static func half(sh: Dictionary) -> int:
	return int(sh.leg) + int(sh.dwell)

static func cycle(ship: Dictionary) -> int:
	return half(ship) * 2

static func events_for(id: String, voyage: int) -> Array:
	return fleet.get(id, {}).get("ev", {}).get(str(voyage), [])

static func _ev_keys(id: String, from_v: int) -> Array:
	var out := []
	for k in fleet.get(id, {}).get("ev", {}):
		if int(k) >= from_v:
			out.append(int(k))
	out.sort()
	return out

## The anchor: [voyage, dwell_start]. Without runtime state, voyage 0.
static func _anchor(id: String) -> Array:
	var rt: Dictionary = fleet.get(id, {})
	if rt.has("av"):
		return [int(rt.av), int(rt["as"])]
	return [0, EPOCH - int(SHIPS[id].phase)]

## Seconds a voyage's leg takes, given its shift events.
static func leg_secs(id: String, voyage: int, depart: int) -> int:
	var sh: Dictionary = SHIPS[id]
	var ev := events_for(id, voyage)
	if ev.is_empty():
		return int(sh.leg)
	return ShipStats.leg_time(sh, ev, depart, float(sh.leg))

## Dwell start of voyage v, walking forward from the anchor (only worked
## voyages need solving; robot stretches are jumped in one step).
static func _dwell_start(id: String, v: int) -> int:
	var sh: Dictionary = SHIPS[id]
	var an := _anchor(id)
	var u: int = an[0]
	var s: int = an[1]
	if v <= u:
		return s - (u - v) * half(sh)
	for k in _ev_keys(id, u):
		if k >= v:
			break
		s += (k - u) * half(sh)
		var dep: int = s + int(sh.dwell)
		s = dep + leg_secs(id, k, dep)
		u = k + 1
	return s + (v - u) * half(sh)

## The departure/arrival times of a given voyage index (arrive is the
## estimate with no more work done).
static func voyage_times(id: String, voyage: int) -> Dictionary:
	var sh: Dictionary = SHIPS[id]
	var done: Dictionary = fleet.get(id, {}).get("done", {})
	var out := {}
	if done.has(str(voyage)):
		out = done[str(voyage)].duplicate()
	else:
		var ds := _dwell_start(id, voyage)
		var depart := ds + int(sh.dwell)
		out = {"dwell_start": ds, "depart": depart, "arrive": depart + leg_secs(id, voyage, depart)}
	out.from = sh.route[posmod(voyage, 2)]
	out.to = sh.route[posmod(voyage + 1, 2)]
	return out

## Which voyage a ship is on (docked for, or flying) at galaxy time t.
static func voyage_at(id: String, t: int) -> int:
	var sh: Dictionary = SHIPS[id]
	var hf := half(sh)
	var an := _anchor(id)
	var u: int = an[0]
	var s: int = an[1]
	if t < s:
		return u + floori(float(t - s) / hf)
	for k in _ev_keys(id, u):
		var n := floori(float(t - s) / hf)
		if u + n < k:
			return u + n
		s += (k - u) * hf
		u = k
		var dep: int = s + int(sh.dwell)
		var end: int = dep + leg_secs(id, k, dep)
		if t < end:
			return k
		s = end
		u = k + 1
	return u + floori(float(t - s) / hf)

## Where a ship is at galaxy time t:
## {state: "docked"|"transit", at, from, to, voyage, depart, arrive, progress,
## speed (x1 = robots)}. voyage counts up forever.
static func ship_at(id: String, t: int) -> Dictionary:
	var sh: Dictionary = SHIPS[id]
	var v := voyage_at(id, t)
	var vt := voyage_times(id, v)
	var ev := events_for(id, v)
	var spd := ShipStats.speed(sh, ev, int(vt.depart), t) if not ev.is_empty() else 1.0
	if t < vt.depart:
		return {"state": "docked", "at": vt.from, "from": vt.from, "to": vt.to, "voyage": v,
			"depart": vt.depart, "arrive": vt.arrive, "progress": 0.0, "speed": spd}
	var prog := ShipStats.covered_by(sh, ev, int(vt.depart), t) / float(sh.leg) if not ev.is_empty() \
		else float(t - vt.depart) / float(sh.leg)
	return {"state": "transit", "at": "", "from": vt.from, "to": vt.to, "voyage": v,
		"depart": vt.depart, "arrive": vt.arrive, "progress": clampf(prog, 0.0, 1.0), "speed": spd}

## Share of a voyage's distance covered by time t (0 before departure).
static func progress_at(id: String, voyage: int, t: int) -> float:
	var sh: Dictionary = SHIPS[id]
	var vt := voyage_times(id, voyage)
	if t <= vt.depart:
		return 0.0
	if t >= vt.arrive:
		return 1.0
	return clampf(ShipStats.covered_by(sh, events_for(id, voyage), int(vt.depart), t) / float(sh.leg), 0.0, 1.0)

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
## Ships are crewed by robots, not people, so nobody stands about for them;
## hands between berths loaf in the social venue, dockers work the Docks
## ("ships"), traders fill the exchange ("trade").
## Deterministic per 15-minute window, so every client sees the same crowd.
## [{name, venue, ship ("" if none), seed (for their look)}]
static func crowd(port: String, t: int) -> Array:
	var out := []
	var used := {}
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
