class_name Economy
extends RefCounted
## Ports' warehouses, prices and freight (docs/economy/README.md; the rules
## that let it regulate itself: "Prices and upkeep", Tim 15 Dec 2026).
##
## Each port runs a public warehouse holding every good. Stock moves for
## four reasons only: the port's works and people make and use goods
## (settled every galaxy hour), ships take the parts and fuel that keep them
## flying, cargo arrives and leaves on ships, and players trade.
##
## A good's normal price at a port is what it costs to make plus what a
## robot ship's upkeep costs to bring it there (book()). The price moves up
## to SWING either way as stock runs under or over ten days' need. Works and
## people answer the price at once, and over weeks a port grows or shrinks
## with it. Nothing here counts players or their ships.
##
## Every ship trades for herself, the world's and players' alike (Tim, 16 Dec
## 2026): her captain buys whatever earns most at the far end when she docks,
## takes it when she casts off, sells it when she arrives, and her purse gets
## what's left after her parts and fuel (books). A player's captain sails only
## when the round trip should pay, and looks for a better lane when it won't;
## a world ship always keeps her timetable, and the world makes good her
## losses. Each step settles once, by voyage cursor, so replaying the same
## span in one go or in pieces gives the same state.
##
## Pure static functions over a state Dictionary that the authority owns
## (GameService today, the shard server later). Everything kept is an
## integer (rates in thousandths a day, prices in thousandths of a credit,
## shares in millionths), so a save loads back exactly.
##
## State: {t (settled up to), k (last tick done), rows: {port: {good: {stock,
## reserved, target, use (a day, thousandths), avg (smoothed price), served,
## took (by ships this hour), ships (a day, smoothed)}}}, works: {port: [{k
## (a day, thousandths), busy}]}, acc: {key: int}, contracts: {id: {...}},
## next: int, cursor: {ship: {assign, load, deliver}}, tally: {good: {made,
## used, burned}}, books: {ship: see books()}}

const TICK := 3600                 # galaxy seconds per settlement
const PER_DAY := 24                # ticks per galaxy day
const MAX_CATCHUP := 35 * 86400    # a longer absence replays only the last five weeks
const WARMUP := 14 * 86400         # a fresh economy starts two weeks back, so it has settled in
const KEEP_DELIVERED := 86400      # receipts kept this long
const LOT := 5                     # crates a captain weighs up at a time
const CHECK := 3600                # a captain with no run that pays looks again in an hour
const RESERVE := 1.1               # times a crossing's fuel and parts, kept back when a robot captain buys cargo
const HELD := 86400 * 3650         # a ship lying in port for her owner: till further notice
const LOCKER := 5                  # crates of fuel, and of parts, her supply lockers hold
const LOG := 12                    # crossings kept in a ship's books
const REG := 400                   # lines kept in a ship's register

static var _cfg := {}

static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://data/economy.json"))
		_cfg = j if j is Dictionary else {}
	return _cfg

static func goods() -> Array:
	return cfg().order

static func good_name(g: String) -> String:
	return str(cfg().goods.get(g, {}).get("name", g.capitalize()))

static func good_units(g: String) -> String:
	return str(cfg().goods.get(g, {}).get("units", g))

## Where a good comes from (its first home port, as the doc names it).
static func source(g: String) -> String:
	return str(cfg().goods.get(g, {}).get("from", ""))

## Every port whose works make a good (ten ports, 15 Dec 2026: fuel comes from
## Kettle Reach, Milkglass and Bellweather).
static func sources(g: String) -> Array:
	var out := []
	for p in cfg().ports:
		if makes(p, g):
			out.append(p)
	return out

## The producer nearest a port over the lanes ("" if none): where its goods
## of this kind come from.
static func nearest_source(port: String, g: String) -> String:
	var best := ""
	var bd := INF
	for p in sources(g):
		var d := 0.0 if p == port else World.path_length(World.shortest_path(port, p))
		if d < bd:
			bd = d
			best = p
	return best

# --- what things cost, and how big the works start ------------------------------

static var _book := {}

## The world's own sums, worked out once from economy.json, the map and the
## timetables: {norm: {port: {good: CR}}, works: {port: [a day, thousandths]},
## use: {port: {good: a day, thousandths}}, gap: {port: [CR a works clears on
## one crate at normal prices]}, parts, fuel (average normal prices), step
## (a full robot hold's haul cost a crate over a usual lane: the yardstick
## for "a big move in price")}.
static func book() -> Dictionary:
	if not _book.is_empty():
		return _book
	var c := cfg()
	var ports: Array = c.ports.keys()
	var far := {}
	for a in ports:
		far[a] = {}
		for b in ports:
			far[a][b] = 0.0 if a == b else World.path_length(World.shortest_path(a, b))
	var b := {"parts": 300.0, "fuel": 110.0}
	for i in 30:
		b.norm = _norms(b, far)
		b.parts = 0.0
		b.fuel = 0.0
		for p in ports:
			b.parts += float(b.norm[p].parts) / ports.size()
			b.fuel += float(b.norm[p].fuel) / ports.size()
	b.step = _upkeep(b, 8.5, 8.5 * float(c.robot_pace)) / float(c.robot_hold)
	b.use = {}
	b.gap = {}
	b.works = {}
	var need := _ship_needs()
	for p in ports:
		b.use[p] = {}
		b.gap[p] = []
		b.works[p] = []
		for g in goods():
			var u := float(c.ports[p].use.get(g, 0))
			b.use[p][g] = roundi(u * 1000.0)
			need[g] += u
		for w in c.ports[p].works:
			var gap := float(b.norm[p][w.out])
			for g in w["in"]:
				gap -= float(b.norm[p][g]) * float(w["in"][g])
			b.gap[p].append(gap)
			b.works[p].append(0)
	# makers of finished goods first: what they eat is what the rest must make
	for g in ["parts", "rations", "ore", "crops", "fuel"]:
		var size := 0.0
		for p in sources(g):
			for w in c.ports[p].works:
				size += float(w.size) if w.out == g else 0.0
		for p in sources(g):
			var works: Array = c.ports[p].works
			for i in works.size():
				if works[i].out != g:
					continue
				var k: float = float(c.slack) * maxf(0.0, float(need[g])) * float(works[i].size) / size
				b.works[p][i] = roundi(k * 1000.0)
				for x in works[i]["in"]:
					need[x] += k * float(works[i]["in"][x])
	_book = b
	return _book

## Cost-plus: a maker's price, then that plus the haul wherever it's landed.
static func _norms(b: Dictionary, far: Dictionary) -> Dictionary:
	var c := cfg()
	var norm := {}
	for p in c.ports:
		norm[p] = {}
	for g in ["ore", "crops", "fuel", "rations", "parts"]:
		var made := {}
		for p in sources(g):
			for w in c.ports[p].works:
				if w.out != g:
					continue
				var v := float(c.goods[g].get("raw", 0))
				if not w["in"].is_empty():
					v = float(c.goods[g].make)
					for x in w["in"]:
						v += float(norm[p][x]) * float(w["in"][x])
				made[p] = v
		for p in c.ports:
			var best := INF
			for o in made:
				best = minf(best, float(made[o]) + _upkeep(b, far[o][p], far[o][p] * float(c.robot_pace))
					/ (float(c.robot_hold) * float(c.robot_load)))
			norm[p][g] = float(made.get(p, best))
	return norm

## Parts and fuel for `dist` map units in `secs`, in credits at book prices.
static func _upkeep(b: Dictionary, dist: float, secs: float) -> float:
	var c := cfg()
	return float(c.parts_per_hour) * secs / 3600.0 * float(b.parts) + float(c.fuel_per_unit) * dist * float(b.fuel)

## What the world's ships take a day, worked by robots, less the ore the
## miners bring home.
static func _ship_needs() -> Dictionary:
	var out := {}
	for g in goods():
		out[g] = 0.0
	for id in World.WORLD_SHIPS:    # never players' ships: the book is the world's own
		var sh: Dictionary = World.WORLD_SHIPS[id]
		var trips := 86400.0 / World.cycle(sh)
		out.parts += trips * 2.0 * float(cfg().parts_per_hour) * float(sh.leg) / 3600.0
		out.fuel += trips * 2.0 * float(cfg().fuel_per_unit) * World.route_length(id)
		if World.is_miner(id):
			out.ore -= trips * float(sh.hold)
	return out

static func norm(port: String, good: String) -> float:
	return float(book().norm[port][good])

# --- state --------------------------------------------------------------------

## A new economy settled up to t: every warehouse at its target.
static func fresh(t: int) -> Dictionary:
	var b := book()
	var st := {"t": t, "k": _tick_at(t), "rows": {}, "works": {}, "acc": {}, "contracts": {}, "next": 1,
		"cursor": {}, "tally": {}, "books": {}}
	for p in cfg().ports:
		st.rows[p] = {}
		st.works[p] = []
		for k in b.works[p]:
			st.works[p].append({"k": int(k), "busy": ONE})
		for g in goods():
			st.rows[p][g] = {"stock": 0, "reserved": 0, "target": 0, "use": int(b.use[p][g]),
				"avg": roundi(norm(p, g) * 1000.0), "served": ONE, "took": 0, "ships": 0}
		_retarget(st, p)
		for g in goods():
			st.rows[p][g].stock = int(st.rows[p][g].target)
	for g in goods():
		st.tally[g] = {"made": 0, "used": 0, "burned": 0}
	_reset_cursors(st, t)
	return st

