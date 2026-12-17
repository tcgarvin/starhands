extends SceneTree
## Check the economy against the design (docs/economy/README.md, "Prices and
## upkeep"; docs/ownership/trade-math.md). World ships worked by robots, plus
## any number of owned ones trading on their own account.
## Usage (from repo root):
##   Godot --headless --path game --script res://tools/economy_sim.gd -- [key=value ...]
##   days=60     days to run after warming up
##   warm=30     days of world ships alone first
##   ships=0     owned Drays to add on day 0, worked by robots only
##   cobs=0      owned Cobs to add on day 0, mining under their robot
##               captains (Tim, 17 Dec 2026: idle modes about level)
##   mine=0      seconds a Cob's robots take to fill her hold (0: World.COB_MINE)
##   wear=-1     crates of parts worn a crate of ore cut (-1: economy.json's cut_wear)
##   grow=0      percent more of them every day
##   every=10    days between rows of stock against target
##   crews=0     Mining shifts an hour aboard each miner on the field (30
##               scoops each): busy hands mustn't flood Cinder Cut with ore
##   seed=1
## Prints each row's range of stock (as a share of target) and price (as a
## share of normal), how far each port and works grew, and what the owned
## ships earned, waited and lost.

var opt := {"days": 60, "warm": 30, "ships": 0, "cobs": 0, "mine": 0, "wear": -1, "grow": 0, "every": 10, "crews": 0, "seed": 1, "purse": 12000}
var st := {}
var rng := RandomNumberGenerator.new()
var fleet := []
var trips := []     # {t, profit, cost} of every round trip

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.contains("="):
			opt[a.get_slice("=", 0)] = float(a.get_slice("=", 1))
	rng.seed = int(opt.seed)
	World.fleet = {}
	var t0 := World.EPOCH + 86400 * 100
	var ms := Time.get_ticks_msec()
	var b := Economy.book()
	print("normal prices          ", "  ".join(Economy.goods().map(func(g): return "%7s" % g)))
	for p in Economy.cfg().ports:
		print("%-22s " % p, "  ".join(Economy.goods().map(func(g): return "%7.0f" % Economy.norm(p, g))))
	print("a big move in price: %.1f CR a crate.  sums took %d ms" % [b.step, Time.get_ticks_msec() - ms])
	st = Economy.fresh(t0 - int(opt.warm) * 86400)
	ms = Time.get_ticks_msec()
	for d in int(opt.warm):
		Economy.advance(st, int(st.t) + 86400)
	print("warming up: %d ms a day" % ((Time.get_ticks_msec() - ms) / maxi(1, int(opt.warm))))
	var lo := {}
	var hi := {}
	var plo := {}
	var phi := {}
	var full := {}
	var shifts := {}
	for h in int(opt.days) * 24:
		if h == 0:
			_add_cobs(t0, int(opt.cobs))
		if h % 24 == 0:
			_add(t0 + h * 3600, int(opt.ships) if h == 0 else roundi(int(opt.ships) * pow(1.0 + float(opt.grow) / 100.0, h / 24)) - fleet.size())
		for k in int(opt.crews):
			_crew_shift(t0 + h * 3600 + k * 3600 / int(opt.crews) + 600, shifts)
		_run_to(t0 + (h + 1) * 3600)
		for p in st.rows:
			for g in st.rows[p]:
				if not (Economy._consumes(p, g) or Economy.makes(p, g)):
					continue
				var key := "%s:%s" % [p, g]
				var f := float(Economy.stock(st, p, g)) / Economy.target(st, p, g)
				var pr := Economy.mid(st, p, g) / Economy.norm(p, g)
				lo[key] = minf(lo.get(key, 99.0), f)
				hi[key] = maxf(hi.get(key, 0.0), f)
				plo[key] = minf(plo.get(key, 99.0), pr)
				phi[key] = maxf(phi.get(key, 0.0), pr)
				if f >= 2.9:
					full[key] = int(full.get(key, 0)) + 1
		if (h + 1) % (24 * int(opt.every)) == 0:
			var use := 0.0
			var make := 0.0
			for p in st.rows:
				for g in st.rows[p]:
					use += int(st.rows[p][g].use) / 1000.0
				for w in st.works[p]:
					make += int(w.k) / 1000.0
			var day := trips.filter(func(x): return x.t > t0 + (h + 1 - 24 * int(opt.every)) * 3600)
			var got := 0.0
			for x in day:
				got += float(x.profit)
			print("day %3d: towns use %5.0f a day, works make %5.0f; %3d owned ships%s" % [(h + 1) / 24, use, make, fleet.size(),
				", %4.0f CR a ship a day" % (got / maxf(1.0, _ship_days(t0 + (h + 1) * 3600, int(opt.every)))) if not fleet.is_empty() else ""])
	print("\nrow                  stock/target   price/normal  target  hours full   now")
	for key in lo:
		var p: String = key.get_slice(":", 0)
		var g: String = key.get_slice(":", 1)
		var q := Economy.quote(st, p, g)
		print("%-20s %5.2f %5.2f    %5.2f %5.2f  %6d  %6d       %d/%d %s" % [key, lo[key], hi[key], plo[key], phi[key],
			Economy.target(st, p, g), int(full.get(key, 0)), q.sell, q.buy, q.word])
	print("\nports and works against where they started")
	for p in st.rows:
		var bits := []
		for i in st.works[p].size():
			bits.append("%s x%.2f (%.0f a day)" % [Economy.cfg().ports[p].works[i].name, float(st.works[p][i].k) / float(b.works[p][i]), int(st.works[p][i].k) / 1000.0])
		print("%-12s town x%.2f, %s" % [p, float(st.rows[p].rations.use) / float(b.use[p].rations), ", ".join(bits)])
	print("\ntally ", JSON.stringify(st.tally))
	var world := {"trips": 0, "sold": 0, "spent": 0, "covered": 0}
	for id in World.WORLD_SHIPS:
		for k in world:
			world[k] += int(Economy.books(st, id)[k])
	print("world ships, %d days: %s; net %d CR a ship a day" % [int(opt.warm) + int(opt.days), JSON.stringify(world),
		(world.sold - world.spent) / World.WORLD_SHIPS.size() / (int(opt.warm) + int(opt.days))])
	_owned(t0)
	_by_purse(t0)
	for id in shifts:
		print("%s: %d crew shifts over %d field visits" % [id, shifts[id].shifts, shifts[id].visits.size()])
	quit()

