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

## Ports, with their place on the map (map units; Brassmoor is the origin,
## map -y is sunward). docs/economy/README.md, "The map".
const PORTS := {
	"brassmoor": {"name": "Brassmoor", "kind": "HUB", "at": Vector2(0, 0),
		"blurb": "A busy ring port. Everyone passes through Brassmoor sooner or later."},
	"kettle": {"name": "Kettle Reach", "kind": "FRONTIER", "at": Vector2(10, 0),
		"blurb": "A warm refinery town among the ice collectors at the belt's edge. Fuel comes from here."},
	"sunstead": {"name": "Sunstead", "kind": "FARM", "at": Vector2(5, -6),
		"blurb": "Long glasshouses turning slowly under an artificial summer. Crops and rations come from here."},
	"cinder": {"name": "Cinder Cut", "kind": "MINE", "at": Vector2(5, 6),
		"blurb": "A mining settlement in the hollow end of an asteroid. Ore comes from here."},
	# The Orchard, beyond Brassmoor, and the Sound, beyond Kettle Reach (15 Dec
	# 2026, ten ports: docs/map10/README.md)
	"milkglass": {"name": "Milkglass", "kind": "MOON", "at": Vector2(-7, -7), "region": "orchard",
		"blurb": "A salt-cutters' town on the frozen sea of a small moon. Fuel comes from the ice under the salt."},
	"bramblewick": {"name": "Bramblewick", "kind": "GROVE", "at": Vector2(-9, 5), "region": "orchard",
		"blurb": "A living tree grown in the vacuum, with people living between its roots. Crops come from here."},
	"lastpost": {"name": "Last Post", "kind": "LINER", "at": Vector2(-17, -1), "region": "orchard",
		"blurb": "A colony liner, retired and moored for good, her ballroom still polished. Rations come from her kitchens."},
	"bellweather": {"name": "Bellweather", "kind": "SKY", "at": Vector2(17, -7), "region": "sound",
		"blurb": "A town that floats in a gas giant's upper air, above the thunderheads. Fuel comes from the clouds."},
	"stitch": {"name": "Stitch", "kind": "YARD", "at": Vector2(19, 5), "region": "sound",
		"blurb": "A shipyard woven from tensioned cables, unfinished hulls hanging in the web. Parts are made here."},
	"undertow": {"name": "Undertow", "kind": "DEEP", "at": Vector2(27, 1), "region": "sound",
		"blurb": "A town on the sea floor of an ocean world, reached through a flooded lock. Rations come from its kelp and fish."},
}

## The map's regions, for the chart (faint names in the space between ports).
const REGIONS := {
	"orchard": {"name": "THE ORCHARD", "at": Vector2(-12, -1)},
	"sound": {"name": "THE SOUND", "at": Vector2(22, -1)},
}

## The lanes. The middle five: no Sunstead to Cinder Cut lane, so rations for
## the miners go through a crossroads. Then a four-sided circuit at each end
## of the trunk (15 Dec 2026).
const LANES := [["brassmoor", "kettle"], ["brassmoor", "sunstead"], ["brassmoor", "cinder"],
	["kettle", "sunstead"], ["kettle", "cinder"],
	["brassmoor", "milkglass"], ["milkglass", "lastpost"], ["lastpost", "bramblewick"], ["bramblewick", "brassmoor"],
	["kettle", "bellweather"], ["bellweather", "undertow"], ["undertow", "stitch"], ["stitch", "kettle"]]

## Fields: mining grounds, not ports (docs/mining/README.md). No warehouse,
## no venues, nobody goes ashore. A field is a place of its own on the chart
## (Tim, 17 Dec 2026: "we're not mining at an outpost, we have to go
## somewhere"), joined by spur lanes to the ports nearby ("lanes"); a ship
## that can mine sets her course there like any port, mines, and sells her
## ore at whatever port she likes. Spurs are dead ends: no course passes
## through a field. "rich" multiplies how fast ore comes out of it, "risk"
## is kept for later (risky fields to reach or to mine; 0 today).
const FIELDS := {
	"scree": {"name": "The Scree", "kind": "FIELD", "at": Vector2(5, 8.5), "lanes": ["cinder"], "rich": 1.0, "risk": 0,
		"blurb": "A drift of broken rock in the Ember Veil's shadow, a short run out from Cinder Cut. Ore comes from here."},
	"shingle": {"name": "The Shingle", "kind": "FIELD", "at": Vector2(23, 6.5), "lanes": ["stitch", "undertow"], "rich": 1.0, "risk": 0,
		"blurb": "Pebbles of iron and slag strung out below the Sound, worn smooth by old tides of dust. The Sound's only ore."},
}

static func is_field(id: String) -> bool:
	return FIELDS.has(id)

## The ports a field's spur lanes reach.
static func spurs(field: String) -> Array:
	return Array(FIELDS[field].lanes) if FIELDS.has(field) else []

## Fields one spur lane from a port.
static func fields_off(port: String) -> Array:
	return FIELDS.keys().filter(func(f): return port in FIELDS[f].lanes)

## The nearest port to a field (where a hand who leaves a ship there lands).
static func field_port(field: String) -> String:
	var best := ""
	for p in spurs(field):
		if best == "" or lane_length(field, p) < lane_length(field, best):
			best = p
	return best

static func port_at(port: String) -> Vector2:
	if FIELDS.has(port):
		return FIELDS[port].at
	return PORTS[port].at if PORTS.has(port) else Vector2.ZERO

## A lane's length in map units (crossing times scale with it).
static func lane_length(a: String, b: String) -> float:
	return port_at(a).distance_to(port_at(b))

static func has_lane(a: String, b: String) -> bool:
	return [a, b] in LANES or [b, a] in LANES or b in spurs(a) or a in spurs(b)

## Express runs (Tim, 15 Dec 2026: "ships can do multi-hop traversal without
## docking at every thing along the way"). A ship's route has two ends, where
## she docks, and an optional "via": the ports she passes on the way, in order
## from route[0] to route[1], without docking or trading. Every step of the
## path is a real lane. Her leg is the whole path; her freight goes end to end.

## The ports a ship's path visits, from route[0] to route[1], vias included.
static func route_path(id: String) -> Array:
	var sh: Dictionary = SHIPS[id]
	return [sh.route[0]] + Array(sh.get("via", [])) + [sh.route[1]]

## The path of voyage v, in the direction she flies it.
static func voyage_path(id: String, v: int) -> Array:
	var old: Dictionary = fleet.get(id, {}).get("done", {}).get(str(v), {})
	if old.has("path"):
		return Array(old.path).duplicate()    # before her captain changed course
	if old.has("from"):
		return [old.from, old.to]
	var p := route_path(id)
	if posmod(v, 2) == 1:
		p.reverse()
	return p

## A path's length in map units: the sum of its lanes.
static func path_length(path: Array) -> float:
	var n := 0.0
	for i in path.size() - 1:
		n += lane_length(path[i], path[i + 1])
	return n