const ONE := 1000000    # a share of 1, as it's kept in the state

## A new economy that has already run a while before t (ships in flight
## carry real cargo from the start).
static func started(t: int) -> Dictionary:
	var st := fresh(t - WARMUP)
	st.t = t - WARMUP
	for d in ceili(float(WARMUP) / MAX_CATCHUP):
		advance(st, mini(t, int(st.t) + MAX_CATCHUP))
	return st

static func _tick_at(t: int) -> int:
	return floori(float(t - World.EPOCH) / TICK) - 1

static func _reset_cursors(st: Dictionary, t: int) -> void:
	for id in World.SHIPS:
		var v := World.voyage_at(id, t)
		st.cursor[id] = {"assign": v, "load": v, "deliver": v}

## A ship the state hasn't met (commissioned since it was saved) starts
## from where she is now.
static func _cursor(st: Dictionary, id: String) -> Dictionary:
	if not st.cursor.has(id):
		var v := World.voyage_at(id, int(st.t))
		st.cursor[id] = {"assign": v, "load": v, "deliver": v}
	return st.cursor[id]

static func stock(st: Dictionary, port: String, good: String) -> int:
	return int(st.rows[port][good].stock)

static func available(st: Dictionary, port: String, good: String) -> int:
	var r: Dictionary = st.rows[port][good]
	return int(r.stock) - int(r.reserved)

## The stock a warehouse aims to hold: ten days of what passes through.
static func target(st: Dictionary, port: String, good: String) -> int:
	return int(st.rows[port][good].target)

## It stops buying, and its works stop, at three times that.
static func capacity(st: Dictionary, port: String, good: String) -> int:
	return 3 * target(st, port, good)

## Units of a good on their way to a port under contract.
static func inbound(st: Dictionary, port: String, good: String) -> int:
	var n := 0
	for id in st.contracts:
		var c: Dictionary = st.contracts[id]
		if c.to == port and c.good == good and c.state != "delivered":
			n += int(c.qty)
	return n

## The earliest time anything is due (a tick or a ship event), for callers
## that want to skip work. Invalidated by anything that moves a timetable.
static func next_due(st: Dictionary) -> int:
	var best: int = _next_tick(st)[0]
	for id in World.SHIPS:
		best = mini(best, int(_upcoming(st, id)[0]))
	return best

# --- stepping -------------------------------------------------------------------

## What a ship does next: [when, order among things due at once, ship,
## voyage, step]. She docks and sells (deliver), her captain finds her a load
## (assign), she casts off (load).
static func _next(st: Dictionary, id: String) -> Array:
	var c := _cursor(st, id)
	if int(c.deliver) < int(c.load):
		var v := int(c.deliver) + 1
		return [int(World.voyage_times(id, v).arrive), 0, id, v, "deliver"]
	if int(c.load) < int(c.assign):
		var v := int(c.load) + 1
		return [int(World.voyage_times(id, v).depart), 2, id, v, "load"]
	var n := int(c.assign) + 1
	return [int(World.voyage_times(id, n).dwell_start) + World.waited(id, n), 3, id, n, "assign"]

## The same, or her robot captain taking over because her owner's been away
## as long as they said (World.idle_at), if that's sooner.
static func _upcoming(st: Dictionary, id: String) -> Array:
	var n := _next(st, id)
	var at := World.idle_at(id)
	return [maxi(at, int(st.t)), 4, id, n[3], "idle"] if at >= 0 and at < int(n[0]) else n

static func _next_tick(st: Dictionary) -> Array:
	var k := int(st.k) + 1
	return [World.EPOCH + (k + 1) * TICK, 1, "", k, "tick"]

## Settle everything due up to galaxy time t, in time order. Each ship's next
## step is worked out from her last, since a captain who waits moves the rest.
static func advance(st: Dictionary, t: int) -> void:
	if t <= int(st.t):
		return
	if t - int(st.t) > MAX_CATCHUP:
		_skip(st, t - MAX_CATCHUP)
	var due := [_next_tick(st)]
	for id in World.SHIPS:
		books(st, id)    # opened now, if she's new to this save
		due.append(_upcoming(st, id))
	var later := func(a, b): return _before(b, a)
	due.sort_custom(later)    # soonest last
	while int(due[-1][0]) <= t:
		var e: Array = due.pop_back()
		var id: String = e[2]
		var v := int(e[3])
		match String(e[4]):
			"tick":
				_tick(st, v)
				st.k = v
			"deliver":
				_deliver(st, id, v, int(e[0]))
				st.cursor[id].deliver = v
				if World.captained(id):
					World.fold(id, int(e[0]) - 3600)
			"load":
				_load(st, id, v)
				st.cursor[id].load = v
			"assign":
				if _sails(st, id, v, int(e[0])):
					_assign(st, id, v, int(e[0]))
					st.cursor[id].assign = v
			"idle":
				_hand_over(st, id, int(e[0]))
		var n := _next_tick(st) if id == "" else _upcoming(st, id)
		due.insert(due.bsearch_custom(n, later), n)
	st.t = t

static func _before(a: Array, b: Array) -> bool:
	if a[0] != b[0]:
		return a[0] < b[0]
	if a[1] != b[1]:
		return a[1] < b[1]
	if a[2] != b[2]:
		return str(a[2]) < str(b[2])
	return a[3] < b[3]

## A very long absence: finish every voyage in hand (freight is never lost)
## and pick the clock up at `to`. A player's ship is paid for the time skipped
## at what she has averaged a day, once.
static func _skip(st: Dictionary, to: int) -> void:
	var kept := {}
	for id in World.SHIPS:
		var c := _cursor(st, id)
		var lying := World.captained(id) and World.held(id)
		if lying and World.idle_at(id) >= 0 and World.idle_at(id) <= to:
			World.SHIPS[id].orders = "route"
			reset_register(st, id, World.idle_at(id))    # his run starts a fresh register (Tim, 17 Dec)
		if int(c.load) < int(c.assign):
			_load(st, id, int(c.assign))
			c.load = c.assign
		if int(c.deliver) < int(c.load):
			_deliver(st, id, int(c.load), to)
			c.deliver = c.load
		if World.captained(id) and World.held(id):
			# she lies where she docked: her owner's the captain
			var n := int(c.deliver) + 1
			World.fleet[id].get_or_add("wait", {})[str(n)] = HELD
			kept[id] = c
		elif World.captained(id):
			if lying:
				# her robot captain took over meanwhile: he looks for a run at `to`
				var n := int(c.deliver) + 1
				World.fleet[id].get_or_add("wait", {})[str(n)] = maxi(1, to + 1 - int(World.voyage_times(id, n).dwell_start))
				World.fleet[id].erase("pend")
				kept[id] = c
			var b := books(st, id)
			var days := float(int(st.t) - int(b.since)) / 86400.0
			if days >= 1.0:
				var n := roundi((int(b.sold) - int(b.spent)) / days * (to - int(st.t)) / 86400.0)
				n = maxi(n, -int(b.purse))
				b.purse = int(b.purse) + n
				note(st, id, "away", n, to)
				b.sold = int(b.sold) + maxi(0, n)
				b.spent = int(b.spent) + maxi(0, -n)
	_reset_cursors(st, to)
	st.cursor.merge(kept, true)
	st.k = _tick_at(to)
	st.t = to

## Whole units of a rate (thousandths a day) this tick, the rest carried over
## in an integer accumulator.
static func _take(st: Dictionary, key: String, rate: int) -> int:
	var whole := PER_DAY * 1000
	var a := int(st.acc.get(key, 0)) + maxi(0, rate)
	st.acc[key] = a % whole
	return a / whole

## A share kept in millionths, eased toward `now` over `hours`.
static func _ease(was: int, now: float, hours: float) -> int:
	return was + roundi((now * ONE - was) / hours)

## One settlement: every port's works, then what its people use, then how
## the port takes the hour's prices (it grows or shrinks a little). Works
## run harder when the price of what they make beats what it costs them, and
## slow in a straight line from full at target to nothing at three times it;
## people buy less of what's dear. Unmet use lapses.
static func _tick(st: Dictionary, _k: int) -> void:
	var c := cfg()
	var b := book()
	var step := float(b.step)
	for p in c.ports:
		var rows: Dictionary = st.rows[p]
		for g in rows:
			var r: Dictionary = rows[g]
			r.ships = int(r.ships) + roundi((int(r.took) * 24 - int(r.ships)) / 72.0)
			r.took = 0
		var works: Array = c.ports[p].works
		for i in works.size():
			var w: Dictionary = works[i]
			var out: String = w.out
			var own: Dictionary = st.works[p][i]
			var tg := float(target(st, p, out))
			var room := clampf((3.0 * tg - stock(st, p, out)) / (2.0 * tg), 0.0, 1.0)
			var gap := mid(st, p, out)
			for g in w["in"]:
				gap -= mid(st, p, g) * float(w["in"][g])
			var rate := roundi(int(own.k) * room * clampf(1.0 + (gap - float(b.gap[p][i])) / step, 0.0, 2.0))
			var n := _take(st, "%s:w%d" % [p, i], rate)
			var asked := n
			for g in w["in"]:
				n = mini(n, maxi(0, available(st, p, g)) / int(w["in"][g]))
			# how busy she's kept: short of inputs, or of room, and she won't grow
			var ran := float(rate) / maxf(1.0, float(own.k)) * (float(n) / asked if asked > 0 else 1.0)
			own.busy = _ease(int(own.busy), minf(1.0, ran), 72.0)
			if n <= 0:
				continue
			for g in w["in"]:
				rows[g].stock = int(rows[g].stock) - n * int(w["in"][g])
				st.tally[g].used = int(st.tally[g].used) + n * int(w["in"][g])
			rows[out].stock = int(rows[out].stock) + n
			st.tally[out].made = int(st.tally[out].made) + n
		for g in rows:
			var r: Dictionary = rows[g]
			if int(r.use) <= 0:
				continue
			var asked := _take(st, "%s:u:%s" % [p, g], roundi(int(r.use) * exp(-(mid(st, p, g) - norm(p, g)) / step)))
			var n := mini(asked, maxi(0, available(st, p, g)))
			r.served = _ease(int(r.served), float(n) / asked if asked > 0 else 1.0, 72.0)
			if n > 0:
				r.stock = int(r.stock) - n
				st.tally[g].used = int(st.tally[g].used) + n
		_grow(st, p)
		_retarget(st, p)