# --- owned ships: the game's own, each trading for herself ----------------------

func _add(t: int, n: int) -> void:
	for i in maxi(0, n):
		var l: Array = World.LANES[fleet.size() % World.LANES.size()]
		var id := "own%d" % fleet.size()
		var at := t + rng.randi_range(0, 9000)
		World.SHIPS[id] = World.new_dray(id, "hand:sim", "Sim", l[0], l[1], at)
		World.fleet[id] = {"av": 0, "as": at, "ev": {}, "done": {}}
		Economy.enroll(st, id, at)
		Economy.books(st, id).purse = int(opt.purse)
		fleet.append({"id": id, "born": at, "seen": 0, "wait": 0, "leg": 0, "profit": 0.0, "spent": 0.0})

func _run_to(t: int) -> void:
	Economy.advance(st, t)
	for x in fleet:
		var b := Economy.books(st, x.id)
		var fresh: int = int(b.trips) - int(x.seen)
		x.seen = int(b.trips)
		for e in b.log.slice(b.log.size() - mini(fresh, b.log.size())):
			x.profit += int(e.net)
			x.spent += int(e.fuel) + int(e.parts)
			x.leg += 1
			if int(x.leg) % 2 == 0:
				trips.append({"t": int(e.t), "profit": x.profit, "cost": x.spent, "ship": x.id})
				x.profit = 0.0
				x.spent = 0.0
		if World.waiting(x.id, World.voyage_at(x.id, t), t):
			x.wait = int(x.wait) + 3600

