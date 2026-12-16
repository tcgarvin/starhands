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
## A world ship loads whatever earns most at the far end, if the gap in price
## is worth a robot's haul. Freight is held as contracts: reserved at the
## origin when she docks, loaded when she casts off, sold when she arrives.
## Each step settles once, by voyage cursor, so replaying the same span in
## one go or in pieces gives the same state.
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
## used, burned}}}

const TICK := 3600                 # galaxy seconds per settlement
const PER_DAY := 24                # ticks per galaxy day
const MAX_CATCHUP := 7 * 86400     # a longer absence replays only the last week
const WARMUP := 14 * 86400         # a fresh economy starts two weeks back, so it has settled in
const KEEP_DELIVERED := 86400      # receipts kept this long
const LOT := 5                     # crates a captain weighs up at a time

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
	for id in World.SHIPS:
		var sh: Dictionary = World.SHIPS[id]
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
		"cursor": {}, "tally": {}}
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
	var best: int = World.EPOCH + (int(st.k) + 2) * TICK
	for id in World.SHIPS:
		var c := _cursor(st, id)
		best = mini(best, int(World.voyage_times(id, int(c.assign) + 1).dwell_start))
		best = mini(best, int(World.voyage_times(id, int(c.load) + 1).depart))
		best = mini(best, int(World.voyage_times(id, int(c.deliver) + 1).arrive))
	return best

# --- stepping -------------------------------------------------------------------

## Settle everything due up to galaxy time t, in time order.
static func advance(st: Dictionary, t: int) -> void:
	if t <= int(st.t):
		return
	if t - int(st.t) > MAX_CATCHUP:
		_skip(st, t - MAX_CATCHUP)
	var ev := []
	for id in World.SHIPS:
		var c := _cursor(st, id)
		for kind in [["deliver", "arrive", 0], ["load", "depart", 2], ["assign", "dwell_start", 3]]:
			var v := int(c[kind[0]]) + 1
			while true:
				var at := int(World.voyage_times(id, v)[kind[1]])
				if at > t:
					break
				ev.append([at, kind[2], id, v, kind[0]])
				v += 1
	var k := int(st.k) + 1
	while World.EPOCH + (k + 1) * TICK <= t:
		ev.append([World.EPOCH + (k + 1) * TICK, 1, "", k, "tick"])
		k += 1
	ev.sort_custom(_before)
	for e in ev:
		match String(e[4]):
			"tick":
				_tick(st, int(e[3]))
				st.k = int(e[3])
			"deliver":
				_deliver(st, e[2], int(e[3]), int(e[0]))
				st.cursor[e[2]].deliver = int(e[3])
			"load":
				_load(st, e[2], int(e[3]))
				st.cursor[e[2]].load = int(e[3])
			"assign":
				_assign(st, e[2], int(e[3]), int(e[0]))
				st.cursor[e[2]].assign = int(e[3])
	st.t = t

static func _before(a: Array, b: Array) -> bool:
	if a[0] != b[0]:
		return a[0] < b[0]
	if a[1] != b[1]:
		return a[1] < b[1]
	if a[2] != b[2]:
		return str(a[2]) < str(b[2])
	return a[3] < b[3]