## Cheap goods bring people in; works that clear more than they need to add
## benches. At most `grow` a day up and `shrink` down, on the day's smoothed
## prices, never under `floor` of where the port started, and nothing grows
## while it's going short.
static func _grow(st: Dictionary, p: String) -> void:
	var c := cfg()
	var b := book()
	var step := float(b.step)
	var rows: Dictionary = st.rows[p]
	var all := 0.0
	var ease := 0.0
	var fed := true
	for g in rows:
		var r: Dictionary = rows[g]
		r.avg = int(r.avg) + roundi((mid(st, p, g) * 1000.0 - int(r.avg)) / 24.0)
		if int(r.use) > 0:
			all += int(r.use)
			ease += int(r.use) * (norm(p, g) - int(r.avg) / 1000.0)
			fed = fed and int(r.served) >= float(c.busy) * ONE
	var f := _pace(ease / maxf(1.0, all) / step, fed)
	for g in rows:
		if int(rows[g].use) > 0:
			rows[g].use = maxi(roundi(int(b.use[p][g]) * float(c.floor)), roundi(int(rows[g].use) * f))
	var works: Array = c.ports[p].works
	for i in works.size():
		var own: Dictionary = st.works[p][i]
		var gap := int(rows[works[i].out].avg) / 1000.0
		for g in works[i]["in"]:
			gap -= int(rows[g].avg) / 1000.0 * float(works[i]["in"][g])
		f = _pace((gap - float(b.gap[p][i])) / step, int(own.busy) >= float(c.busy) * ONE)
		own.k = maxi(roundi(int(b.works[p][i]) * float(c.floor)), roundi(int(own.k) * f))

## An hour's growth, as a multiple, for a price gap measured in steps.
static func _pace(x: float, may_grow: bool) -> float:
	var f := clampf(float(cfg().keen) * x, -1.0, 1.0 if may_grow else 0.0)
	return exp(f * float(cfg().grow if f > 0.0 else cfg().shrink) / 24.0)

## How fast a good goes through a port, in units a day: what its people,
## works and visiting ships take, or what it makes if that's more.
static func flow(st: Dictionary, p: String, g: String) -> float:
	var r: Dictionary = st.rows[p][g]
	var f := float(int(r.use) + int(r.ships))
	var works: Array = cfg().ports[p].works
	for i in works.size():
		var k := float(st.works[p][i].k)
		if works[i].out == g:
			f = maxf(f, k)
		f += k * float(works[i]["in"].get(g, 0))
	return f / 1000.0

## What a port eats of a good a day beyond what it makes (below 0: it makes more).
static func eats(st: Dictionary, p: String, g: String) -> float:
	var r: Dictionary = st.rows[p][g]
	var f := float(int(r.use) + int(r.ships))
	var works: Array = cfg().ports[p].works
	for i in works.size():
		var k := float(st.works[p][i].k)
		f += k * float(works[i]["in"].get(g, 0)) - (k if works[i].out == g else 0.0)
	return f / 1000.0

static func _retarget(st: Dictionary, p: String) -> void:
	for g in goods():
		st.rows[p][g].target = maxi(int(cfg().least_target), roundi(float(cfg().days_stock) * flow(st, p, g)))

## Crates a voyage can carry as freight: the loading half of her turnaround.
static func hold(id: String) -> int:
	var m := World.manifest_size(id)
	return m - unload_size(id)

static func unload_size(id: String) -> int:
	var m := World.manifest_size(id)
	return roundi(m * float(ShipInfo.model(id).unload))

## Whether a port uses a good (its works or its people).
static func _consumes(port: String, good: String) -> bool:
	var pc: Dictionary = cfg().ports[port]
	if pc.use.has(good):
		return true
	for w in pc.works:
		if w["in"].has(good):
			return true
	return false

## What a port makes and what it wants from elsewhere, as good names in
## the book's order: {makes: [], wants: []} (the market's one line about the
## port, Tim 16 Dec: not a line on every good).
static func makes_wants(port: String) -> Dictionary:
	var out := {"makes": [], "wants": []}
	for g in goods():
		if makes(port, g):
			out.makes.append(good_name(g).to_lower())
		elif _consumes(port, g):
			out.wants.append(good_name(g).to_lower())
	return out

static func makes(port: String, good: String) -> bool:
	for w in cfg().ports[port].works:
		if w.out == good:
			return true
	return false

## The load that earns most from a to b, for a hold of `cap` crates: she
## weighs it up in lots, each at the price it would fetch after the lots
## before it, counting what's already on its way and what b will eat before
## she gets there (`secs` from now). Nothing goes for a gap under `least` a
## crate. {load: {good: crates}, cost (to buy here), sale (to sell there, as
## prices stand)}. With less money (`budget`) than that load would cost, she
## buys crate by crate whatever earns most on each credit.
static func best_load(st: Dictionary, a: String, b: String, cap: int, secs: int, least := 0.0, budget := INF) -> Dictionary:
	var full := _best(st, a, b, cap, secs, least, LOT, INF)
	return full if full.cost <= budget else _best(st, a, b, cap, secs, least, 1, maxf(0.0, budget))

static func _best(st: Dictionary, a: String, b: String, cap: int, secs: int, least: float, lot: int, budget: float) -> Dictionary:
	var sp := float(cfg().spread)
	var here := {}
	var there := {}
	for g in goods():
		here[g] = float(available(st, a, g))
		there[g] = float(available(st, b, g) + inbound(st, b, g)) - eats(st, b, g) * secs / 86400.0
	var out := {"load": {}, "cost": 0.0, "sale": 0.0}
	while cap >= lot:
		var pick := ""
		var most := -INF
		for g in goods():
			if here[g] - lot < 0.25 * target(st, a, g) or there[g] > 2.2 * target(st, b, g):
				continue
			var price := mid(st, a, g, here[g] - lot / 2.0) * (1.0 + sp)
			var gain := mid(st, b, g, there[g] + lot / 2.0) * (1.0 - sp) - price
			if gain <= least or out.cost + price * lot > budget:
				continue
			var worth := gain if budget == INF else gain / price
			if worth > most:
				most = worth
				pick = g
		if pick == "":
			break
		out.cost += lot * mid(st, a, pick, here[pick] - lot / 2.0) * (1.0 + sp)
		out.sale += lot * mid(st, b, pick, there[pick] + lot / 2.0) * (1.0 - sp)
		here[pick] -= lot
		there[pick] += lot
		cap -= lot
		out.load[pick] = int(out.load.get(pick, 0)) + lot
	return out

## What a robot ship's upkeep comes to on each crate hauled this far, at the
## usual load: the book's markup for distance.
static func haul_cost(dist: float) -> float:
	var c := cfg()
	return _upkeep(book(), dist, dist * float(c.robot_pace)) / (float(c.robot_hold) * float(c.robot_load))

## The parts and fuel a crossing takes, at this port's prices today (Tim, 15
## Dec 2026: "just being covered in parts"; it covers ship and robots both).
static func upkeep(st: Dictionary, port: String, dist: float, secs: float) -> float:
	var c := cfg()
	return mid(st, port, "parts") * float(c.parts_per_hour) * secs / 3600.0 + mid(st, port, "fuel") * float(c.fuel_per_unit) * dist

# --- her captain, and her books ---------------------------------------------------

## A ship's books: {purse (CR, never below zero: Tim, 16 Dec 2026), since, trips (crossings), sold, spent (goods,
## fuel and parts), wages (hands' pay and teleports), covered (losses the
## world made good), goods, fuel (the crossing in hand's bills so far), log:
## [{t, from, to, sold, goods, fuel, parts, net}], newest last}.
static func books(st: Dictionary, id: String) -> Dictionary:
	var all: Dictionary = st.get_or_add("books", {})
	if not all.has(id):
		all[id] = {"purse": 0, "since": int(st.t), "trips": 0, "sold": 0, "spent": 0, "wages": 0, "covered": 0,
			"goods": 0, "fuel": 0, "log": [], "cash": 1}
	return all[id]

## Move money in (or out of) a ship's purse. The world covers its own ships.
static func _purse(b: Dictionary, id: String, n: int) -> void:
	b.purse = int(b.purse) + n
	if int(b.purse) < 0 and World.SHIPS[id].get("backed", false):
		b.covered = int(b.covered) - int(b.purse)
		b.purse = 0

