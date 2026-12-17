extends SceneTree
## What captaining pays next to an idle route (docs/ownership): a captain who
## is there at every dock, buys the best load for the best lane out and casts
## off at once. `godot --headless --script res://tools/captain_sim.gd -- days=60`
## work=N: their shifts make every crossing N times as fast (1: robots alone).
## purse=N: what they start with. hours=N: they only look in every N hours. plan=0: they don't think past
## the next port (1: they weigh the crossing after it too).
## courier=1: they never trade, only carry packets from the boards (best fee
## an hour, docs/missions); courier=2: they trade, and take a packet too when
## one's for the port they're sailing to.
## mine=1: a Cob that only mines (Tim, 17 Dec 2026: a captain working mining
## shouldn't make more than one working trading): the best run an hour
## (Economy.digs), full hold, sold at its market; work=N makes her mining N
## times as fast as well as her crossings. minefill=S: her robots' fill (s).
var opt := {"days": 60.0, "work": 1.0, "hours": 0.0, "plan": 1.0, "purse": 12000.0, "courier": 0.0, "mine": 0.0, "minefill": 0.0}

func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		opt[kv[0]] = float(kv[1])
	var t0 := World.EPOCH + 86400 * 3
	World.commission({"own1": World.new_ship("cob" if opt.mine > 0.0 else "dray", "TESS", "hand:1", "SIM", "brassmoor", "kettle", t0)})
	if opt.mine > 0.0:
		if opt.minefill > 0.0:
			World.SHIPS.own1.mine = int(opt.minefill)
		World.SHIPS.own1.mine = roundi(float(World.SHIPS.own1.mine) / maxf(1.0, opt.work))
	World.SHIPS.own1.orders = "hold"
	World.fleet = {"own1": {"av": 0, "as": t0, "ev": {}, "done": {}}}
	if opt.work > 1.0:
		World.SHIPS.own1.pace = roundi(2160.0 / opt.work)
	var st := Economy.fresh(t0)
	Economy.enroll(st, "own1", t0)
	Economy.books(st, "own1").purse = int(opt.purse)
	Economy.aboard(st, "own1").fuel = 2000    # as she's sold
	Economy.aboard(st, "own1").parts = 2000
	var t := t0
	var trips := 0
	var idle := 0
	var lost := 0
	var was := 0
	var then := ""    # where they meant to go next, when they set this course
	while t < t0 + int(opt.days * 86400):
		t += 1
		Economy.advance(st, t)
		var w := World.ship_at("own1", t)
		if w.state != "docked":
			t = maxi(t, int(World.voyage_times("own1", int(w.voyage)).arrive))
			if opt.hours > 0.0:    # they look in on the hour they look in
				var gap := int(opt.hours * 3600)
				t = t0 + ceili(float(t - t0) / gap) * gap
			continue
		if opt.mine > 0.0:
			if World.is_field(w.at):
				# she fills her hold, then takes it to the best market from here
				var full := World.full_at("own1", int(w.voyage))
				if t < full:
					t = full
					continue
				Economy.cast_off(st, "own1", int(w.voyage), Economy.sell_ore(st, "own1", w.at, int(w.voyage)), t)
				t = int(World.voyage_times("own1", int(w.voyage)).depart)
				trips += 1
				continue
			for g in Economy.aboard(st, "own1").cargo.keys():
				Economy.sell_cargo(st, "own1", w.at, g, 999, t)
			var d := Economy.digs(st, "own1", w.at)
			if d.is_empty() or float(d[0].rate) <= 0.0:
				t += 3600
				continue
			Economy.cast_off(st, "own1", int(w.voyage), String(d[0].field), t)
			t = int(World.voyage_times("own1", int(w.voyage)).depart)
			trips += 1
			continue
		for g in Economy.aboard(st, "own1").cargo.keys():
			Economy.sell_cargo(st, "own1", w.at, g, 999, t)
		var now := int(Economy.books(st, "own1").purse)
		if trips > 0 and now < was:
			lost += 1
		was = now
		if opt.courier == 1.0:
			var go := _courier(st, w.at, t)
			if go == "":
				t += 3600
				continue
			Economy.cast_off(st, "own1", int(w.voyage), go, t)
			t = int(World.voyage_times("own1", int(w.voyage)).depart)
			trips += 1
			continue
		var best := -INF
		var to := ""
		var load := {}
		var onward := ""
		for p in ([then] if then != "" else World.neighbours(w.at)):
			var a := Economy.crossing(st, "own1", w.at, p, now - _fares(st, w.at, p))
			var r: float = a.net / a.secs
			var next := ""
			if opt.plan > 0.0 and then == "":
				r = -INF
				for q in World.neighbours(p):
					var b := Economy.crossing(st, "own1", p, q, float(now))
					if (a.net + b.net) / (a.secs + b.secs) > r:
						r = (a.net + b.net) / (a.secs + b.secs)
						next = q
			if r > best:
				best = r
				to = p
				load = a.load
				onward = next
		if best < 0.0 and then == "" and idle < 24 * 4:
			idle += 1
			t += 3600
			continue    # wait for a better day, but not for ever
		for g in load:
			Economy.buy_cargo(st, "own1", w.at, g, int(load[g]), t)
		if opt.courier == 2.0 and Missions.held(st, "own1").is_empty():
			for m in Missions.board(st, w.at, t):
				if m.to == to:
					Missions.take(st, "own1", m.id, w.at, t)
					break
		Economy.cast_off(st, "own1", int(w.voyage), to, t)
		t = int(World.voyage_times("own1", int(w.voyage)).depart)
		trips += 1
		idle = 0
		then = onward
	var b := Economy.books(st, "own1")
	var r := Economy.register(st, "own1")
	var done: Array = Missions.state(st).done
	print("missions paid %d CR; of the last %d packets, %d late" % [int(r.pl.get("mission", 0)), done.size(), done.filter(func(d): return d.late).size()])
	print("%s: %d crossings, gained %d, %d CR a day, %d%% of crossings lose" % [opt, trips, int(b.purse) - int(opt.purse), (int(b.purse) - opt.purse) / opt.days, 100 * lost / maxi(1, trips)])
	quit()

## What a captain with nothing in the lockers keeps back for the crossing.
func _fares(st: Dictionary, a: String, b: String) -> float:
	var need := Economy.needs("own1", a, b)
	return Economy.RESERVE * (int(need.fuel) / 1000.0 * Economy.mid(st, a, "fuel") + int(need.parts) / 1000.0 * Economy.mid(st, b, "parts"))

## A courier's pick at a port: take the mission that pays the best fee an
## hour (robots' time), and sail for its port. "" if there's none to take.
func _courier(st: Dictionary, at: String, t: int) -> String:
	var held := Missions.held(st, "own1")
	if not held.is_empty():
		return held.to
	var best := {}
	for m in Missions.board(st, at, t):
		if best.is_empty() or float(m.fee) / float(m.secs) > float(best.fee) / float(best.secs):
			best = m
	if best.is_empty():
		return ""
	Missions.take(st, "own1", best.id, at, t)
	return best.to