## A long absence: finish every voyage in hand (freight is never lost) and
## pick the clock up at `to`.
static func _skip(st: Dictionary, to: int) -> void:
	for id in st.contracts:
		var c: Dictionary = st.contracts[id]
		if c.state == "assigned":
			st.rows[c.from][c.good].reserved = int(st.rows[c.from][c.good].reserved) - int(c.qty)
			st.rows[c.from][c.good].stock = int(st.rows[c.from][c.good].stock) - int(c.qty)
		if c.state != "delivered":
			st.rows[c.to][c.good].stock = int(st.rows[c.to][c.good].stock) + int(c.qty)
			c.state = "delivered"
			c.done = to
	_reset_cursors(st, to)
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
## prices stand)}.
static func best_load(st: Dictionary, a: String, b: String, cap: int, secs: int, least := 0.0) -> Dictionary:
	var sp := float(cfg().spread)
	var here := {}
	var there := {}
	for g in goods():
		here[g] = float(available(st, a, g))
		there[g] = float(available(st, b, g) + inbound(st, b, g)) - eats(st, b, g) * secs / 86400.0
	var out := {"load": {}, "cost": 0.0, "sale": 0.0}
	while cap >= LOT:
		var pick := ""
		var most := least
		for g in goods():
			if here[g] - LOT < 0.25 * target(st, a, g) or there[g] > 2.2 * target(st, b, g):
				continue
			var gain := mid(st, b, g, there[g] + LOT / 2.0) * (1.0 - sp) - mid(st, a, g, here[g] - LOT / 2.0) * (1.0 + sp)
			if gain > most:
				most = gain
				pick = g
		if pick == "":
			break
		out.cost += LOT * mid(st, a, pick, here[pick] - LOT / 2.0) * (1.0 + sp)
		out.sale += LOT * mid(st, b, pick, there[pick] + LOT / 2.0) * (1.0 - sp)
		here[pick] -= LOT
		there[pick] += LOT
		cap -= LOT
		out.load[pick] = int(out.load.get(pick, 0)) + LOT
	return out

## What a robot ship's upkeep comes to on each crate hauled this far, at the
## usual load: a world ship won't carry for much less.
static func haul_cost(dist: float) -> float:
	var c := cfg()
	return _upkeep(book(), dist, dist * float(c.robot_pace)) / (float(c.robot_hold) * float(c.robot_load))

## The parts and fuel a crossing takes, at this port's prices today (Tim, 15
## Dec 2026: "just being covered in parts"; it covers ship and robots both).
static func upkeep(st: Dictionary, port: String, dist: float, secs: float) -> float:
	var c := cfg()
	return mid(st, port, "parts") * float(c.parts_per_hour) * secs / 3600.0 + mid(st, port, "fuel") * float(c.fuel_per_unit) * dist

## A ship has docked for voyage v: her captain fills her hold with whatever
## earns most where she's bound, as contracts.
static func _assign(st: Dictionary, id: String, v: int, at: int) -> void:
	if World.is_miner(id):
		return    # miners carry their own ore home, not freight
	var vt := World.voyage_times(id, v)
	var a: String = vt.from
	var b: String = vt.to
	var sh: Dictionary = World.SHIPS[id]
	var dist := World.path_length(World.shortest_path(a, b))
	var got := best_load(st, a, b, hold(id), int(sh.leg) + int(sh.dwell), haul_cost(dist) * float(cfg().carry_for))
	for g in got.load:
		var q := int(got.load[g])
		var cid := "C%d" % int(st.next)
		st.next = int(st.next) + 1
		st.contracts[cid] = {"id": cid, "from": a, "to": b, "good": g, "qty": q, "ship": id, "voyage": v,
			"state": "assigned", "t": at, "owner": sh.owner}
		st.rows[a][g].reserved = int(st.rows[a][g].reserved) + q

## She casts off: her freight leaves the warehouse, and she takes fuel for
## the crossing ahead and parts for the hours she's flown since she last did
## (so a crossing hands made shorter costs her less). A miner does both for
## the round trip, at her port.
static func _load(st: Dictionary, id: String, v: int) -> void:
	for cid in _ids_for(st, id, v):
		var c: Dictionary = st.contracts[cid]
		if c.state != "assigned":
			continue
		var r: Dictionary = st.rows[c.from][c.good]
		r.reserved = int(r.reserved) - int(c.qty)
		r.stock = int(r.stock) - int(c.qty)
		c.state = "loaded"
	var a: String = World.SHIPS[id].route[posmod(v, 2)]
	if World.is_field(a):
		return
	var legs := 2 if World.is_miner(id) else 1
	var flown := 0
	for k in range(v - legs, v):
		var vt := World.voyage_times(id, k)
		flown += int(vt.arrive) - int(vt.depart)
	_burn(st, a, "fuel", roundi(float(cfg().fuel_per_unit) * World.route_length(id) * legs * 1000.0))
	_burn(st, a, "parts", roundi(float(cfg().parts_per_hour) * flown / 3.6))