## A ship's whole run, end to end, in map units (crossing time scales with it).
static func route_length(id: String) -> float:
	return path_length(route_path(id))

## Where on a path she is, 0..1 of its length: {at (map position), heading
## (unit vector along the lane she's on), lane (index of that lane), next
## (the port at the end of it)}.
static func path_point(path: Array, progress: float) -> Dictionary:
	var total := path_length(path)
	var want := clampf(progress, 0.0, 1.0) * total
	for i in path.size() - 1:
		var a := port_at(path[i])
		var b := port_at(path[i + 1])
		var l := a.distance_to(b)
		if want <= l or i == path.size() - 2:
			var f := clampf(want / maxf(l, 0.0001), 0.0, 1.0)
			return {"at": a.lerp(b, f), "heading": (b - a).normalized(), "lane": i, "next": path[i + 1]}
		want -= l
	var p0 := port_at(path[0])
	return {"at": p0, "heading": Vector2.RIGHT, "lane": 0, "next": path[-1]}

## The share of a path's length at which it passes each port: [[port, f]],
## ends included (0 and 1).
static func path_marks(path: Array) -> Array:
	var total := maxf(path_length(path), 0.0001)
	var out := [[path[0], 0.0]]
	var run := 0.0
	for i in path.size() - 1:
		run += lane_length(path[i], path[i + 1])
		out.append([path[i + 1], run / total])
	return out

## Where a ship is on the map at galaxy time t (at her dock, or along her path).
static func map_pos(id: String, t: int) -> Vector2:
	var w := ship_at(id, t)
	if w.state == "docked":
		return port_at(w.at)
	return path_point(voyage_path(id, int(w.voyage)), float(w.progress)).at

## The shortest way between two places over the lanes (Dijkstra; ten ports),
## as a list of ports, both ends included; [] if none. A field is only ever
## an end: the way runs through one of its spurs, never through it.
static func shortest_path(a: String, b: String) -> Array:
	if not is_field(a) and not is_field(b):
		return _port_path(a, b)
	var best := []
	for pa in (spurs(a) if is_field(a) else [a]):
		for pb in (spurs(b) if is_field(b) else [b]):
			var mid := [pa] if pa == pb else _port_path(pa, pb)
			if mid.is_empty():
				continue
			var p := ([a] if is_field(a) else []) + mid + ([b] if is_field(b) else [])
			if best.is_empty() or path_length(p) < path_length(best):
				best = p
	return best

static func _port_path(a: String, b: String) -> Array:
	var dist := {a: 0.0}
	var prev := {}
	var todo := [a]
	var done := {}
	while not todo.is_empty():
		var best := 0
		for i in todo.size():
			if float(dist[todo[i]]) < float(dist[todo[best]]):
				best = i
		var u: String = todo[best]
		todo.remove_at(best)
		if done.has(u):
			continue
		done[u] = true
		if u == b:
			break
		for n in neighbours(u):
			var d := float(dist[u]) + lane_length(u, n)
			if not dist.has(n) or d < float(dist[n]):
				dist[n] = d
				prev[n] = u
				todo.append(n)
	if not dist.has(b):
		return []
	var out := [b]
	while out[0] != a:
		out.push_front(prev[out[0]])
	return out

## Ports one lane away.
static func neighbours(port: String) -> Array:
	var out := []
	for l in LANES:
		if l[0] == port:
			out.append(l[1])
		elif l[1] == port:
			out.append(l[0])
	return out

const STATIONS := {
	"electrical": {"name": "Electrical", "puzzle": "shunt", "open": true, "screen": "electrical"},
	"cargo": {"name": "Cargo", "puzzle": "hoist", "open": true, "screen": "cargo", "docked_only": true, "everyone": true},
	"helm": {"name": "Helm", "puzzle": "sweep", "open": true, "screen": "helm"},
	"engine": {"name": "Engine", "puzzle": "burn", "open": true, "screen": "engine"},
	"mining": {"name": "Mining", "puzzle": "hew", "open": true, "screen": "mining", "field_only": true},
}