## Pay for something out of her purse, as far as it goes. A hand's ship pays
## as she buys; the world's settle up when they dock. Returns what's charged.
static func _pay(b: Dictionary, id: String, n: int) -> int:
	if not World.captained(id):
		return n
	n = clampi(n, 0, maxi(0, int(b.purse)))
	b.purse = int(b.purse) - n
	return n

## Hands' wages and collect teleports come out of her purse. Returns what it
## could pay.
static func pay_hand(st: Dictionary, id: String, n: int, k := "wages") -> int:
	var b := books(st, id)
	if World.captained(id):
		n = _pay(b, id, n)
		note(st, id, k, -n, int(st.t))
	else:
		_purse(b, id, -n)
	b.wages = int(b.wages) + n
	return n

## Ships from before the purse paid up front (16 Dec 2026) owed the Exchange
## for what they carried: that's still taken from its sale, and a purse in the
## red starts again at nothing.
static func pay_up_front(st: Dictionary) -> void:
	for id in World.SHIPS:
		if not World.captained(id) or not st.get("books", {}).has(id) or books(st, id).has("cash"):
			continue
		var b := books(st, id)
		b.cash = 1
		b.purse = maxi(0, int(b.purse))
		b.owed = int(b.goods) + int(b.fuel)
		var c: Dictionary = aboard(st, id).cargo
		for g in c:
			c[g].owed = int(c[g].paid)

## A new ship joins at time t, docked for her voyage 0.
static func enroll(st: Dictionary, id: String, t: int) -> void:
	st.cursor[id] = {"assign": -1, "load": -1, "deliver": -1}
	books(st, id).since = t

## What a crossing costs at today's prices: fuel where she leaves, parts
## where she docks.
static func crossing_cost(st: Dictionary, a: String, b: String, secs: float) -> float:
	var c := cfg()
	return mid(st, a, "fuel") * float(c.fuel_per_unit) * World.lane_length(a, b) \
		+ mid(st, b, "parts") * float(c.parts_per_hour) * secs / 3600.0

## What a round trip from a to b should clear at today's prices, and its
## bills: [profit, cost, load out, load back, what the loads cost, what they
## sell for]. secs: the crossing out, if it isn't robots alone. A hand's ship
## buys only what her purse can pay for, or this much `money`.
static func round_trip(st: Dictionary, id: String, a: String, b: String, secs := -1, money := -1.0) -> Array:
	var sh: Dictionary = World.SHIPS[id]
	var robots := roundi(float(sh.pace) * World.lane_length(a, b))
	var out := robots if secs < 0 else secs
	var c1 := crossing_cost(st, a, b, out)
	var c2 := crossing_cost(st, b, a, robots)
	var cost := c1 + c2
	var cash := money if money >= 0.0 else float(books(st, id).purse) if World.captained(id) else INF
	var go := best_load(st, a, b, hold(id), out + int(sh.dwell), 0.0, cash - c1 * RESERVE)
	var back := best_load(st, b, a, hold(id), robots + int(sh.dwell), 0.0, cash + go.sale - go.cost - c1 - c2 * RESERVE)
	return [go.sale - go.cost + back.sale - back.cost - cost, cost, go.load, back.load, go.cost + back.cost, go.sale + back.sale]

## What a robot captain sees from a port, for each lane out: {to, net (what a
## round trip should clear today, after fuel and parts, on the cargo her purse
## can buy), cost (those bills), keep (what she must have for the first
## crossing), can (she has it), secs (out and back, robots flying), out, back
## ({good: crates}), goods, sale (what both loads cost and sell for)}. money:
## as if she had this much in her purse.
static func lanes(st: Dictionary, id: String, port: String, money := -1.0) -> Array:
	var purse := money if money >= 0.0 else float(books(st, id).purse)
	var out := []
	for n in World.neighbours(port):
		var secs := float(World.SHIPS[id].pace) * World.lane_length(port, n)
		var r := round_trip(st, id, port, n, -1, purse)
		var keep := crossing_cost(st, port, n, secs) * RESERVE
		out.append({"to": n, "net": float(r[0]), "cost": float(r[1]), "keep": keep, "can": purse >= keep,
			"out": r[2], "back": r[3], "goods": float(r[4]), "sale": float(r[5]),
			"secs": 2.0 * (secs + int(World.SHIPS[id].dwell))})
	return out

## The lane he takes: the one she's on while it pays, else the one that pays
## best for its bills. "" if none does, and he waits. (Always taking the best
## doubled a lone idle ship's income, 315 to 614 CR a day, past what a captain
## makes: spotting the better lane is left to her owner.)
static func pick_lane(seen: Array, on: String) -> String:
	var best := ""
	var most := -INF
	for l in seen:
		if not l.can or l.net < 0.0:
			continue
		if l.to == on:
			return on
		var worth: float = l.net / l.cost
		if worth > most:
			most = worth
			best = l.to
	return best

const MOVE_LEGS := 3               # crossings he'll look ahead for a better port
const MOVE_TRIPS := 3              # round trips there that must pay the way over

## Nothing pays from here: is there a port worth moving to, though the way
## over loses? (Without this he sat a week or more at Milkglass, Sunstead or
## Last Post.) The first lane of the way that comes out best, counting the
## best round trip at the far end MOVE_TRIPS times: {to, at (that port), way
## (what getting there clears), net (a round trip there)}, or {}.
static func move_on(st: Dictionary, id: String, port: String, money := -1.0) -> Dictionary:
	var purse := money if money >= 0.0 else float(books(st, id).purse)
	var runs := {}
	var best := {}
	var most := 0.0
	var edge := {port: {"way": 0.0, "to": ""}}    # ports reached, by the best way so far
	var seen := {port: true}
	for leg in MOVE_LEGS:
		var next := {}
		for a in edge:
			for n in World.neighbours(a):
				if seen.has(n):
					continue
				var secs := float(World.SHIPS[id].pace) * World.lane_length(a, n)
				var keep := crossing_cost(st, a, n, secs) * RESERVE
				var cash: float = purse + edge[a].way
				if cash < keep:
					continue
				var got := best_load(st, a, n, hold(id), roundi(secs) + int(World.SHIPS[id].dwell), 0.0, cash - keep)
				var way: float = edge[a].way + got.sale - got.cost - keep / RESERVE
				if not next.has(n) or way > next[n].way:
					next[n] = {"way": way, "to": n if edge[a].to == "" else edge[a].to}
		for n in next:
			seen[n] = true
			for l in lanes(st, id, n, maxf(0.0, purse + next[n].way)):
				if l.can and l.net > 0.0 and next[n].way + l.net * MOVE_TRIPS > most:
					most = next[n].way + l.net * MOVE_TRIPS
					best = {"to": next[n].to, "at": n, "way": next[n].way, "net": l.net}
		edge = next
	return best

## Is her purse too light for the fuel and parts of any crossing from here?
## (Never out on a field: she heads in, and a tender bills what it can.)
static func broke(st: Dictionary, id: String, port: String) -> bool:
	if World.is_field(port):
		return false
	var purse := float(books(st, id).purse)
	return World.neighbours(port).all(func(n):
		return purse < crossing_cost(st, port, n, float(World.SHIPS[id].pace) * World.lane_length(port, n)) * RESERVE)

## Mining runs (Tim, 17 Dec 2026): a ship that can mine sails out to a
## field, fills her hold and sells the ore wherever it's wanted. From `from`
## (a port, or the field she's on), each run worth weighing: {field, to (the
## port she'd sell at), crates, sale (her hold of ore there, as prices
## stand), cost (fuel and parts, mining's wear too), keep (what her purse
## needs to set out), net, secs (robots alone, there and on to market),
## rate (net an hour, run over and over from that market), lnet (what each
## of those runs clears)}, best rate first. She sells only where ore is used or
## made, and not where there's already more than twice what's wanted.
static func digs(st: Dictionary, id: String, from: String, v := -1) -> Array:
	if not World.is_miner(id):
		return []
	var sh: Dictionary = World.SHIPS[id]
	var c := cfg()
	var crates := int(sh.hold)
	var out := []
	for f in World.FIELDS:
		if World.is_field(from) and f != from:
			continue
		var there := 0.0 if f == from else World.path_length(World.shortest_path(from, f))
		var mine := 0.0    # on the field already: only the way to market counts
		if World.is_field(from):
			crates = World.hold_scoops(id, v) / World.SCOOPS_PER_CRATE
		else:
			mine = World.scoop_secs(id, f) * crates * World.SCOOPS_PER_CRATE
		for p in World.PORTS:
			if not (_consumes(p, "ore") or makes(p, "ore")):
				continue
			if available(st, p, "ore") + inbound(st, p, "ore") + crates > 2.2 * target(st, p, "ore"):
				continue
			var back := World.path_length(World.shortest_path(f, p))
			var fly := float(sh.pace) * (there + back)
			var fuel := mid(st, from, "fuel") * float(c.fuel_per_unit) * (there + back)
			var parts := mid(st, p, "parts") * (float(c.parts_per_hour) * fly / 3600.0 + float(c.cut_wear) * crates)
			var sale := float(walk(st, p, "ore", crates, true).total)
			var secs := fly + mine + float(sh.dwell)
			var net := sale - fuel - parts
			# the run over and over from that market: what it makes an hour
			# once she's there (getting there the first time is the price of moving)
			var loop := 2.0 * back
			var full := World.scoop_secs(id, f) * int(sh.hold) * World.SCOOPS_PER_CRATE
			var lfly := float(sh.pace) * loop
			var lcost := mid(st, p, "fuel") * float(c.fuel_per_unit) * loop \
				+ mid(st, p, "parts") * (float(c.parts_per_hour) * lfly / 3600.0 + float(c.cut_wear) * int(sh.hold))
			var lsale := float(walk(st, p, "ore", int(sh.hold), true).total)
			out.append({"field": f, "to": p, "crates": crates, "sale": sale, "cost": fuel + parts, "net": net, "secs": secs,
				"rate": (lsale - lcost) / (lfly + full + float(sh.dwell)) * 3600.0, "lnet": lsale - lcost,
				"keep": (mid(st, from, "fuel") * float(c.fuel_per_unit) * there + mid(st, p, "parts") * float(c.parts_per_hour) * float(sh.pace) * there / 3600.0) * RESERVE})
	out.sort_custom(func(a, b): return float(a.rate) > float(b.rate))
	return out

