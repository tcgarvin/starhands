class_name Economy
extends RefCounted
## Ports' warehouses, prices and freight contracts (docs/economy/README.md,
## agreed with Tim 14 Dec 2026).
##
## Each port runs a public warehouse holding every good. Stock moves for
## three reasons only: the port's works make and use goods at fixed rates
## (settled every 15 galaxy minutes), cargo arrives and leaves on ships, and
## players trade. Price is a pure function of stock. When a ship docks for a
## voyage, the port it's bound for takes what it's short of from the port she
## is at, as freight contracts on her hold: reserved at the origin when she
## docks, loaded when she casts off, delivered when she arrives. Each step
## settles once, by voyage cursor, so replaying the same span in one go or in
## pieces gives the same state.
##
## Pure static functions over a state Dictionary that the authority owns
## (GameService today, the shard server later). Integer stock; rates per
## galaxy day, paid out tick by tick through integer accumulators.
##
## State: {t (settled up to), k (last tick done), rows: {port: {good:
## {stock, reserved}}}, acc: {key: int}, contracts: {id: {...}}, next: int,
## cursor: {ship: {assign, load, deliver}}, tally: {good: {made, used, burned}}}

const TICK := 900                  # galaxy seconds per settlement
const PER_DAY := 96                # ticks per galaxy day
const MAX_CATCHUP := 7 * 86400     # a longer absence replays only the last week
const WARMUP := 86400              # a fresh economy starts a day back, so ships carry cargo at once
const KEEP_DELIVERED := 86400      # receipts kept this long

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

static func row_cfg(port: String, good: String) -> Dictionary:
	return cfg().ports[port].rows[good]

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

# --- state --------------------------------------------------------------------

## A new economy settled up to t: every warehouse at its target.
static func fresh(t: int) -> Dictionary:
	var st := {"t": t, "k": _tick_at(t), "rows": {}, "acc": {}, "contracts": {}, "next": 1,
		"cursor": {}, "tally": {}}
	for p in cfg().ports:
		st.rows[p] = {}
		for g in goods():
			st.rows[p][g] = {"stock": int(row_cfg(p, g).target), "reserved": 0}
	for g in goods():
		st.tally[g] = {"made": 0, "used": 0, "burned": 0}
	_reset_cursors(st, t)
	return st

## A new economy that has already run for a day before t (ships in flight
## carry real cargo from the start).
static func started(t: int) -> Dictionary:
	var st := fresh(t - WARMUP)
	advance(st, t)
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

## n units of a per-day rate this tick, carried in an integer accumulator.
static func _take(st: Dictionary, key: String, per_day: int) -> int:
	var a := int(st.acc.get(key, 0)) + maxi(0, per_day)
	st.acc[key] = a % PER_DAY
	return a / PER_DAY

## One settlement: every port's works, then what the port uses. A recipe
## runs only as many whole batches as its inputs and its output space allow;
## output falls in a straight line from full at target to nothing at
## capacity. Unmet use lapses.
static func _tick(st: Dictionary, _k: int) -> void:
	var c := cfg()
	for p in c.ports:
		var pc: Dictionary = c.ports[p]
		var works: Array = pc.works
		for i in works.size():
			var w: Dictionary = works[i]
			var out: String = w.out
			var rc := row_cfg(p, out)
			var s := stock(st, p, out)
			var rate := int(w.per_day)
			if s > int(rc.target):
				rate = rate * maxi(0, int(rc.capacity) - s) / maxi(1, int(rc.capacity) - int(rc.target))
			var n := _take(st, "%s:w%d" % [p, i], rate)
			for g in w["in"]:
				n = mini(n, available(st, p, g) / int(w["in"][g]))
			if n <= 0:
				continue
			for g in w["in"]:
				st.rows[p][g].stock = stock(st, p, g) - n * int(w["in"][g])
				st.tally[g].used = int(st.tally[g].used) + n * int(w["in"][g])
			st.rows[p][out].stock = stock(st, p, out) + n
			st.tally[out].made = int(st.tally[out].made) + n
		for g in pc.use:
			var n := mini(_take(st, "%s:u:%s" % [p, g], int(pc.use[g])), available(st, p, g))
			if n > 0:
				st.rows[p][g].stock = stock(st, p, g) - n
				st.tally[g].used = int(st.tally[g].used) + n

## Crates a voyage can carry as freight: the loading half of her turnaround.
static func hold(id: String) -> int:
	var m := World.manifest_size(id)
	return m - unload_size(id)

static func unload_size(id: String) -> int:
	var m := World.manifest_size(id)
	return roundi(m * float(ShipInfo.model(id).unload))

## What a port would like brought in: up to robot_fill of target, counting
## what's already on its way.
static func want(st: Dictionary, port: String, good: String) -> int:
	var rc := row_cfg(port, good)
	if not _consumes(port, good):
		return 0
	return floori(float(rc.target) * float(cfg().robot_fill)) - available(st, port, good) - inbound(st, port, good)

## What a port can let go: everything above a quarter of target (that
## quarter is kept for its own works and public service).
static func spare(st: Dictionary, port: String, good: String) -> int:
	return available(st, port, good) - ceili(float(row_cfg(port, good).target) / 4.0)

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