func _ship_days(t: int, days: int) -> float:
	var n := 0.0
	for s in fleet:
		n += clampf((t - int(s.born)) / 86400.0, 0.0, days)
	return n

func _owned(t0: int) -> void:
	if fleet.is_empty():
		return
	var t := int(st.t)
	var profit := 0.0
	var cost := 0.0
	var lost := 0
	var loss := 0.0
	for x in trips:
		profit += x.profit
		cost += x.cost
		if x.profit < 0:
			lost += 1
			loss -= x.profit
	var wait := 0.0
	for s in fleet:
		wait += int(s.wait)
	var sd := _ship_days(t, int(opt.days))
	print("\nowned ships: %.0f CR a ship a day, margin %.0f%% on a round trip costing %.0f; %.1f%% of trips lose, by %.0f on average; waiting %.0f%% of the time" % [
		profit / sd, 100.0 * profit / maxf(1.0, cost), cost / maxi(1, trips.size()), 100.0 * lost / maxi(1, trips.size()), loss / maxi(1, lost), 100.0 * wait / (sd * 86400.0)])

func _add_cobs(t: int, n: int) -> void:
	var ports: Array = World.PORTS.keys()
	for i in n:
		var a: String = ports[i % ports.size()]
		var id := "cob%d" % i
		var at := t + rng.randi_range(0, 9000)
		World.SHIPS[id] = World.new_ship("cob", id, "hand:sim", "Sim", a, World.neighbours(a)[0], at)
		if int(opt.mine) > 0:
			World.SHIPS[id].mine = int(opt.mine)
		if float(opt.wear) >= 0.0:
			Economy.cfg().cut_wear = float(opt.wear)
		World.fleet[id] = {"av": 0, "as": at, "ev": {}, "done": {}}
		Economy.enroll(st, id, at)
		Economy.books(st, id).purse = int(opt.purse)
		cobs.append({"id": id, "born": at})

var cobs := []

## Every owned ship's purse against what she started with, a day (cargo in
## hand counted at cost, so trading and mining read alike).
func _by_purse(t0: int) -> void:
	for kind in [["Drays (trading)", fleet], ["Cobs (mining)", cobs]]:
		if kind[1].is_empty():
			continue
		var days := float(int(st.t) - t0) / 86400.0
		var each := []
		for x in kind[1]:
			var b := Economy.books(st, x.id)
			var worth := int(b.purse) + int(b.fuel) + Economy.cargo_cost(st, x.id)
			each.append((worth - int(opt.purse)) / days)
		each.sort()
		var sum := 0.0
		for e in each:
			sum += e
		var mined := 0
		for x in kind[1]:
			mined += int(Economy.books(st, x.id).get("mined", 0))
		print("idle %s: %.0f CR a ship a day by purse (lowest %.0f, highest %.0f)%s" % [kind[0], sum / each.size(), each[0], each[-1],
			", %d crates mined" % mined if mined > 0 else ""])

## A hand's Mining shift aboard each miner on the field at t: 30 scoops.
func _crew_shift(t: int, shifts: Dictionary) -> void:
	for id in World.SHIPS:
		if not World.is_miner(id):
			continue
		var v := World.voyage_at(id, t)
		var mn := World.mining(id, v, t)
		if String(mn.phase) != "mining" or int(mn.left) <= 0:
			continue
		if not World.fleet.has(id):
			var vt := World.voyage_times(id, v)
			World.fleet[id] = {"av": v, "as": vt.dwell_start, "ev": {}, "done": {}}
		var ev: Array = World.fleet[id].ev.get(str(v), [])
		ev.append({"t": t, "station": "mining", "seat": 1, "gain": 0.0, "scoops": mini(30, int(mn.left))})
		World.fleet[id].ev[str(v)] = ev
		var tr: Dictionary = shifts.get(id, {"shifts": 0, "visits": {}})
		tr.shifts += 1
		tr.visits[str(v)] = true
		shifts[id] = tr