## Where her robot captain takes the ore from the field she's on ("" if
## nowhere wants it).
static func sell_ore(st: Dictionary, id: String, field: String, v: int) -> String:
	var d := digs(st, id, field, v)
	return String(d[0].to) if not d.is_empty() else ""

## Does she load for voyage v now? World ships always do. A player's captain
## looks down every lane (lanes) and sails if a round trip should cover her
## upkeep, if there's a better port to move on to (move_on), or if a hand has
## signed on; if not he waits an hour and looks again.
##
## None of that while her owner captains her (World.held): then she lies in
## port till they cast off.
static func _sails(st: Dictionary, id: String, v: int, at: int) -> bool:
	if not World.captained(id):
		return true
	var rt: Dictionary = World.fleet[id]
	if World.held(id):
		rt.get_or_add("wait", {})[str(v)] = HELD
		return false
	var vt := World.voyage_times(id, v)
	if World.is_field(vt.from):
		# out on a field, her robot captain lets her fill her hold, then takes
		# the ore where it sells best
		var sell := sell_ore(st, id, vt.from, v)
		if sell != "" and sell != vt.to:
			World.reroute(id, v, sell)
		var ds := int(World.voyage_times(id, v).dwell_start)
		rt.get_or_add("wait", {})[str(v)] = maxi(1, maxi(World.full_at(id, v), at) - ds)
		return true
	_clear_hold(st, id, vt.from, at)
	if rt.get("aboard", {}).has(str(v)):
		return true
	if World.work(id) == "mine":
		# standing orders to mine (Tim, 19 Dec 2026: "you're a miner, go
		# mine"): she goes mining while a run pays, and otherwise waits and
		# looks again; she doesn't trade
		var d := digs(st, id, vt.from)
		if not d.is_empty() and float(d[0].rate) > 0.0 and float(books(st, id).purse) >= float(d[0].keep):
			if String(d[0].field) != vt.to:
				World.reroute(id, v, String(d[0].field))
			return true
		rt.get_or_add("wait", {})[str(v)] = World.waited(id, v) + CHECK
		return false
	var to := pick_lane(lanes(st, id, vt.from), vt.to)
	if to == "" and not broke(st, id, vt.from):
		to = move_on(st, id, vt.from).get("to", "")
	if to != "":
		if to != vt.to:
			World.reroute(id, v, to)
		return true
	rt.get_or_add("wait", {})[str(v)] = World.waited(id, v) + CHECK
	return false

## A ship has docked for voyage v: her captain fills her hold with whatever
## earns most where she's bound, bought here at today's prices: a hand's ship
## pays from her purse, keeping back the crossing's fuel and parts.
static func _assign(st: Dictionary, id: String, v: int, at: int) -> void:
	if World.is_miner(id) and not World.captained(id):
		return    # the world's miners carry their own ore home, not freight
	var vt := World.voyage_times(id, v)
	var a: String = vt.from
	var b: String = vt.to
	if World.is_field(a) or World.is_field(b):
		return    # no market on a field: a mining run carries no freight
	var sh: Dictionary = World.SHIPS[id]
	var books_ := books(st, id)
	var keep := ceili(crossing_cost(st, a, b, float(sh.leg)) * RESERVE) if World.captained(id) else 0
	var got := best_load(st, a, b, hold(id), int(sh.leg) + int(sh.dwell), 0.0, float(int(books_.purse) - keep) if World.captained(id) else INF)
	for g in got.load:
		var w := _afford(st, a, g, int(got.load[g]), int(books_.purse) - keep) if World.captained(id) else walk(st, a, g, int(got.load[g]), false)
		if int(w.qty) <= 0:
			continue
		note(st, id, "cargo", -_pay(books_, id, int(w.total)), at, {"g": g, "q": int(w.qty), "p": a})
		var cid := "C%d" % int(st.next)
		st.next = int(st.next) + 1
		st.contracts[cid] = {"id": cid, "from": a, "to": b, "good": g, "qty": int(w.qty), "ship": id, "voyage": v,
			"state": "assigned", "t": at, "owner": sh.owner, "paid": int(w.total)}
		st.rows[a][g].reserved = int(st.rows[a][g].reserved) + int(w.qty)
		books(st, id).goods = int(books(st, id).goods) + int(w.total)

## She casts off: her freight leaves the warehouse, and she takes fuel for
## the crossing ahead (a miner, for the round trip, at her port).
static func _load(st: Dictionary, id: String, v: int) -> void:
	for cid in _ids_for(st, id, v):
		var c: Dictionary = st.contracts[cid]
		if c.state != "assigned":
			continue
		var r: Dictionary = st.rows[c.from][c.good]
		r.reserved = int(r.reserved) - int(c.qty)
		r.stock = int(r.stock) - int(c.qty)
		c.state = "loaded"
	var a: String = World.voyage_times(id, v).from
	if World.is_field(a):
		if World.captained(id):
			_off_field(st, id, v)
		return
	World.fleet.get(id, {}).erase("pend")
	var units := float(cfg().fuel_per_unit) * World.path_length(World.voyage_path(id, v)) * (2 if World.is_miner(id) and not World.captained(id) else 1)
	var milli := _from_locker(st, id, "fuel", roundi(units * 1000.0))
	var b := books(st, id)
	var fuel := _pay(b, id, roundi(milli / 1000.0 * mid(st, a, "fuel")))
	b.fuel = int(b.fuel) + fuel
	note(st, id, "fuel", -fuel, int(World.voyage_times(id, v).depart), {"p": a})
	_burn(st, a, "fuel", milli)

## A hand's ship leaves a field (Tim, 17 Dec 2026: ore sold wherever it's
## wanted): every whole crate she cut goes into her hold as her own cargo,
## at no cost but the parts her cutters wear (cut_wear a crate), for her captain
## to sell at any port; and her lockers give the fuel for the run to it,
## what they lack from a tender at the nearest port's price.
static func _off_field(st: Dictionary, id: String, v: int) -> void:
	var vt := World.voyage_times(id, v)
	var n := World.ore_cut(id, v)
	if n > 0:
		# every crate cut wears her cutters and grapples (cfg cut_wear: parts a
		# crate), from her lockers, the rest from a tender at the nearest port's price
		var worn := _from_locker(st, id, "parts", roundi(float(cfg().cut_wear) * n * 1000.0))
		var bill := _pay(books(st, id), id, roundi(worn / 1000.0 * mid(st, vt.from, "parts")))
		books(st, id).spent = int(books(st, id).spent) + bill
		note(st, id, "parts", -bill, int(vt.depart), {"p": World.field_port(vt.from)})
		_burn(st, vt.from, "parts", worn)
		var c: Dictionary = aboard(st, id).cargo
		var was: Dictionary = c.get("ore", {"qty": 0, "paid": 0})
		c.ore = {"qty": int(was.qty) + n, "paid": int(was.paid), "owed": int(was.get("owed", 0))}
		books(st, id).mined = int(books(st, id).get("mined", 0)) + n
	var units := float(cfg().fuel_per_unit) * World.path_length(World.voyage_path(id, v))
	var milli := _from_locker(st, id, "fuel", roundi(units * 1000.0))
	var b := books(st, id)
	var fuel := _pay(b, id, roundi(milli / 1000.0 * mid(st, vt.from, "fuel")))
	b.fuel = int(b.fuel) + fuel
	if fuel > 0:
		note(st, id, "fuel", -fuel, int(vt.depart), {"p": World.field_port(vt.from)})
	_burn(st, vt.from, "fuel", milli)

## Take thousandths of a unit off a port's shelf; whole ones leave the stock.
static func _burn(st: Dictionary, port: String, good: String, milli: int) -> void:
	if World.is_field(port):
		port = World.field_port(port)
	var r: Dictionary = st.rows[port][good]
	r.took = int(r.took) + milli
	var key := "%s:s:%s" % [port, good]
	var a := int(st.acc.get(key, 0)) + milli
	st.acc[key] = a % 1000
	var n := mini(a / 1000, maxi(0, available(st, port, good)))
	if n > 0:
		r.stock = int(r.stock) - n
		st.tally[good].burned = int(st.tally[good].burned) + n