## Ships run a two-port route: dwell at A, fly to B, dwell, fly back.
## leg is the crossing in seconds with only her robots working (x1); hands
## make her faster (ShipStats). A hull's pace is seconds per map unit, so
## leg is about pace x the lane's length (test_economy checks it). Robots fly
## at half the pace they did before 15 Dec 2026 (Tim: slower unworked ships,
## a higher cap for worked ones); the miners kept theirs, for their 20/20/60
## round. dwell is in seconds; phase offsets the timetable. fare is the berth
## pay for a whole leg (paid by the share of the distance you were aboard
## for, so a fast ship never pays less). pay is what her owner gives a rested
## hand for a good grade 1 shift, in credits (Tim, 15 Dec: "world ships pay 20
## plus or minus 6": 14 to 26 with her model's bonus; a tired hand gets half).
## grade is the Electrical grade a ship asks of a hand who joins underway (at
## any station). slots are seats: one hand per seat, and the ship's robot
## works any seat no hand holds. Every ship has at least one seat at every
## flight station (Tim, 14 Dec), and a crew of four or more; specialised hulls
## that lack one will be rare exceptions. There's no Cargo seat: in port
## everyone aboard can load at once (Tim, 15 Dec). New seats go on the end, so
## seat numbers in saves hold.
## Two ships per lane, a quick hull paired with a slow one (14 Dec 2026), and
## since 14 Dec (later) one of each Foundry model per lane: a quick Courser
## (small hold) and a slower Dray (light freighter), so every ship carries
## freight. "hull" is her model (ShipInfo.MODELS).
##
## These are the world's own ships. They run the same code as a player's
## (Tim, 16 Dec 2026: bot ships are idle ships whose owners are NPCs), with
## two settings a player's ship doesn't have (_world_ships): on_time, she
## keeps her timetable whether a run pays or not, and backed, the world makes
## good her losses.
const WORLD_SHIPS := {
	# the trunk, Brassmoor - Kettle Reach (10 units)
	"molly": {"name": "Molly's Folly", "hull": "courser", "owner": "npc:molly", "pace": 960,
		"route": ["brassmoor", "kettle"], "leg": 9600, "dwell": 900, "phase": 0,
		"slots": ["electrical", "helm", "engine", "helm"], "fare": 15, "pay": 17, "grade": 1},
	"hearth": {"name": "Hearthstone", "hull": "dray", "owner": "npc:adaeze", "pace": 2880,
		"route": ["kettle", "brassmoor"], "leg": 28800, "dwell": 1500, "phase": 1700,
		"slots": ["electrical", "electrical", "helm", "engine"], "fare": 53, "pay": 21, "grade": 2},
	# Brassmoor - Sunstead (7.8 units)
	"thimble": {"name": "Thimble", "hull": "courser", "owner": "npc:bo", "pace": 720,
		"route": ["brassmoor", "sunstead"], "leg": 5640, "dwell": 600, "phase": 2500,
		"slots": ["electrical", "helm", "engine", "helm"], "fare": 10, "pay": 18, "grade": 1},
	"magpie": {"name": "Magpie", "hull": "dray", "owner": "npc:quill", "pace": 2160,
		"route": ["sunstead", "brassmoor"], "leg": 16920, "dwell": 900, "phase": 400,
		"slots": ["electrical", "engine", "helm", "engine"], "fare": 22, "pay": 20, "grade": 1},
	# Brassmoor - Cinder Cut (7.8 units)
	"dart": {"name": "Paper Dart", "hull": "courser", "owner": "npc:imre", "pace": 480,
		"route": ["cinder", "brassmoor"], "leg": 3720, "dwell": 900, "phase": 800,
		"slots": ["electrical", "helm", "engine", "helm"], "fare": 10, "pay": 21, "grade": 4},
	"auger": {"name": "Long Auger", "hull": "dray", "owner": "npc:sev", "pace": 3360,
		"route": ["brassmoor", "cinder"], "leg": 26280, "dwell": 1200, "phase": 3300,
		"slots": ["electrical", "engine", "helm", "engine"], "fare": 30, "pay": 22, "grade": 6},
	# Kettle Reach - Sunstead (7.8 units)
	"tern": {"name": "Grey Tern", "hull": "courser", "owner": "npc:okafor", "pace": 576,
		"route": ["kettle", "sunstead"], "leg": 4560, "dwell": 600, "phase": 500,
		"slots": ["electrical", "helm", "engine", "helm"], "fare": 10, "pay": 20, "grade": 3},
	"wick": {"name": "Slow Wick", "hull": "dray", "owner": "npc:hollis", "pace": 1920,
		"route": ["sunstead", "kettle"], "leg": 15000, "dwell": 1200, "phase": 3000,
		"slots": ["electrical", "engine", "helm", "engine"], "fare": 16, "pay": 14, "grade": 1},
	# Kettle Reach - Cinder Cut (7.8 units)
	"lantern": {"name": "Lantern", "hull": "courser", "owner": "npc:vey", "pace": 1200,
		"route": ["kettle", "cinder"], "leg": 9360, "dwell": 900, "phase": 2100,
		"slots": ["electrical", "helm", "engine", "helm"], "fare": 15, "pay": 19, "grade": 2},
	"bucket": {"name": "Bucket of Bolts", "hull": "dray", "owner": "npc:rasp", "pace": 1440,
		"route": ["cinder", "kettle"], "leg": 11280, "dwell": 1200, "phase": 1300,
		"slots": ["electrical", "helm", "engine", "engine"], "fare": 15, "pay": 16, "grade": 1},
	# The Orchard (15 Dec 2026): one local per lane, quick and slow in turn
	# Brassmoor - Milkglass (9.9 units)
	"saltlick": {"name": "Saltlick", "hull": "dray", "owner": "npc:greaves", "pace": 1920,
		"route": ["brassmoor", "milkglass"], "leg": 19000, "dwell": 1200, "phase": 700,
		"slots": ["electrical", "helm", "engine", "engine"], "fare": 32, "pay": 19, "grade": 2},
	# Milkglass - Last Post (11.7 units)
	"whistle": {"name": "Pennywhistle", "hull": "courser", "owner": "npc:tamsin", "pace": 840,
		"route": ["milkglass", "lastpost"], "leg": 9800, "dwell": 600, "phase": 1900,
		"slots": ["electrical", "helm", "engine", "helm"], "fare": 17, "pay": 19, "grade": 2},
	# Last Post - Bramblewick (10 units)
	"dowager": {"name": "Dowager", "hull": "dray", "owner": "npc:pell", "pace": 2400,
		"route": ["lastpost", "bramblewick"], "leg": 24000, "dwell": 1500, "phase": 2600,
		"slots": ["electrical", "engine", "helm", "engine"], "fare": 40, "pay": 17, "grade": 1},
	# Bramblewick - Brassmoor (10.3 units)
	"acorn": {"name": "Acorn", "hull": "courser", "owner": "npc:juniper", "pace": 600,
		"route": ["bramblewick", "brassmoor"], "leg": 6180, "dwell": 600, "phase": 1100,
		"slots": ["electrical", "helm", "engine", "helm"], "fare": 11, "pay": 20, "grade": 3},
	# The Sound: Kettle Reach - Bellweather (9.9 units)
	"skylark": {"name": "Skylark", "hull": "courser", "owner": "npc:marisol", "pace": 720,
		"route": ["kettle", "bellweather"], "leg": 7120, "dwell": 600, "phase": 300,
		"slots": ["electrical", "helm", "engine", "helm"], "fare": 12, "pay": 18, "grade": 2},
	# Bellweather - Undertow (12.8 units)
	"plumb": {"name": "Plumb Bob", "hull": "dray", "owner": "npc:dunmore", "pace": 2160,
		"route": ["bellweather", "undertow"], "leg": 27660, "dwell": 1200, "phase": 3600,
		"slots": ["electrical", "helm", "engine", "engine"], "fare": 46, "pay": 22, "grade": 4},
	# Undertow - Stitch (8.9 units)
	"barnacle": {"name": "Barnacle", "hull": "dray", "owner": "npc:greaves", "pace": 1680,
		"route": ["undertow", "stitch"], "leg": 15020, "dwell": 1200, "phase": 2200,
		"slots": ["electrical", "engine", "helm", "engine"], "fare": 25, "pay": 17, "grade": 1},
	# Stitch - Kettle Reach (10.3 units)
	"bobbin": {"name": "Bobbin", "hull": "courser", "owner": "npc:yara", "pace": 960,
		"route": ["stitch", "kettle"], "leg": 9880, "dwell": 900, "phase": 1500,
		"slots": ["electrical", "helm", "engine", "helm"], "fare": 17, "pay": 20, "grade": 3},
	# Expresses: dock at the ends, pass the rest (World "via")
	# Last Post - Kettle Reach via Milkglass and Brassmoor (31.6 units)
	"nightmail": {"name": "Night Mail", "hull": "courser", "owner": "npc:pell", "pace": 720,
		"route": ["lastpost", "kettle"], "via": ["milkglass", "brassmoor"], "leg": 22720, "dwell": 900, "phase": 4000,
		"slots": ["electrical", "helm", "helm", "engine"], "fare": 38, "pay": 21, "grade": 4},
	# Brassmoor - Undertow via Kettle Reach and Bellweather (32.7 units)
	"ribbon": {"name": "Blue Ribbon", "hull": "courser", "owner": "npc:marisol", "pace": 660,
		"route": ["brassmoor", "undertow"], "via": ["kettle", "bellweather"], "leg": 21580, "dwell": 900, "phase": 2400,
		"slots": ["electrical", "helm", "helm", "engine"], "fare": 36, "pay": 21, "grade": 5},
	# the ore run: Cinder Cut - Stitch via Kettle Reach (18.1 units)
	"buttonhook": {"name": "Buttonhook", "hull": "dray", "owner": "npc:yara", "pace": 1440,
		"route": ["cinder", "stitch"], "via": ["kettle"], "leg": 26080, "dwell": 1500, "phase": 600,
		"slots": ["electrical", "engine", "helm", "engine"], "fare": 44, "pay": 20, "grade": 2},
	# Miners: Cinder Cut - the Scree (2.5 units). docs/mining/README.md (Tim, 14 Dec 2026: a
	# trip is 20% loading, 20% transit, 60% mining). dwell is loading at Cinder Cut, mine the
	# time on the field; hold is crates of ore she brings home. Three hours apart.
	"ember": {"name": "Little Ember", "hull": "cob", "owner": "npc:sev", "pace": 864,
		"route": ["cinder", "scree"], "leg": 2160, "dwell": 4320, "mine": 12960, "hold": 10, "phase": 0,
		"slots": ["electrical", "mining", "helm", "engine", "mining"], "fare": 6, "pay": 18, "grade": 1},
	"moth": {"name": "Moth", "hull": "cob", "owner": "npc:rasp", "pace": 864,
		"route": ["cinder", "scree"], "leg": 2160, "dwell": 4320, "mine": 12960, "hold": 10, "phase": 10800,
		"slots": ["electrical", "mining", "helm", "engine", "mining"], "fare": 6, "pay": 15, "grade": 1},
}