## Take thousandths of a unit off a port's shelf; whole ones leave the stock.
static func _burn(st: Dictionary, port: String, good: String, milli: int) -> void:
	var r: Dictionary = st.rows[port][good]
	r.took = int(r.took) + milli
	var key := "%s:s:%s" % [port, good]
	var a := int(st.acc.get(key, 0)) + milli
	st.acc[key] = a % 1000
	var n := mini(a / 1000, maxi(0, available(st, port, good)))
	if n > 0:
		r.stock = int(r.stock) - n
		st.tally[good].burned = int(st.tally[good].burned) + n

## She docks: her freight goes into the destination's stock. A miner home
## from a field lands her hold of ore: all of it up to the warehouse's
## target, then less in a straight line to none at capacity (a full shed
## stops the miners, as it stops a port's works).
static func _deliver(st: Dictionary, id: String, v: int, at: int) -> void:
	if World.is_miner(id):
		var vt := World.voyage_times(id, v)
		if World.is_field(vt.from) and cfg().ports.has(vt.to):
			# the shed's buyers take less as it fills: full above target, none at capacity
			var tg := target(st, vt.to, "ore")
			var cap := capacity(st, vt.to, "ore")
			var s := stock(st, vt.to, "ore")
			var n := int(World.SHIPS[id].hold)
			if s > tg:
				n = n * maxi(0, cap - s) / maxi(1, cap - tg)
			n = mini(n, cap - s)
			if n > 0:
				st.rows[vt.to].ore.stock = stock(st, vt.to, "ore") + n
				st.tally.ore.made = int(st.tally.ore.made) + n
				st.tally.ore["mined"] = int(st.tally.ore.get("mined", 0)) + n
		return
	for cid in _ids_for(st, id, v):
		var c: Dictionary = st.contracts[cid]
		if c.state == "delivered":
			continue
		if c.state == "assigned":    # never loaded (cannot happen in order; kept safe)
			st.rows[c.from][c.good].reserved = int(st.rows[c.from][c.good].reserved) - int(c.qty)
			st.rows[c.from][c.good].stock = stock(st, c.from, c.good) - int(c.qty)
		st.rows[c.to][c.good].stock = stock(st, c.to, c.good) + int(c.qty)
		c.state = "delivered"
		c.done = at
	for cid in st.contracts.keys():
		var c: Dictionary = st.contracts[cid]
		if c.state == "delivered" and int(c.get("done", at)) < at - KEEP_DELIVERED:
			st.contracts.erase(cid)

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

# --- prices ---------------------------------------------------------------------

## The warehouse's middle price: the normal one, moved up to SWING either way
## as stock runs from nothing to twice its target.
static func mid(st: Dictionary, port: String, good: String, avail := -1e9) -> float:
	var a := float(available(st, port, good)) if avail <= -1e9 else avail
	return norm(port, good) * (1.0 + float(cfg().swing) * clampf(1.0 - a / float(target(st, port, good)), -1.0, 1.0))

## {buy (the warehouse sells to you at), sell (buys from you at), stock,
## word, target}.
static func quote(st: Dictionary, port: String, good: String) -> Dictionary:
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
	var i := 0
	for s in sequence(st, id, v):
		var lo := maxi(i, from)
		var hi := mini(i + int(s[1]), from + n)
		if hi > lo:
			out[s[0]] = int(out.get(s[0], 0)) + hi - lo
		i += int(s[1])
	return out
