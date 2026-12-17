class_name Missions
extends RefCounted
## Missions taken from a port's board (docs/missions/README.md; Tim, 17 Dec
## 2026). Courier missions only for now; freight comes later.
##
## A board is the world's, not a player's: every port posts one mission each
## POST (four galaxy hours), worked out from the port and the hour alone, so
## every player sees the same board. A mission stays up for a day or until
## someone takes it. Taken ones are kept in `gone`, as a shard server would.
##
## A courier mission is a sealed packet for another port, carried by the
## captain's own ship, one packet at a time. It takes no room in her hold.
## Delivered in time (she docks there, not just passes), the sender pays a
## fee, and if she sailed light (no cargo of her own aboard at any port on
## the way) her fuel and parts there too: the shortest way, and only the hours
## she really flew, so a hard-worked crossing is no windfall. Either way the
## fee is all she earns, set well under what trading clears (Tim: missions
## pay strictly less than a profitable trader makes, so there's a reason to
## learn the trade; tools/captain_sim.gd courier=1). A trader who carries a
## packet too gets the fee alone: her crossing was paid for by her cargo.
## Late, the packet goes back and nothing's paid.
##
## Pure static functions over the economy's state, under `missions`: {gone:
## {mission id: t taken}, held: {ship: mission + {ship, taken, due, flown,
## light (no cargo of hers seen aboard since)}},
## done: [{t, id, ship, to, pay, late}] (newest last, a few kept)}.

const KEEP_DONE := 20

static var _cfg := {}

static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://data/missions.json"))
		_cfg = j if j is Dictionary else {}
	return _cfg

static func state(st: Dictionary) -> Dictionary:
	var m: Dictionary = st.get_or_add("missions", {})
	m.get_or_add("gone", {})
	m.get_or_add("held", {})
	m.get_or_add("done", [])
	return m

## The board at a port at time t: [{id, kind, from, to, path, legs, dist,
## secs (robots alone, the shortest way), fee, allow (time she has to
## deliver, from taking it), posted, expires}], newest first. Fields have no
## board.
static func board(st: Dictionary, port: String, t: int) -> Array:
	if not World.PORTS.has(port):
		return []
	var every := int(cfg().post_every)
	var k := floori(float(t - World.EPOCH) / every)
	var n := int(cfg().life) / every
	var gone: Dictionary = state(st).gone
	var out := []
	for i in n:
		var m := posted(port, k - i)
		if not m.is_empty() and not gone.has(m.id) and int(m.expires) > t:
			out.append(m)
	return out

## The mission a port posted in window k, or {}: the same for everyone.
static func posted(port: String, k: int) -> Dictionary:
	var c: Dictionary = cfg().courier
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("courier|%s|%d" % [port, k])
	var picks := []
	var weight := 0.0
	for p in World.PORTS:
		if p == port:
			continue
		var path := World.shortest_path(port, p)
		var legs := path.size() - 1
		if legs < 1 or legs > int(c.max_legs):
			continue
		picks.append([p, path, 1.0 / legs])
		weight += 1.0 / legs
	if picks.is_empty():
		return {}
	var r := rng.randf() * weight
	var pick: Array = picks[-1]
	for x in picks:
		r -= float(x[2])
		if r <= 0.0:
			pick = x
			break
	var path: Array = pick[1]
	var dist := World.path_length(path)
	var secs := roundi(2160.0 * dist)    # a Dray, robots alone
	var at := World.EPOCH + k * int(cfg().post_every) + rng.randi_range(0, 1800)
	return {"id": "c-%s-%d" % [port, k], "kind": "courier", "from": port, "to": pick[0], "path": path,
		"legs": path.size() - 1, "dist": dist, "secs": secs,
		"fee": maxi(int(c.fee_least), 5 * roundi(float(c.fee_per_unit) * dist / 5.0)),
		"allow": roundi(float(c.due_x) * secs) + int(c.due_plus),
		"posted": at, "expires": at + int(cfg().life)}

## The packet she carries, or {}.
static func held(st: Dictionary, ship: String) -> Dictionary:
	return state(st).held.get(ship, {})

## Can her captain take this mission for her now? "" or why not.
static func why_not(st: Dictionary, ship: String, id: String, port: String, t: int) -> String:
	if not held(st, ship).is_empty():
		return "She carries a packet already. One at a time."
	for m in board(st, port, t):
		if m.id == id:
			return ""
	return "It's gone from the board."

## Take a mission off the board for her (she lies at its port).
static func take(st: Dictionary, ship: String, id: String, port: String, t: int) -> Dictionary:
	var why := why_not(st, ship, id, port, t)
	if why != "":
		return {"ok": false, "why": why}
	for m in board(st, port, t):
		if m.id == id:
			var h: Dictionary = m.duplicate(true)
			h.merge({"ship": ship, "taken": t, "due": t + int(m.allow), "flown": 0,
				"light": Economy.crates_aboard(st, ship) == 0})
			state(st).gone[id] = t
			state(st).held[ship] = h
			return {"ok": true, "mission": h}
	return {"ok": false, "why": "It's gone from the board."}

## What delivering her packet would pay if she flew `flown` seconds to get
## there: the fee, and if she's sailed light her fuel and parts the shortest
## way (parts only for the hours flown, never more than robots alone would
## take), at prices where she left and where she's bound.
static func pay(st: Dictionary, m: Dictionary, flown: int) -> Dictionary:
	if not m.get("light", true):
		return {"fee": int(m.fee), "costs": 0, "total": int(m.fee)}
	var c := Economy.cfg()
	var fuel := float(c.fuel_per_unit) * float(m.dist) * Economy.mid(st, m.from, "fuel")
	var parts := float(c.parts_per_hour) * mini(flown, int(m.secs)) / 3600.0 * Economy.mid(st, m.to, "parts")
	var costs := roundi(fuel + parts)
	return {"fee": int(m.fee), "costs": costs, "total": int(m.fee) + costs}

## She ends a crossing (Economy._deliver, every arrival, fields too): count
## the time flown, and pay for her packet if this is its port and she's in
## time. Late, it lapses.
static func arrived(st: Dictionary, ship: String, vt: Dictionary, at: int) -> void:
	var m := held(st, ship)
	if m.is_empty():
		return
	m.flown = int(m.flown) + maxi(0, int(vt.arrive) - int(vt.depart))
	if Economy.crates_aboard(st, ship) > 0:
		m.light = false    # she's trading on the way: the fee alone
	if at > int(m.due):
		_close(st, ship, at, 0, true)
	elif vt.to == m.to:
		var p := pay(st, m, int(m.flown))
		var b := Economy.books(st, ship)
		b.purse = int(b.purse) + int(p.total)
		Economy.note(st, ship, "mission", int(p.total), at, {"p": m.to})
		_close(st, ship, at, int(p.total), false)

## Packets past their time lapse; old board records are let go.
static func tidy(st: Dictionary, t: int) -> void:
	var s := state(st)
	for ship in s.held.keys():
		if t > int(s.held[ship].due):
			_close(st, ship, int(s.held[ship].due), 0, true)
	var keep := int(cfg().life) + int(cfg().post_every) + 1800
	for id in s.gone.keys():
		if t - int(s.gone[id]) > keep:
			s.gone.erase(id)

static func _close(st: Dictionary, ship: String, at: int, paid: int, late: bool) -> void:
	var s := state(st)
	var m: Dictionary = s.held[ship]
	s.held.erase(ship)
	s.done.append({"t": at, "id": m.id, "ship": ship, "to": m.to, "pay": paid, "late": late})
	while s.done.size() > KEEP_DONE:
		s.done.pop_front()