## Every ship there is: the world's, then the ones hands own.
static var SHIPS := _world_ships()

static func _world_ships() -> Dictionary:
	var out := {}
	for id in WORLD_SHIPS:
		var sh: Dictionary = WORLD_SHIPS[id].duplicate(true)
		sh.on_time = true
		sh.backed = true
		out[id] = sh
	return out

## Put hands' ships on the register, beside the world's. The records are the
## authority's own, shared, not copied (her captain may change her lane).
static func commission(ships: Dictionary) -> void:
	SHIPS = _world_ships()
	for id in ships:
		var sh: Dictionary = ships[id]
		for k in ["leg", "dwell", "phase", "pace", "fare", "pay", "grade", "born"]:
			sh[k] = int(sh.get(k, 0))    # a save's numbers come back as floats
		for k in ["mine", "hold"]:
			if sh.has(k):
				sh[k] = int(sh[k])
		SHIPS[id] = sh

## A second-hand Dray for a hand, docked at `port` from t with her first lane
## to `to`. Her timetable starts at voyage 0, in `fleet`.
static func new_dray(ship_name: String, owner: String, owner_name: String, port: String, to: String, t: int) -> Dictionary:
	return new_ship("dray", ship_name, owner, owner_name, port, to, t)

## The hulls the yard sells second-hand, and their price (Tim, 17 Dec 2026:
## mining in captained and idle play; the Cob is the ore tender).
const YARD := {"dray": TUG_PRICE, "cob": TUG_PRICE}

## A hand's Cob mines at her robots' pace: seconds to fill her hold on a
## field of richness 1 with nobody working her (the world's own miners are
## quicker, for their 20/20/60 round): 12 h (Tim, 17 Dec: 36 h too long). Her
## cutters wear parts by the crate (economy.json cut_wear), which keeps an idle
## Cob earning about what an idle Dray does (idle modes about level; economy_sim cobs=).
const COB_MINE := 43200

## A second-hand ship of a yard hull for a hand.
static func new_ship(hull: String, ship_name: String, owner: String, owner_name: String, port: String, to: String, t: int) -> Dictionary:
	var sh := {"name": ship_name, "hull": hull, "owner": owner, "owner_name": owner_name, "pace": 2160,
		"home": port, "route": [port, to], "leg": roundi(2160 * lane_length(port, to)), "dwell": 1200, "phase": 0, "born": t,
		"slots": ["electrical", "engine", "helm", "engine"], "fare": 0, "pay": 20, "grade": 1}
	if hull == "cob":
		sh.slots = ["electrical", "mining", "helm", "engine", "mining"]
		sh.mine = COB_MINE
		sh.hold = roundi(int(ShipInfo.MODELS.cob.manifest) * (1.0 - float(ShipInfo.MODELS.cob.unload)))
	return sh

## Does her captain decide when she sails? (Not on the world's ships.)
static func captained(id: String) -> bool:
	return not SHIPS[id].get("on_time", false)

## Is this work a ship has for a hand? A flight station needs a seat; Cargo is
## everyone's in port, on any ship with crates to move.
static func has_work(id: String, station: String) -> bool:
	if not SHIPS.has(id):
		return false
	if STATIONS.get(station, {}).get("everyone", false):
		return manifest_size(id) > 0
	return station in SHIPS[id].slots

const NPC_HANDS := ["Oda", "Pip", "Marlow", "Jun", "Tess", "Bram", "Nell", "Kit", "Sola", "Dex",
	"Rue", "Hob", "Ivy", "Lark", "Moss", "Wren", "Abel", "Cora", "Finn", "Gus"]

const TUG_PRICE := 7500

## Runtime timetable state, set by the authority (GameService today, the
## server later). Ships nobody has worked on run the closed-form robot
## timetable. Per ship: {av, as: the voyage the timetable is anchored at and
## its dwell start; carry: {"station:seat": boost} left over from the voyage
## before it; ev: {voyage: [shift events]}; done: {voyage: times} for worked
## voyages already folded into the anchor (from and to as well, if she has
## changed lanes since); wait: {voyage: seconds her captain has held her in
## port before loading}; aboard: {voyage: 1} while a hired hand is signed on;
## load: {voyage: {n, good}}, crates to move before she casts off when her
## owner captains her (the hull's whole manifest otherwise); pend: {n, of,
## good, t}, crates waiting to be moved while she lies in port}.
static var fleet := {}

## The robot-pace dwell before voyage v: at a port, her turnaround (dwell);
## at a field, her mining time (mine). Voyage v starts at route[v % 2].
static func dwell_of(sh: Dictionary, v: int) -> int:
	var at: String = sh.route[posmod(v, 2)]
	return roundi(float(sh.mine) / float(FIELDS[at].get("rich", 1.0))) if is_field(at) else int(sh.dwell)

## Seconds of voyage v at robot pace: its dwell, then its leg.
static func half(sh: Dictionary, v := 0) -> int:
	return int(sh.leg) + dwell_of(sh, v)

static func cycle(ship: Dictionary) -> int:
	return half(ship, 0) + half(ship, 1)

## Robot-pace seconds from the start of voyage u to the start of voyage v
## (negative if v is before u).
static func _span(sh: Dictionary, u: int, v: int) -> int:
	if v < u:
		return -_span(sh, v, u)
	var n := v - u
	var out := (n / 2) * cycle(sh)
	if n % 2 == 1:
		out += half(sh, u)
	return out