## A ship has docked for voyage v: the port she's bound for takes what it's
## short of from here, worst shortage first, as contracts on her hold. Goods
## only run downhill: never so much that the origin ends up emptier (against
## its target) than the destination.
static func _assign(st: Dictionary, id: String, v: int, at: int) -> void:
	if World.is_miner(id):
		return    # miners carry their own ore home, not freight
	var cap := hold(id)
	if cap <= 0:
		return
	var vt := World.voyage_times(id, v)
	var a: String = vt.from
	var b: String = vt.to
	var cands := []
	for g in goods():
		var need := want(st, b, g)
		if need <= 0:
			continue
		var ta := float(row_cfg(a, g).target)
		var tb := float(row_cfg(b, g).target)
		var have_b := float(available(st, b, g) + inbound(st, b, g))
		var downhill := floori((float(available(st, a, g)) * tb - have_b * ta) / (ta + tb))
		var q := mini(need, mini(spare(st, a, g), downhill))
		if q > 0:
			cands.append([have_b / tb, g, q])
	cands.sort()
	for cd in cands:
		var q := mini(int(cd[2]), cap)
		if q <= 0:
			break
		cap -= q
		var g: String = cd[1]
		var cid := "C%d" % int(st.next)
		st.next = int(st.next) + 1
		st.contracts[cid] = {"id": cid, "from": a, "to": b, "good": g, "qty": q, "ship": id, "voyage": v,
			"state": "assigned", "t": at, "fee": fee(g, q, a, b, World.route_length(id)), "owner": World.SHIPS[id].owner}
		st.rows[a][g].reserved = int(st.rows[a][g].reserved) + q

## A contract's fee, paid to whoever underwrites the voyage (her owner): by
## the distance she carries it (an express run's whole path), else the lane's.
static func fee(good: String, qty: int, a: String, b: String, dist := -1.0) -> int:
	var v := float(cfg().goods[good].value)
	var d := dist if dist > 0.0 else World.lane_length(a, b)
	return maxi(1, roundi(qty * v * float(cfg().fee) * d / 8.0))

## She casts off: contracted freight leaves the warehouse, and she fills her
## tank (and, every few voyages, takes spares) from the port's stock.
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
		return    # she fuelled at her port for the round trip
	var size := str(ShipInfo.model(id).size)
	var tank := int(st.acc.get("%s:tank" % a, 0)) + int(cfg().ship_fuel_tenths.get(size, 4))
	st.acc["%s:tank" % a] = tank % 10
	_burn(st, a, "fuel", tank / 10)
	if posmod(v, int(cfg().maintenance_every)) == 0:
		_burn(st, a, "parts", 1)

static func _burn(st: Dictionary, port: String, good: String, n: int) -> void:
	n = mini(n, available(st, port, good))
	if n > 0:
		st.rows[port][good].stock = stock(st, port, good) - n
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
			var rc := row_cfg(vt.to, "ore")
			var s := stock(st, vt.to, "ore")
			var n := int(World.SHIPS[id].hold)
			if s > int(rc.target):
				n = n * maxi(0, int(rc.capacity) - s) / maxi(1, int(rc.capacity) - int(rc.target))
			n = mini(n, int(rc.capacity) - s)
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

## A voyage's freight: [{id, good, qty, from, to, state, fee}].
static func cargo(st: Dictionary, id: String, v: int) -> Array:
	var out := []
	for cid in _ids_for(st, id, v):
		out.append(st.contracts[cid].duplicate())
	return out

# --- prices ---------------------------------------------------------------------

## The warehouse's mid price: base, moved up to SWING either way as stock
## runs below or above target.
static func mid(st: Dictionary, port: String, good: String, avail := -999999) -> float:
	var rc := row_cfg(port, good)
	var a := available(st, port, good) if avail == -999999 else avail
	var pressure := clampf(1.0 - float(a) / float(rc.target), -1.0, 1.0)
	return float(rc.base) * (1.0 + float(cfg().swing) * pressure)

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
	var f := float(available(st, port, good)) / float(row_cfg(port, good).target)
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
	var rc := row_cfg(port, good)
	var sp := float(cfg().spread)
	var total := 0
	var n := 0
	for i in qty:
		if you_sell and stock(st, port, good) + n >= int(rc.capacity):
			break
		if not you_sell and a - ceili(float(rc.target) / 4.0) <= 0:
			break
		var m := mid(st, port, good, a)
		if you_sell:
			total += maxi(1, floori(m * (1.0 - sp)))
			a += 1
		else:
			total += maxi(1, ceili(m * (1.0 + sp)))
			a -= 1
		n += 1
	return {"qty": n, "total": total}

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
		var f := float(available(st, port, g)) / float(row_cfg(port, g).target)
		if f > best:
			best = f
			out.export = quote(st, port, g)
	var worst := 99.0
	for g in goods():
		if not _consumes(port, g) or makes(port, g):
			continue
		var f := float(available(st, port, g)) / float(row_cfg(port, g).target)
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