## She docks: she sells her freight at today's prices, replaces the parts the
## crossing wore out (by the hours really flown, so a crossing hands made
## shorter costs her less), and closes the crossing in her books. A miner does
## this home from a field: the shed takes all her ore up to its target, then
## less in a straight line to none at capacity.
static func _deliver(st: Dictionary, id: String, v: int, at: int) -> void:
	var vt := World.voyage_times(id, v)
	Missions.arrived(st, id, vt, at)    # a packet aboard for here is paid for
	var flown := int(vt.arrive) - int(vt.depart)
	if World.is_field(vt.to):
		if World.captained(id):    # her parts are counted when she next docks
			books(st, id).fly = int(books(st, id).get("fly", 0)) + flown
		return
	var sold := 0
	if World.captained(id):
		flown += int(books(st, id).get("fly", 0))
		books(st, id).erase("fly")
	if World.is_miner(id) and not World.captained(id):
		var out := World.voyage_times(id, v - 1)
		flown += int(out.arrive) - int(out.depart)
		var tg := target(st, vt.to, "ore")
		var cap := capacity(st, vt.to, "ore")
		var s := stock(st, vt.to, "ore")
		var n := int(World.SHIPS[id].hold)
		if s > tg:
			n = n * maxi(0, cap - s) / maxi(1, cap - tg)
		n = maxi(0, mini(n, cap - s))
		sold = _sell(st, vt.to, "ore", n)
		st.tally.ore.made = int(st.tally.ore.made) + n
		st.tally.ore["mined"] = int(st.tally.ore.get("mined", 0)) + n
	for cid in _ids_for(st, id, v):
		var c: Dictionary = st.contracts[cid]
		if c.state == "delivered":
			continue
		if c.state == "assigned":    # never loaded (cannot happen in order; kept safe)
			st.rows[c.from][c.good].reserved = int(st.rows[c.from][c.good].reserved) - int(c.qty)
			st.rows[c.from][c.good].stock = stock(st, c.from, c.good) - int(c.qty)
		sold += _sell(st, c.to, c.good, int(c.qty))
		c.state = "delivered"
		c.done = at
	var worn := _from_locker(st, id, "parts", roundi(float(cfg().parts_per_hour) * flown / 3.6))
	var b := books(st, id)
	var parts := roundi(worn / 1000.0 * mid(st, vt.to, "parts"))
	if World.captained(id):
		var got := maxi(0, sold - int(b.get("owed", 0)))
		b.purse = int(b.purse) + got
		b.erase("owed")
		note(st, id, "sale", got, at, {"g": "", "p": vt.to})
		parts = _pay(b, id, parts)
		note(st, id, "parts", -parts, at, {"p": vt.to})
	_burn(st, vt.to, "parts", worn)
	var spent := int(b.goods) + int(b.fuel) + parts
	if sold != 0 or spent != 0:    # her owner's own trades are logged as they're made
		_log(b, {"t": at, "from": vt.from, "to": vt.to, "sold": sold, "goods": int(b.goods), "fuel": int(b.fuel),
			"parts": parts, "net": sold - spent})
	b.trips = int(b.trips) + 1
	b.sold = int(b.sold) + sold
	b.spent = int(b.spent) + spent
	b.goods = 0
	b.fuel = 0
	if not World.captained(id):
		_purse(b, id, sold - spent)
	for cid in st.contracts.keys():
		var c: Dictionary = st.contracts[cid]
		if c.state == "delivered" and int(c.get("done", at)) < at - KEEP_DELIVERED:
			st.contracts.erase(cid)

## A ship's crates go into the warehouse, each at the price it finds. It
## always takes them (past twice its target, at the lowest price).
static func _sell(st: Dictionary, port: String, good: String, qty: int) -> int:
	var a := available(st, port, good)
	var total := 0.0
	for i in qty:
		total += mid(st, port, good, a + i)
	st.rows[port][good].stock = stock(st, port, good) + qty
	return floori(total * (1.0 - float(cfg().spread)))

static func _ids_for(st: Dictionary, id: String, v: int) -> Array:
	var out := []
	for cid in st.contracts:
		var c: Dictionary = st.contracts[cid]
		if c.ship == id and int(c.voyage) == v:
			out.append(cid)
	out.sort_custom(func(x, y): return int(str(x).substr(1)) < int(str(y).substr(1)))
	return out

## A voyage's freight: [{id, good, qty, from, to, state}].
static func cargo(st: Dictionary, id: String, v: int) -> Array:
	var out := []
	for cid in _ids_for(st, id, v):
		out.append(st.contracts[cid].duplicate())
	return out

# --- her owner as captain ----------------------------------------------------------
# Tim (16 Dec 2026): "The gameplay is the captaining." The owner buys and
# sells her cargo port by port, keeps her lockers in fuel and parts, and
# casts off when they like. Her purse pays for all of it as it's bought and
# never goes below zero (Tim, 16 Dec); her owner funds it, and takes from it.

## What's aboard that her owner bought: {cargo: {good: {qty, paid}}, fuel,
## parts (thousandths of a crate in her lockers)}.
static func aboard(st: Dictionary, id: String) -> Dictionary:
	var all: Dictionary = st.get_or_add("holds", {})
	if not all.has(id):
		all[id] = {"cargo": {}, "fuel": 0, "parts": 0}
	return all[id]

static func crates_aboard(st: Dictionary, id: String) -> int:
	var n := 0
	var c: Dictionary = aboard(st, id).cargo
	for g in c:
		n += int(c[g].qty)
	return n

# --- her register --------------------------------------------------------------
# Tim (16 Dec 2026): a running register of every move of her purse, a P/L
# for her since it was last reset, and a reset, so a captain can see how she
# makes (or loses) money. Kinds: sale, cargo (bought), refund (cargo money
# back when she stays), fuel, parts, wages (hands' pay), teleport, away (what
# her robot captain made while the world was skipped ahead: an estimate),
# fund and take (her owner's money in and out: not profit or loss).

const PL_KINDS := ["sale", "cargo", "refund", "fuel", "parts", "wages", "teleport", "away", "mission"]

## Her register: {since, start (purse then), aboard (cargo aboard then, at
## cost), lines: [{t, k, n (signed CR), bal (purse after), g, q, p}] newest
## last, pl: {kind: CR since}}. Opened now if she hasn't one.
static func register(st: Dictionary, id: String, t := -1) -> Dictionary:
	var b := books(st, id)
	if not b.has("reg"):
		b.reg = {"since": int(st.t) if t < 0 else t, "start": int(b.purse), "aboard": cargo_cost(st, id), "lines": [], "pl": {}}
	return b.reg

## A move of n CR in or out of her purse (already made), into her register.
## Like moves close together (a crate at a time) make one line.
static func note(st: Dictionary, id: String, k: String, n: int, t: int, x := {}) -> void:
	if n == 0 or not World.captained(id) or not World.SHIPS.has(id):
		return
	var fresh_ := not books(st, id).has("reg")
	var r := register(st, id, t)
	if fresh_:
		r.start = int(r.start) - n    # it opened after this move
	var bal := int(books(st, id).purse)
	r.pl[k] = int(r.pl.get(k, 0)) + n
	var lines: Array = r.lines
	var last: Dictionary = lines[-1] if not lines.is_empty() else {}
	if not last.is_empty() and last.k == k and t - int(last.t) < 300 and (n > 0) == (int(last.n) > 0) \
			and last.get("g", "") == x.get("g", "") and last.get("p", "") == x.get("p", ""):
		last.n = int(last.n) + n
		last.bal = bal
		last.t = t
		if x.has("q"):
			last.q = int(last.get("q", 0)) + int(x.q)
		return
	var e := {"t": t, "k": k, "n": n, "bal": bal}
	e.merge(x)
	lines.append(e)
	while lines.size() > REG:
		lines.pop_front()

## Start her register again from now: nothing in it, her P/L at zero.
static func reset_register(st: Dictionary, id: String, t: int) -> void:
	books(st, id).erase("reg")
	register(st, id, t)

## What the cargo she carries cost her: her owner's crates, and what her
## robot captain has bought for this crossing.
static func cargo_cost(st: Dictionary, id: String) -> int:
	var n := int(books(st, id).goods)
	if st.get("holds", {}).has(id):
		var c: Dictionary = aboard(st, id).cargo
		for g in c:
			n += int(c[g].paid)
	return n

## Her P/L since the register opened (Tim, 17 Dec: a true P/L, her owner's
## money in and out is no part of it): {sales, cogs (what the crates she sold
## cost her, as a negative: cargo bought less what's still aboard, plus what
## was aboard when it opened), away, margin (sales + cogs + away), fuel, parts,
## wages, teleport, running (those four), missions, other (other income:
## missions so far), profit, and for the purse: cargo
## (bought, net of refunds), stock (change in cargo aboard at cost), cash,
## fund, take, start, purse; since, days}.
static func statement(st: Dictionary, id: String, t: int) -> Dictionary:
	var r := register(st, id, t)
	var pl: Dictionary = r.pl
	var out := {"sales": int(pl.get("sale", 0)), "cargo": int(pl.get("cargo", 0)) + int(pl.get("refund", 0)),
		"fuel": int(pl.get("fuel", 0)), "parts": int(pl.get("parts", 0)), "wages": int(pl.get("wages", 0)),
		"teleport": int(pl.get("teleport", 0)), "away": int(pl.get("away", 0)),
		"missions": int(pl.get("mission", 0)),
		"fund": int(pl.get("fund", 0)), "take": int(pl.get("take", 0)),
		"start": int(r.start), "purse": int(books(st, id).purse), "since": int(r.since),
		"days": maxf(0.0, float(t - int(r.since)) / 86400.0)}
	var cash := 0
	for k in PL_KINDS:
		cash += int(pl.get(k, 0))
	out.cash = cash
	out.stock = cargo_cost(st, id) - int(r.aboard)
	out.cogs = int(out.cargo) + int(out.stock)
	out.margin = int(out.sales) + int(out.cogs) + int(out.away)
	out.running = int(out.fuel) + int(out.parts) + int(out.wages) + int(out.teleport)
	out.other = int(out.missions)    # other income (Tim, 17 Dec: its own section)
	out.profit = int(out.margin) + int(out.running) + int(out.other)
	return out