## Walk robot voyages from voyage u starting at s to the one under way at t:
## [voyage, its start].
static func _robot_at(sh: Dictionary, u: int, s: int, t: int) -> Array:
	var cy := cycle(sh)
	var c := floori(float(t - s) / cy)
	var v := u + 2 * c
	var st := s + c * cy
	if t >= st + half(sh, v):
		st += half(sh, v)
		v += 1
	return [v, st]

## What's working her on a voyage: the boosts she carried in from the one
## before (Tim, 15 Dec 2026: leftover boost isn't lost when she docks), as
## events at its start, then its own shifts.
static func events_for(id: String, voyage: int) -> Array:
	for c in chain(id):
		if int(c.v) == voyage:
			return c.ev
	return []

## The anchor: [voyage, dwell_start]. Without runtime state, voyage 0.
static func _anchor(id: String) -> Array:
	var rt: Dictionary = fleet.get(id, {})
	if rt.has("av"):
		return [int(rt.av), int(rt["as"])]
	return [0, EPOCH - int(SHIPS[id].phase)]

const CARRY_MIN := 0.005    # a leftover boost under half a percent is gone
static var _chains := {}

## Her voyages that don't run to the robots' timetable, in order from the
## anchor: those with shifts of their own and those a boost carried into.
## [{v, dwell_start, depart, arrive, ev, carry (what's left for the next)}].
## Robot voyages between them are jumped in one step. Kept until her state
## changes, since everything that asks where she is comes here.
static func chain(id: String) -> Array:
	var rt: Dictionary = fleet.get(id, {})
	if rt.is_empty() or (rt.get("ev", {}).is_empty() and rt.get("carry", {}).is_empty() and rt.get("wait", {}).is_empty() and rt.get("load", {}).is_empty() and rt.get("dig", {}).is_empty()):
		return []
	var key := hash([rt.hash(), SHIPS[id].leg])
	if _chains.has(id) and int(_chains[id][0]) == key:
		return _chains[id][1]
	var sh: Dictionary = SHIPS[id]
	var an := _anchor(id)
	var v: int = an[0]
	var s: int = an[1]
	var keys := []
	for k in rt.get("ev", {}):
		if int(k) >= v:
			keys.append(int(k))
	for part in ["wait", "load", "dig"]:
		for k in rt.get(part, {}):
			if int(k) >= v and not int(k) in keys:
				keys.append(int(k))
	keys.sort()
	var left: Dictionary = rt.get("carry", {})
	var out := []
	while not keys.is_empty() or not left.is_empty():
		if left.is_empty():
			s += _span(sh, v, keys[0])
			v = keys[0]
		var ev := []
		for k in left:
			ev.append({"t": s, "station": str(k).get_slice(":", 0), "seat": int(str(k).get_slice(":", 1)),
				"gain": float(left[k]), "carried": true})
		if not keys.is_empty() and int(keys[0]) == v:
			ev.append_array(rt.get("ev", {}).get(str(v), []))
			keys.pop_front()
		var dep := s + _dwell(id, v, s, ev)
		var arr := dep + (ShipStats.leg_time(sh, ev, dep, float(sh.leg)) if not ev.is_empty() else int(sh.leg))
		left = {}
		var lv := ShipStats.seats_at(ev, dep, arr)
		for k in lv:
			if float(lv[k]) >= CARRY_MIN:
				left[k] = lv[k]
		out.append({"v": v, "dwell_start": s, "depart": dep, "arrive": arr, "ev": ev, "carry": left})
		s = arr
		v += 1
	_chains[id] = [key, out]
	return out

## Crates to move in one turnaround (unload, then load): her hull's manifest.
static func manifest_size(id: String) -> int:
	return int(ShipInfo.model(id).manifest)

## Crates to move before she casts off on this voyage.
static func crates_due(id: String, voyage: int) -> int:
	var own: Dictionary = fleet.get(id, {}).get("load", {})
	return int(own[str(voyage)].n) if own.has(str(voyage)) else manifest_size(id)

## Is her owner captaining her? Then she lies in port till he casts off.
static func held(id: String) -> bool:
	return String(SHIPS[id].get("orders", "route")) == "hold"

## How long her owner may be away before her robot captain takes her (Tim,
## 16 Dec: idle is set up ahead and takes effect later). 0: never.
const IDLE_AFTER := 3600

## When he takes over if her owner doesn't come back first, or -1.
static func idle_at(id: String) -> int:
	var sh: Dictionary = SHIPS[id]
	if not held(id) or int(sh.get("idle_after", 0)) <= 0:
		return -1
	return int(sh.seen) + int(sh.idle_after)

## What her owner has bought or sold in port that's still to be moved: the
## robots have been at it since. {n, of, good}
static func pending(id: String, t: int) -> Dictionary:
	var p: Dictionary = fleet.get(id, {}).get("pend", {})
	if p.is_empty():
		return {"n": 0, "of": 0, "good": ""}
	var per := float(SHIPS[id].dwell) / maxi(1, manifest_size(id))
	return {"n": maxi(0, int(p.n) - floori((t - int(p.t)) / per)), "of": int(p.of), "good": p.good}

## Seconds of a voyage's dwell, given its Cargo shifts (Tim, 14 Dec 2026):
## robots work the manifest at a steady pace that takes exactly the
## timetabled dwell; every crate a hand moves comes off it, so she casts off
## sooner (as the last crate goes, at the earliest). A pure fold over the
## voyage's cargo events {t, station: "cargo", crates}. At a field the dwell
## is her mining, folded the same way over mining events {t, station:
## "mining", scoops}: robots fill her hopper across the timetabled mining
## time, and every scoop a hand cuts brings her home sooner.
##
## At a field, her captain may hold her there (waited: she lies there once
## she's full till he sends her off) or send her off before she's full
## (waited is when, from her arrival): she leaves with what she's cut.
static func _dwell(id: String, voyage: int, ds: int, ev: Array) -> int:
	var sh: Dictionary = SHIPS[id]
	var w := waited(id, voyage)
	if is_field(sh.route[posmod(voyage, 2)]):
		return w if w > 0 else int(ceil(float(_mine_walk(id, voyage, ds, -1, ev).dep))) - ds
	var m := manifest_size(id)
	var n := crates_due(id, voyage)
	return w + _fold(ds + w, int(sh.dwell) if n == m else ceili(float(sh.dwell) / maxi(1, m) * n), n, ev, "cargo", "crates")

## Seconds her captain has held her in port before loading for a voyage.
static func waited(id: String, voyage: int) -> int:
	return int(fleet.get(id, {}).get("wait", {}).get(str(voyage), 0))

## Is she in port for voyage v with nothing doing, waiting for a run that pays?
static func waiting(id: String, voyage: int, t: int) -> bool:
	var w := waited(id, voyage)
	return w > 0 and t < int(voyage_times(id, voyage).dwell_start) + w

## Fold voyages that ended by `before` into her timetable's anchor, so the
## walk from it stays short. Keeps the last dozen's times, and what boost the
## last of them left for the next. Stops at one a hand is still signed on for.
static func fold(id: String, before: int, held := Callable()) -> void:
	var rt: Dictionary = fleet.get(id, {})
	if rt.is_empty():
		return
	for c in chain(id):
		var k := str(c.v)
		if int(c.arrive) > before or rt.get("aboard", {}).has(k) or (held.is_valid() and held.call(k)):
			break
		var rec: Dictionary = {"dwell_start": c.dwell_start, "depart": c.depart, "arrive": c.arrive}
		rt.get_or_add("done", {})[k] = rec
		rt.av = int(c.v) + 1
		rt["as"] = c.arrive
		rt.carry = c.carry.duplicate()
		rt.get_or_add("ev", {}).erase(k)
		rt.get("wait", {}).erase(k)
		rt.get("load", {}).erase(k)
		rt.get("dig", {}).erase(k)
	_trim(rt)

static func _trim(rt: Dictionary) -> void:
	var dk: Array = rt.get("done", {}).keys().filter(func(k): return not rt.get("aboard", {}).has(k))
	dk.sort_custom(func(a, b): return int(a) < int(b))
	while dk.size() > 12:
		rt.done.erase(dk.pop_front())

## Her captain takes her off on another course, from voyage v (she's docked
## for it). What's behind her is written down as it was; the timetable starts
## again here. `to` may be any port: she takes the shortest chain of lanes
## there, passing the ports between without docking (Tim, 17 Dec 2026:
## multi-leg courses), the way an express does (her "via").
static func reroute(id: String, v: int, to: String) -> void:
	var sh: Dictionary = SHIPS[id]
	var rt: Dictionary = fleet[id]
	var vt := voyage_times(id, v)
	var past := {}
	for k in range(maxi(0, v - 12), v):
		var p := voyage_times(id, k)
		past[str(k)] = {"dwell_start": p.dwell_start, "depart": p.depart, "arrive": p.arrive, "from": p.from, "to": p.to,
			"path": voyage_path(id, k)}
	for k in rt.get("aboard", {}):
		if int(k) < v and not past.has(k):
			var p := voyage_times(id, int(k))
			past[k] = {"dwell_start": p.dwell_start, "depart": p.depart, "arrive": p.arrive, "from": p.from, "to": p.to,
				"path": voyage_path(id, int(k))}
	var left: Dictionary = rt.get("carry", {}) if int(rt.av) == v else {}
	for c in chain(id):
		if int(c.v) == v - 1:
			left = c.carry.duplicate()
	for key in ["ev", "wait", "load", "dig"]:
		for k in rt.get(key, {}).keys():
			if int(k) < v:
				rt[key].erase(k)
	rt.done = past
	rt.carry = left
	rt.av = v
	rt["as"] = vt.dwell_start
	var path := shortest_path(vt.from, to)
	if path.size() < 2:
		path = [vt.from, to]
	var mid := path.slice(1, -1)
	if posmod(v, 2) == 0:
		sh.route = [vt.from, to]
	else:
		sh.route = [to, vt.from]
		mid.reverse()
	if mid.is_empty():
		sh.erase("via")
	else:
		sh.via = mid
	sh.leg = roundi(float(sh.pace) * path_length(path))

static func _fold(ds: int, base: int, total: int, events: Array, station: String, key: String) -> int:
	if total <= 0:
		return base
	var per := float(base) / total
	var dep := float(ds + base)
	var ev := events.filter(func(e): return String(e.station) == station)
	ev.sort_custom(func(a, b): return int(a.t) < int(b.t))
	for e in ev:
		var t := float(e.t)
		if t >= ds and t < dep:
			dep = maxf(t, dep - float(e.get(key, 0)) * per)
	return int(ceil(dep)) - ds

## The turnaround at time t: {total, left (crates still to move), unload
## (crates in the unloading half), phase: "unload"|"load"|"done"|"away"}.
## Robots' share is worked out from the clock, hands' from their events.
## Nothing to work at a field (her hold is lashed while she mines).
static func turnaround(id: String, voyage: int, t: int) -> Dictionary:
	var m := crates_due(id, voyage)
	var full := manifest_size(id)
	var vt := voyage_times(id, voyage)
	var unload := roundi(m * float(ShipInfo.model(id).unload)) if m == full else 0
	if (m <= 0 and not waiting(id, voyage, t)) or is_field(vt.from):
		return {"total": 0, "left": 0, "unload": 0, "phase": "done"}
	if t >= int(vt.depart):
		return {"total": m, "left": 0, "unload": unload, "phase": "away"}
	if waiting(id, voyage, t):
		var p := pending(id, t)
		if int(p.n) > 0:
			return {"total": p.of, "left": p.n, "unload": 0, "phase": "load"}
		return {"total": m, "left": 0, "unload": unload, "phase": "wait"}
	var per := float(SHIPS[id].dwell) / full
	var left := clampi(int(ceil(float(int(vt.depart) - maxi(t, int(vt.dwell_start))) / per)), 0, m)
	var done := m - left
	return {"total": m, "left": left, "unload": unload, "phase": "unload" if done < unload else "load"}

# --- mining -------------------------------------------------------------------
## docs/mining/README.md. A mining ship's hopper counts scoops (Hew's marks);
## SCOOPS_PER_CRATE make a crate of ore, and her hold is `hold` crates. She
## comes home with a full hold every trip; hands bring her home sooner.
const SCOOPS_PER_CRATE := 50

static func is_miner(id: String) -> bool:
	return SHIPS.has(id) and SHIPS[id].has("mine")

## What her standing orders have her robot captain do (docs/fleet, Tim 19
## Dec 2026): "mine" (a ship that can mine: fields and ore, nothing else) or
## "trade" (cargo between ports). A Cob mines unless told to trade.
static func work(id: String) -> String:
	if not is_miner(id):
		return "trade"
	return "trade" if String(SHIPS[id].get("work", "mine")) == "trade" else "mine"

## Scoops to fill her hold (0 for ships that don't mine). On a field voyage
## of a ship her owner captains, the room her hold had when she set out
## (fleet "dig": she may carry other cargo too); else her whole hold.
static func hold_scoops(id: String, voyage := -1) -> int:
	if not is_miner(id):
		return 0
	var dig: Dictionary = fleet.get(id, {}).get("dig", {})
	if voyage >= 0 and dig.has(str(voyage)):
		return int(dig[str(voyage)])
	return int(SHIPS[id].get("hold", 0)) * SCOOPS_PER_CRATE