static func _log(b: Dictionary, e: Dictionary) -> void:
	b.log.append(e)
	while b.log.size() > LOG:
		b.log.pop_front()

## Take thousandths of a crate from her lockers; returns what they couldn't
## cover, to be bought at the port.
static func _from_locker(st: Dictionary, id: String, g: String, milli: int) -> int:
	if not st.get("holds", {}).has(id):
		return milli
	var h := aboard(st, id)
	var n := mini(milli, int(h[g]))
	h[g] = int(h[g]) - n
	return milli - n

## Crates her owner has just bought or sold join what's to be moved.
static func _to_move(id: String, good: String, n: int, t: int) -> void:
	var p := World.pending(id, t)
	var left := int(p.n)
	World.fleet[id].pend = {"n": left + n, "of": (int(p.of) if left > 0 else 0) + n, "good": good, "t": t}

## The most of qty crates this much money buys here: {qty, total}.
static func _afford(st: Dictionary, port: String, good: String, qty: int, money: int) -> Dictionary:
	var w := walk(st, port, good, qty, false)
	while int(w.qty) > 0 and int(w.total) > money:
		w = walk(st, port, good, int(w.qty) - 1, false)
	return w

static func buy_cargo(st: Dictionary, id: String, port: String, good: String, qty: int, t: int) -> Dictionary:
	var room := hold(id) - crates_aboard(st, id)
	if room <= 0:
		return {"ok": false, "why": "Her hold is full."}
	var b := books(st, id)
	var n := mini(qty, room)
	var w := _afford(st, port, good, n, int(b.purse))
	if int(w.qty) <= 0 and int(walk(st, port, good, 1, false).qty) > 0:
		return {"ok": false, "why": "Her purse won't stretch to that. Add funds."}
	var r := trade(st, port, good, int(w.qty) if int(w.qty) > 0 else n, false)
	if not r.ok:
		return r
	note(st, id, "cargo", -_pay(b, id, int(r.total)), t, {"g": good, "q": int(r.qty), "p": port})
	var c: Dictionary = aboard(st, id).cargo
	var was: Dictionary = c.get(good, {"qty": 0, "paid": 0})
	c[good] = {"qty": int(was.qty) + int(r.qty), "paid": int(was.paid) + int(r.total), "owed": int(was.get("owed", 0))}
	_to_move(id, good, int(r.qty), t)
	return r

## Sell crates: her purse takes the lot.
static func sell_cargo(st: Dictionary, id: String, port: String, good: String, qty: int, t: int) -> Dictionary:
	var c: Dictionary = aboard(st, id).cargo
	if not c.has(good):
		return {"ok": false, "why": "None aboard."}
	var have := int(c[good].qty)
	var r := trade(st, port, good, mini(qty, have), true)
	if not r.ok:
		return r
	r.made = _sold(st, id, port, good, int(r.qty), int(r.total), t)
	_to_move(id, good, int(r.qty), t)
	return r

static func _sold(st: Dictionary, id: String, port: String, good: String, n: int, total: int, t: int) -> int:
	var c: Dictionary = aboard(st, id).cargo
	var have := int(c[good].qty)
	var bill := int(c[good].paid) if n == have else roundi(float(c[good].paid) * n / have)
	var owed := mini(total, int(c[good].get("owed", 0)))    # only on crates from before she paid up front
	var b := books(st, id)
	b.sold = int(b.sold) + total
	b.spent = int(b.spent) + bill
	b.purse = int(b.purse) + total - owed
	note(st, id, "sale", total - owed, t, {"g": good, "q": n, "p": port})    # before they leave her hold, should it open her register
	if n == have:
		c.erase(good)
	else:
		c[good] = {"qty": have - n, "paid": int(c[good].paid) - bill, "owed": int(c[good].get("owed", 0)) - owed}
	var last: Dictionary = b.log[-1] if not b.log.is_empty() else {}
	if last.get("sale", "") == good and last.to == port and t - int(last.t) < CHECK:
		last.qty = int(last.qty) + n    # more of the same sale
		last.net = int(last.net) + total - bill
	else:
		_log(b, {"t": t, "sale": good, "qty": n, "to": port, "net": total - bill})
	return total - bill

## A robot captain takes over: whatever her owner had in the hold is sold.
static func _clear_hold(st: Dictionary, id: String, port: String, t: int) -> void:
	if not st.get("holds", {}).has(id):
		return
	for g in aboard(st, id).cargo.keys():
		var n := int(aboard(st, id).cargo[g].qty)
		_sold(st, id, port, g, n, _sell(st, port, g, n), t)

## A crate of fuel or parts for her lockers, out of her purse.
static func buy_supplies(st: Dictionary, id: String, port: String, good: String) -> Dictionary:
	var h := aboard(st, id)
	if int(h[good]) > (LOCKER - 1) * 1000:
		return {"ok": false, "why": "That locker's full."}
	var w := walk(st, port, good, 1, false)
	if int(w.qty) <= 0:
		return {"ok": false, "why": "None to spare here."}
	var b := books(st, id)
	if int(b.purse) < int(w.total):
		return {"ok": false, "why": "Her purse won't stretch to that. Add funds."}
	trade(st, port, good, 1, false)
	st.tally[good].burned = int(st.tally[good].burned) + 1
	st.rows[port][good].took = int(st.rows[port][good].took) + 1000
	h[good] = int(h[good]) + 1000
	b.spent = int(b.spent) + int(w.total)
	note(st, id, good, -_pay(b, id, int(w.total)), int(st.t), {"q": 1, "p": port})
	return {"ok": true, "qty": 1, "total": w.total}

## What a crossing takes out of her lockers with robots alone (thousandths):
## one lane, or the shortest chain of them to a port further off.
static func needs(id: String, a: String, b: String) -> Dictionary:
	var d := World.lane_length(a, b) if World.has_lane(a, b) else World.path_length(World.shortest_path(a, b))
	return {"fuel": roundi(float(cfg().fuel_per_unit) * d * 1000.0),
		"parts": roundi(float(cfg().parts_per_hour) * roundi(float(World.SHIPS[id].pace) * d) / 3.6)}

## The best crossing a captain could make from a to b today, robots alone:
## {net (after fuel and parts), secs, load: {good: crates}}, with this much
## money for cargo.
static func crossing(st: Dictionary, id: String, a: String, b: String, money := INF) -> Dictionary:
	var secs := roundi(float(World.SHIPS[id].pace) * World.lane_length(a, b)) + int(World.SHIPS[id].dwell)
	var got := best_load(st, a, b, hold(id), secs, 0.0, money)
	var need := needs(id, a, b)
	var v := -int(need.fuel) / 1000.0 * mid(st, a, "fuel") - int(need.parts) / 1000.0 * mid(st, b, "parts")
	for g in got.load:
		v += int(walk(st, b, g, int(got.load[g]), true).total) - int(walk(st, a, g, int(got.load[g]), false).total)
	return {"net": v, "secs": float(secs), "load": got.load}

## Which supply she's short of for a crossing ("" if none). A port with none
## to spare can't strand her: the dock finds her enough, and bills her purse
## as far as it goes.
static func short_of(st: Dictionary, id: String, a: String, b: String) -> String:
	if World.is_field(a):
		return ""    # nothing to buy out here: a tender bills her purse for what her lockers lack
	var need := needs(id, a, b)
	for g in need:
		# a long course can take more than her lockers hold: full ones will do
		# (no room for another crate), and the rest is bought as it's used
		var has := int(aboard(st, id)[g])
		if has < int(need[g]) and has <= (LOCKER - 1) * 1000 and int(walk(st, a, g, 1, false).qty) > 0:
			return g
	return ""

## Her owner casts off from port for `to`: she goes as soon as what's still
## to be moved is moved.
static func cast_off(st: Dictionary, id: String, v: int, to: String, t: int) -> void:
	var rt: Dictionary = World.fleet[id]
	if World.voyage_times(id, v).to != to:
		World.reroute(id, v, to)
	var p := World.pending(id, t)
	var w := t - int(World.voyage_times(id, v).dwell_start)
	rt.get_or_add("wait", {})[str(v)] = maxi(1, w) if World.is_field(World.voyage_times(id, v).from) else w
	rt.get_or_add("load", {})[str(v)] = {"n": int(p.n), "good": p.good}
	rt.erase("pend")
	if World.is_field(to):
		# she'll fill what room her hold has (her cargo stays aboard)
		rt.get_or_add("dig", {})[str(v + 1)] = room_to_dig(st, id, v) * World.SCOOPS_PER_CRATE
	_cursor(st, id).assign = v
	_wake(st, t)