## Her mining at time t on a voyage that starts at a field: {total, left
## (scoops still to cut), phase: "mining"|"full" (lying there full, waiting
## for orders)|"away"|"none", mult (the Helm's multiplier on her mining at
## t), field}.
static func mining(id: String, voyage: int, t: int) -> Dictionary:
	var m := hold_scoops(id, voyage)
	var vt := voyage_times(id, voyage)
	if m <= 0 or not is_field(vt.from):
		return {"total": 0, "left": 0, "phase": "none", "mult": 1.0, "field": ""}
	var ds := int(vt.dwell_start)
	var ev := events_for(id, voyage)
	if t >= int(vt.depart):
		return {"total": m, "left": clampi(int(ceil(_mine_walk(id, voyage, ds, int(vt.depart), ev).left)), 0, m),
			"phase": "away", "mult": 1.0, "field": vt.from}
	var wk := _mine_walk(id, voyage, ds, maxi(t, ds), ev)
	var left := clampi(int(ceil(wk.left)), 0, m)
	return {"total": m, "left": left, "phase": "mining" if left > 0 else "full", "mult": float(wk.mult), "field": vt.from}

## Crates of ore she leaves a field with on voyage v: every whole crate cut
## by the time she casts off.
static func ore_cut(id: String, voyage: int) -> int:
	var mn := mining(id, voyage, int(voyage_times(id, voyage).depart))
	return (int(mn.total) - int(mn.left)) / SCOOPS_PER_CRATE

## Robot seconds to cut a scoop at a field: her own pace, over the field's
## richness.
static func scoop_secs(id: String, field: String) -> float:
	var full := int(SHIPS[id].get("hold", 0)) * SCOOPS_PER_CRATE
	return float(SHIPS[id].mine) / maxi(1, full) / float(FIELDS.get(field, {}).get("rich", 1.0))

## When she'd be full on field voyage v, with no more work done.
static func full_at(id: String, voyage: int) -> int:
	var vt := voyage_times(id, voyage)
	return int(ceil(float(_mine_walk(id, voyage, int(vt.dwell_start), -1, events_for(id, voyage)).dep)))

## Tim (15 Dec 2026): on a field the Helm steadies her over richer rock, a
## multiplier on her mining (robots' and hands'), not speed. 1 + MINE_HELM *
## her helm seats' average boost; a field Helm shift's boost ({grip: true})
## holds for the stay and doesn't count for speed (ShipStats skips it).
const MINE_HELM := 3.0

static func mine_mult(id: String, ev: Array, t: int) -> float:
	var sh: Dictionary = SHIPS[id]
	var seats := {}
	for e in ev:
		if e.get("grip", false) and int(e.t) <= t:
			var k := int(e.get("seat", 0))
			seats[k] = minf(float(ShipStats.CFG.cap), float(seats.get(k, 0.0)) + float(e.gain))
	var n: int = (sh.slots as Array).count("helm")
	if n <= 0 or seats.is_empty():
		return 1.0
	var sum := 0.0
	for k in seats:
		sum += float(seats[k])
	return 1.0 + MINE_HELM * sum / n

## Walk her stay on the field in time order: robots cut at 1/per scoops a
## second times the Helm's multiplier; a hand's shift takes its credited
## scoops off at once. until < 0: walk to the end. {left, dep, mult}.
static func _mine_walk(id: String, voyage: int, ds: int, until: int, events: Array) -> Dictionary:
	var total := hold_scoops(id, voyage)
	var per := scoop_secs(id, String(SHIPS[id].route[posmod(voyage, 2)]))
	var ev := events.filter(func(e): return String(e.station) == "mining" or e.get("grip", false))
	ev.sort_custom(func(a, b): return int(a.t) < int(b.t))
	var left := float(total)
	var cur := float(ds)
	var mult := 1.0
	var seen := []
	for e in ev:
		var et := float(e.t)
		if et < ds:
			continue
		if until >= 0 and et > until:
			break
		var need := left * per / mult
		if cur + need <= et:
			return {"left": 0.0, "dep": cur + need, "mult": mult}
		left -= (et - cur) / per * mult
		cur = et
		seen.append(e)
		if String(e.station) == "mining":
			left -= float(e.get("scoops", 0))
			if left <= 0.0:
				return {"left": 0.0, "dep": et, "mult": mult}
		else:
			mult = mine_mult(id, seen, int(et))
	if until >= 0:
		var u := float(until)
		var need2 := left * per / mult
		if cur + need2 <= u:
			return {"left": 0.0, "dep": cur + need2, "mult": mult}
		left -= (u - cur) / per * mult
		return {"left": left, "dep": u + left * per / mult, "mult": mult}
	return {"left": 0.0, "dep": cur + left * per / mult, "mult": mult}

## The departure/arrival times of a given voyage index (arrive is the
## estimate with no more work done).
static func voyage_times(id: String, voyage: int) -> Dictionary:
	var sh: Dictionary = SHIPS[id]
	var done: Dictionary = fleet.get(id, {}).get("done", {})
	var out := {}
	if done.has(str(voyage)):
		out = done[str(voyage)].duplicate()
	else:
		var an := _anchor(id)
		var v: int = an[0]
		var s: int = an[1]
		for c in chain(id):
			if int(c.v) > voyage:
				break
			if int(c.v) == voyage:
				out = {"dwell_start": c.dwell_start, "depart": c.depart, "arrive": c.arrive}
				break
			v = int(c.v) + 1
			s = int(c.arrive)
		if out.is_empty():
			s += _span(sh, v, voyage)
			var depart := s + dwell_of(sh, voyage)
			out = {"dwell_start": s, "depart": depart, "arrive": depart + int(sh.leg)}
	if not out.has("from"):
		out.from = sh.route[posmod(voyage, 2)]
		out.to = sh.route[posmod(voyage + 1, 2)]
	out.via = voyage_path(id, voyage).slice(1, -1)
	return out

## Which voyage a ship is on (docked for, or flying) at galaxy time t.
static func voyage_at(id: String, t: int) -> int:
	var sh: Dictionary = SHIPS[id]
	var an := _anchor(id)
	var u: int = an[0]
	var s: int = an[1]
	if t < s:
		var done: Dictionary = fleet.get(id, {}).get("done", {})
		for k in done:
			if t >= int(done[k].dwell_start) and t < int(done[k].arrive):
				return int(k)
		return _robot_at(sh, u, s, t)[0]
	for c in chain(id):
		if t < int(c.dwell_start):
			break
		if t < int(c.arrive):
			return int(c.v)
		u = int(c.v) + 1
		s = int(c.arrive)
	return _robot_at(sh, u, s, t)[0]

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
		return {"state": "docked", "at": vt.from, "from": vt.from, "to": vt.to, "via": vt.via, "voyage": v,
			"depart": vt.depart, "arrive": vt.arrive, "progress": 0.0, "speed": spd}
	var prog := ShipStats.covered_by(sh, ev, int(vt.depart), t) / float(sh.leg) if not ev.is_empty() \
		else float(t - vt.depart) / float(sh.leg)
	return {"state": "transit", "at": "", "from": vt.from, "to": vt.to, "via": vt.via, "voyage": v,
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
	if FIELDS.has(id):
		return FIELDS[id].name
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
			if v < 0 and captained(id):
				continue    # before she was bought
			var vt := voyage_times(id, v)
			if vt.to == port and vt.arrive <= t and vt.arrive >= since:
				out.append({"t": vt.arrive, "ship": SHIPS[id].name, "what": "Docked from %s" % port_name(vt.from),
					"text": "%s docked from %s." % [SHIPS[id].name, port_name(vt.from)]})
			if vt.from == port and vt.depart <= t and vt.depart >= since:
				out.append({"t": vt.depart, "ship": SHIPS[id].name, "what": "Cast off for %s" % port_name(vt.to),
					"text": "%s cast off for %s." % [SHIPS[id].name, port_name(vt.to)]})
	out.sort_custom(func(a, b): return a.t > b.t)
	return out

# --- sightings ---------------------------------------------------------------
## Other ships you see in passing (docs/animation.md; ship views: "normally
## you see no ships; only real ships, sampled, that overtake, are overtaken
## or come the other way"). One service for every view that looks out at
## space: NAV from aboard, and the windows of a port. A pure function of
## galaxy time, so everyone looking sees the same ship at the same moment,
## and the choice for a pair of ships is the same from either deck.

const SIGHT_WINDOW := 120          # galaxy seconds per sampling window
const SIGHT_CHANCE := 1.0          # share of real crossings shown aboard (two ships a lane: show them all)
const PORT_SIGHT_CHANCE := 0.6     # share of arrivals/departures shown at a port
const SIGHT_SECS := 10.0           # seconds a passing ship is in view (about)

## Where a ship in flight is on its lane: 0 at the route's first port, 1 at
## its second. -1 when docked.
static func lane_pos(id: String, t: int) -> float:
	var w := ship_at(id, t)
	if w.state != "transit":
		return -1.0
	var p: float = w.progress
	return p if w.from == SHIPS[id].route[0] else 1.0 - p

## The lane a ship in flight is on at t and where along it: [lane key (its
## ports in name order), 0..1 from the first of them], or [] when docked.
## An express is on each lane of her path in turn, so she meets the locals
## of the lanes she passes along (15 Dec 2026).
static func _lane_at(id: String, t: int) -> Array:
	var w := ship_at(id, t)
	if w.state != "transit":
		return []
	var path := voyage_path(id, int(w.voyage))
	var total := path_length(path)
	var want := float(w.progress) * total
	for i in path.size() - 1:
		var l := lane_length(path[i], path[i + 1])
		if want <= l or i == path.size() - 2:
			var f := clampf(want / maxf(l, 0.0001), 0.0, 1.0)
			var p0 := str(path[i])
			var p1 := str(path[i + 1])
			return ["%s-%s" % [p0, p1], f] if p0 <= p1 else ["%s-%s" % [p1, p0], 1.0 - f]
		want -= l
	return []

## Ships passing `id` around galaxy time t, as she sees them: [{ship, mid
## (galaxy time it's abeam), secs (time in view), dir (+1 it moves left to
## right across her picture, -1 right to left), facing (+1 same way as her),
## lane (-1 above her, +1 below)}]. At most one per window.
static func sightings_aboard(id: String, t: int) -> Array:
	var out := []
	if not SHIPS.has(id):
		return out
	var k0 := floori(float(t - EPOCH) / SIGHT_WINDOW)
	for k in [k0 - 1, k0]:
		var a: int = EPOCH + k * SIGHT_WINDOW
		var b: int = a + SIGHT_WINDOW
		var la := _lane_at(id, a)
		var lb := _lane_at(id, b)
		if la.is_empty() or lb.is_empty() or la[0] != lb[0]:
			continue
		var me_a: float = la[1]
		var me_b: float = lb[1]
		var my_dir := signf(me_b - me_a)
		var best := {}
		for o in SHIPS:
			if o == id or is_miner(o) != is_miner(id):
				continue
			var oa_l := _lane_at(o, a)
			var ob_l := _lane_at(o, b)
			if oa_l.is_empty() or ob_l.is_empty() or oa_l[0] != la[0] or ob_l[0] != la[0]:
				continue
			var oa: float = oa_l[1]
			var ob: float = ob_l[1]
			var da := oa - me_a
			var db := ob - me_b
			if signf(da) == signf(db) or da == db:
				continue
			# a pair's draw is the same from either ship
			var pair := [id, o]
			pair.sort()
			var r := float(posmod(hash("sight:%s:%s:%d" % [pair[0], pair[1], k]), 10000)) / 10000.0
			if r >= SIGHT_CHANCE:
				continue
			if not best.is_empty() and r >= float(best.r):
				continue
			var f := da / (da - db)                 # when they're abeam, in the window
			var rel := (db - da) * my_dir            # >0: she draws ahead of us
			var o_dir := signf(ob - oa)
			best = {"ship": o, "r": r, "mid": a + f * SIGHT_WINDOW,
				"secs": SIGHT_SECS * (1.4 if o_dir == my_dir else 0.8),
				"dir": 1 if rel > 0.0 else -1, "facing": 1 if o_dir == my_dir else -1,
				"lane": -1 if posmod(hash(pair[0] + pair[1]), 2) == 0 else 1}
		if not best.is_empty():
			best.erase("r")
			out.append(best)
	return out

## Ships seen from a port's windows around t: real departures (heading out,
## moving left to right) and arrivals (coming in, right to left), sampled.
## [{ship, mid, secs, dir, facing, lane}], lane 0..1 down the window.
static func sightings_port(port: String, t: int) -> Array:
	var out := []
	for id in SHIPS:
		var v := voyage_at(id, t)
		for vv in [v - 1, v, v + 1]:
			if vv < 0 and captained(id):
				continue
			var vt := voyage_times(id, vv)
			for ev in [["depart", vt.from, 1, 30.0], ["arrive", vt.to, -1, -30.0]]:
				if ev[1] != port:
					continue
				var mid := float(vt[ev[0]]) + float(ev[3])   # half a minute out
				if absf(mid - t) > SIGHT_SECS * 2.0:
					continue
				var r := float(posmod(hash("port:%s:%s:%d:%s" % [port, id, vv, ev[0]]), 10000)) / 10000.0
				if r >= PORT_SIGHT_CHANCE:
					continue
				out.append({"ship": id, "mid": mid, "secs": SIGHT_SECS * 1.6, "dir": ev[2],
					"facing": ev[2], "lane": float(posmod(hash(id + str(vv)), 100)) / 100.0})
	return out

## The art folder for a ship's hull: her model's (ShipInfo.MODELS).
static func hull_art(id: String) -> String:
	return String(ShipInfo.model(id).art) if SHIPS.has(id) else "dray"