## Crates of room she'll have for ore after voyage v: her hold, less what's
## aboard and what she's cutting now, if she's on a field.
static func room_to_dig(st: Dictionary, id: String, v: int) -> int:
	var cut := World.ore_cut(id, v) if World.is_field(World.voyage_times(id, v).from) else 0
	return maxi(0, int(World.SHIPS[id].get("hold", 0)) - crates_aboard(st, id) - cut)

## Back to lying in port, if she hasn't sailed: what her captain booked goes
## back on the shelf.
static func stay(st: Dictionary, id: String, v: int, t: int) -> void:
	var rt: Dictionary = World.fleet[id]
	var left := int(World.turnaround(id, v, t).left)
	if rt.get("load", {}).has(str(v)):
		var l: Dictionary = rt.load[str(v)]
		if left > 0:
			rt.pend = {"n": left, "of": maxi(left, int(l.n)), "good": l.good, "t": t}
		rt.load.erase(str(v))
	for cid in _ids_for(st, id, v):
		var c: Dictionary = st.contracts[cid]
		st.rows[c.from][c.good].reserved = int(st.rows[c.from][c.good].reserved) - int(c.qty)
		st.contracts.erase(cid)
	var b := books(st, id)
	var back := maxi(0, int(b.goods) - int(b.get("owed", 0)))
	b.purse = int(b.purse) + back    # her money back
	note(st, id, "refund", back, t)    # while it's still aboard, should it open her register
	b.goods = 0
	b.erase("owed")
	var ev: Array = rt.get("ev", {}).get(str(v), [])
	if not ev.is_empty():
		rt.ev[str(v)] = ev.filter(func(e): return String(e.station) != "cargo")
	_cursor(st, id).assign = v - 1
	rt.get_or_add("wait", {})[str(v)] = HELD

## Her owner's been away long enough: her robot captain has her, from now if
## she's lying in port, else when she docks.
static func _hand_over(st: Dictionary, id: String, t: int) -> void:
	if World.SHIPS[id].get("orders", "") != "route":
		reset_register(st, id, t)    # so you can see how he did (Tim, 17 Dec)
	World.SHIPS[id].orders = "route"
	World.SHIPS[id].erase("plan")    # he goes his own way
	var v := int(_cursor(st, id).assign) + 1
	var ds := int(World.voyage_times(id, v).dwell_start)
	if ds <= t:
		World.fleet[id].erase("pend")
		World.fleet[id].get_or_add("wait", {})[str(v)] = t - ds

## A robot captain takes her from port, first lane to `to` if it pays.
static func start_route(st: Dictionary, id: String, v: int, to: String, t: int) -> void:
	if World.voyage_times(id, v).to != to:
		World.reroute(id, v, to)
	World.fleet[id].erase("pend")
	World.fleet[id].get_or_add("wait", {})[str(v)] = t - int(World.voyage_times(id, v).dwell_start)
	_wake(st, t)

## Orders given this second are carried out this second.
static func _wake(st: Dictionary, t: int) -> void:
	st.t = mini(int(st.t), t - 1)
	advance(st, t)

# --- prices ---------------------------------------------------------------------

## The warehouse's middle price: the normal one, moved up to SWING either way
## as stock runs from nothing to twice its target.
static func mid(st: Dictionary, port: String, good: String, avail := -1e9) -> float:
	if World.is_field(port):
		port = World.field_port(port)    # out on a field: a tender's prices, from the nearest port
	var a := float(available(st, port, good)) if avail <= -1e9 else avail
	return norm(port, good) * (1.0 + float(cfg().swing) * clampf(1.0 - a / float(target(st, port, good)), -1.0, 1.0))

## {buy (the warehouse sells to you at), sell (buys from you at), stock,
## word, target}.
static func quote(st: Dictionary, port: String, good: String) -> Dictionary:
	if World.is_field(port):
		port = World.field_port(port)    # out on a field: the nearest port's prices
	var m := mid(st, port, good)
	var sp := float(cfg().spread)
	return {"good": good, "name": good_name(good), "buy": maxi(1, ceili(m * (1.0 + sp))),
		"sell": maxi(1, floori(m * (1.0 - sp))), "stock": available(st, port, good),
		"word": word(st, port, good), "from": source(good)}

## Stock in a word, against target.
static func word(st: Dictionary, port: String, good: String) -> String:
	var f := float(available(st, port, good)) / float(target(st, port, good))
	if f < 0.3:
		return "scarce"
	if f < 0.8:
		return "short"
	if f < 1.3:
		return "steady"
	if f < 2.0:
		return "plenty"
	return "glut"

## Price of a trade walked unit by unit along the curve (a big sale moves
## the price as it goes). you_sell: the warehouse buys. Stops where the
## warehouse won't go further (its protected quarter, or capacity).
## {qty (units that would trade), total}
static func walk(st: Dictionary, port: String, good: String, qty: int, you_sell: bool) -> Dictionary:
	var a := available(st, port, good)
	var cap := capacity(st, port, good)
	var keep := ceili(float(target(st, port, good)) / 4.0)
	var sp := float(cfg().spread)
	var total := 0.0
	var n := 0
	for i in qty:
		if you_sell and stock(st, port, good) + n >= cap:
			break
		if not you_sell and a <= keep:
			break
		total += mid(st, port, good, a) * (1.0 - sp if you_sell else 1.0 + sp)
		a += 1 if you_sell else -1
		n += 1
	return {"qty": n, "total": floori(total) if you_sell else ceili(total)}

## Commit a trade (atomic against this state). {ok, qty, total, why}
static func trade(st: Dictionary, port: String, good: String, qty: int, you_sell: bool) -> Dictionary:
	var w := walk(st, port, good, qty, you_sell)
	if int(w.qty) <= 0:
		return {"ok": false, "qty": 0, "total": 0,
			"why": "The warehouse is full of %s." % good_name(good).to_lower() if you_sell else "None to spare."}
	var d := int(w.qty) if you_sell else -int(w.qty)
	st.rows[port][good].stock = stock(st, port, good) + d
	return {"ok": true, "qty": w.qty, "total": w.total}

# --- the Exchange -----------------------------------------------------------------

## The three counter rows: the port's export, its worst shortage and its
## next contracted departure. {export: quote, short: quote or {}, next:
## {ship, to, depart, goods: [[good, qty]]} or {}}
static func exchange(st: Dictionary, port: String, t: int) -> Dictionary:
	var out := {"export": {}, "short": {}, "next": {}}
	var best := -1.0
	for w in cfg().ports[port].works:
		var g: String = w.out
		var f := float(available(st, port, g)) / float(target(st, port, g))
		if f > best:
			best = f
			out.export = quote(st, port, g)
	var worst := 99.0
	for g in goods():
		if not _consumes(port, g) or makes(port, g):
			continue
		var f := float(available(st, port, g)) / float(target(st, port, g))
		if f < worst:
			worst = f
			out.short = quote(st, port, g)
	var nxt := {}
	for cid in st.contracts:
		var c: Dictionary = st.contracts[cid]
		if c.from != port or c.state != "assigned":
			continue
		var dep := int(World.voyage_times(c.ship, int(c.voyage)).depart)
		if dep < t:
			continue
		if nxt.is_empty() or dep < int(nxt.depart) or (dep == int(nxt.depart) and c.ship == nxt.ship):
			if nxt.is_empty() or c.ship != nxt.ship:
				nxt = {"ship": c.ship, "to": c.to, "depart": dep, "goods": []}
			nxt.goods.append([c.good, int(c.qty)])
	out.next = nxt
	return out

# --- named crates ------------------------------------------------------------------

## The goods in a turnaround, crate by crate in the order they're worked:
## the unloading half is what her last voyage carried in (then mail), the
## loading half is this voyage's contracts (then ship's stores).
## [[good, count]] in order; "mail" and "stores" pad the halves.
static func sequence(st: Dictionary, id: String, v: int) -> Array:
	var un := unload_size(id)
	var out := []
	var n := 0
	if World.is_miner(id):
		n = mini(int(World.SHIPS[id].hold), un)
		out.append(["ore", n])
	for c in cargo(st, id, v - 1):
		var q := mini(int(c.qty), un - n)
		if q > 0:
			out.append([c.good, q])
			n += q
	if un - n > 0:
		out.append(["mail", un - n])
	var ld := hold(id)
	n = 0
	for c in cargo(st, id, v):
		var q := mini(int(c.qty), ld - n)
		if q > 0:
			out.append([c.good, q])
			n += q
	if ld - n > 0:
		out.append(["stores", ld - n])
	return out

## The goods on crates from..from+n of a turnaround: {good: count}.
static func name_crates(st: Dictionary, id: String, v: int, from: int, n: int) -> Dictionary:
	var out := {}
	if World.captained(id) and World.held(id):
		var rt: Dictionary = World.fleet[id]
		var p: Dictionary = rt.get("load", {}).get(str(v), rt.get("pend", {}))
		return {p.good: n} if p.has("good") and String(p.good) != "" else {}
	var i := 0
	for s in sequence(st, id, v):
		var lo := maxi(i, from)
		var hi := mini(i + int(s[1]), from + n)
		if hi > lo:
			out[s[0]] = int(out.get(s[0], 0)) + hi - lo
		i += int(s[1])
	return out
