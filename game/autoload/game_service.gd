class_name GameService
extends Node
## The one door between the client and the game's authority.
## Today the authority is local (this file + a save in user://). Later a
## RemoteGameService implements the same calls against a server, so screens
## must only talk to `Game`, never to the save file or to each other's state.
##
## Rules for callers: treat every result as a snapshot (a copy), react to
## `state_changed` instead of polling, and treat every action as a request
## the authority may refuse (results carry "ok" and "why").
##
## What is authority-side here and will move to the server: the galaxy
## clock, the world (World), who holds which crew seat, shift seeds and the
## replay that settles a shift (ShiftRules), wages, the rested bonus, skills,
## the shift events that make ships faster (ShipStats, World.fleet), and the
## ports' warehouses and freight (Economy, docs/economy/README.md).

signal state_changed

const SAVE_VERSION := 5
const START_CREDITS := 120
## Restowing: Cargo work in a port's sheds when no ship needs loading (Tim,
## 14 Dec 2026: every puzzle is always playable). A nominal wage, and nothing
## for any ship. Not aboard (Tim, 15 Dec: a ship with nothing to move won't
## pay for it), so Cargo waits for port. In credits for a rested shift: less
## than any ship pays.
const RESTOW_PAY := 10
const MIN_JOIN_LEFT := 300   # a ship this close to port takes no one on
const TELEPORT_FARE := 5    # ashore, port to port (Tim, 15 Dec): a moment's thought

var save_path := "user://save.json"
var persist := true
var _state: Dictionary = {}

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--no-save" in args:
		persist = false
	if "--fresh" in args or not persist:
		_state = _new_state()
		_bind_fleet()
	else:
		load_or_new()

# --- clock -----------------------------------------------------------------

## Galaxy time in unix seconds. The dev time-advance shifts it forward, so
## every rule that reads the clock sees skipped time as real time passing.
func now() -> int:
	return int(Time.get_unix_time_from_system()) + int(_state.get("clock_offset", 0))

func advance_time(seconds: int) -> void:
	_state["clock_offset"] = int(_state.get("clock_offset", 0)) + seconds
	settle()
	_commit()

# --- profile ---------------------------------------------------------------

func has_profile() -> bool:
	return _state.get("profile") != null

## look: Crew options {skin, hair, style, outfit, colour, trousers, beard, hat}.
func sign_on(player_name: String, look := {}) -> Dictionary:
	var n := player_name.strip_edges().to_upper().left(12)
	if n == "":
		n = "Hand"
	_state["profile"] = {"name": n, "look": look, "joined": now()}
	_state["location"] = {"kind": "port", "port": "brassmoor"}
	_state["venue"] = "ships"
	_state["visited"] = {"brassmoor": true}
	_add_ledger("Savings", START_CREDITS)
	_state["seen_t"] = now()
	_log_player("Signed on at Brassmoor as a star hand.")
	_commit()
	return {"ok": true}

func get_state() -> Dictionary:
	return _state.duplicate(true)

func profile() -> Dictionary:
	return _state.profile.duplicate(true) if has_profile() else {}

func credits() -> int:
	return int(_state.get("credits", 0))

func ledger() -> Array:
	return _state.ledger.duplicate(true)

# --- where the hand is ------------------------------------------------------

## {kind: "port", port} or {kind: "ship", ship, voyage}.
func location() -> Dictionary:
	settle()
	return _state.location.duplicate()

## Settle anything the clock has made due: a voyage that has arrived pays its
## berth wage and puts the hand ashore. Safe to call any time; idempotent.
func settle() -> void:
	if not has_profile():
		return
	_settle_economy()    # first: a captain who waited has moved her arrival
	var loc: Dictionary = _state.location
	if loc.kind == "ship" and is_mine(loc.ship):
		_with_her(loc.ship)
		_stay_aboard()
	elif loc.kind == "ship":
		var vt := World.voyage_times(loc.ship, int(loc.voyage))
		if now() >= vt.arrive and World.is_field(vt.to):
			# out at a field: nobody goes ashore. Paid for the run out, you
			# stay in your seat through the mining and the run home.
			var key := "%s:%d" % [loc.ship, int(loc.voyage)]
			var wage := fare_due(loc.ship, int(loc.voyage))
			_state.get("joined", {}).erase(key)
			_pay_from(loc.ship, "Berth wage, %s" % World.SHIPS[loc.ship].name, wage, vt.arrive)
			_log_ship(loc.ship, int(loc.voyage), "Out at %s. Paid for the run: %d CR." % [World.port_name(vt.to), wage], vt.arrive)
			var seat = _state.berths.get(key, 0)
			_state.berths.erase(key)
			_state.berths["%s:%d" % [loc.ship, int(loc.voyage) + 1]] = seat
			_state.location = {"kind": "ship", "ship": loc.ship, "voyage": int(loc.voyage) + 1}
			state_changed.emit()
			settle()
			return
		if now() >= vt.arrive:
			var sh: Dictionary = World.SHIPS[loc.ship]
			var key := "%s:%d" % [loc.ship, int(loc.voyage)]
			var wage := fare_due(loc.ship, int(loc.voyage))
			_state.get("joined", {}).erase(key)
			_pay_from(loc.ship, "Berth wage, %s" % sh.name, wage, vt.arrive)
			_log_ship(loc.ship, int(loc.voyage), "Arrived at %s." % World.port_name(vt.to) if is_mine(loc.ship) \
				else "Arrived at %s. Paid off: %d CR." % [World.port_name(vt.to), wage], vt.arrive)
			_state.location = {"kind": "port", "port": vt.to}
			_state["venue"] = "ships"   # you arrive by ship: land at the docks
			if not _state.has("visited"):
				_state["visited"] = {}
			_state.visited[vt.to] = true
			_check_goals()
			_state.berths.erase("%s:%d" % [loc.ship, int(loc.voyage)])
			_off_duty(loc.ship, int(loc.voyage))
			state_changed.emit()
	_compact_fleet()

## You're with your ship (aboard with the game open, or giving her orders):
## the time you've been away from her starts again from now.
func _with_her(id := "") -> void:
	if id == "":
		id = my_ship()
	if id == "" or not is_mine(id):
		return
	var t := now()
	World.SHIPS[id].seen = t
	if t - int(_state.get("saved", 0)) >= 60:
		_save()    # closing the game mustn't lose it

## Your own ship docks with you aboard, and you stay aboard (Tim, 16 Dec: an
## owner captains her): your berth moves on to her next voyage.
func _stay_aboard() -> void:
	var loc: Dictionary = _state.location
	var was := int(loc.voyage)
	var v := World.voyage_at(loc.ship, now())
	if v == was:
		return
	var old := "%s:%d" % [loc.ship, was]
	var seat = _state.berths.get(old, 0)
	_state.berths.erase(old)
	_state.get("joined", {}).erase(old)
	_state.berths["%s:%d" % [loc.ship, v]] = seat
	_state.location = {"kind": "ship", "ship": loc.ship, "voyage": v}
	for k in range(maxi(was + 1, v - 10), v + 1):
		_state.get_or_add("visited", {})[World.voyage_times(loc.ship, k).from] = true
	_check_goals()
	state_changed.emit()

## The ports' warehouses and freight, settled up to now. Cheap when nothing
## is due (the next due time is cached until a timetable moves).
var _econ_due := 0
func _settle_economy() -> void:
	var t := now()
	if not _state.has("economy"):
		_state["economy"] = Economy.started(t)
		_econ_due = 0
	if t < _econ_due:
		return
	Economy.advance(_state.economy, t)
	_econ_due = Economy.next_due(_state.economy)

## A shift moved a ship's timetable: look again for what's due.
func _timetable_moved() -> void:
	_econ_due = 0

## The trade counter's three rows at a port (Economy.exchange).
func exchange(port: String) -> Dictionary:
	_settle_economy()
	return Economy.exchange(_state.economy, port, now()).duplicate(true)

## Every good's quote at a port: [{good, name, buy, sell, stock, word, from}].
func quotes(port: String) -> Array:
	_settle_economy()
	var out := []
	for g in Economy.goods():
		out.append(Economy.quote(_state.economy, port, g))
	return out

## A voyage's freight: [{good, qty, from, to, state}].
func cargo(ship: String, voyage: int) -> Array:
	_settle_economy()
	return Economy.cargo(_state.economy, ship, voyage)

## Who sets a hand's pay aboard: the voyage's owner (Tim, 14 Dec 2026). NPC
## owners pay a flat rate whatever the cargo; what it fetches is theirs.
## Player owners will set their own terms. {kind: "flat"|"share", owner, who, text}
func pay_terms(ship: String) -> Dictionary:
	var owner: String = World.SHIPS[ship].owner
	if is_mine(ship):
		return {"kind": "own", "owner": owner, "who": _state.profile.name,
			"text": "She's yours. No pay; what she earns is yours too."}
	var who: String = ShipInfo.OWNERS.get(owner, {}).get("name", "her owner")
	return {"kind": "flat", "owner": owner, "who": who,
		"text": "%s pays a flat %d CR a crossing. The freight is the owner's." % [who, int(World.SHIPS[ship].fare)]}

## Fold worked voyages that ended a while ago into each ship's timetable
## anchor, so the walk from the anchor stays short. Keeps their times, and
## what boost the last of them left for the next.
const FLEET_KEEP := 3600
func _compact_fleet() -> void:
	var t := now()
	for id in _state.fleet:
		World.fold(id, t - FLEET_KEEP, func(k): return _state.berths.has("%s:%s" % [id, k]))

# --- the job board ------------------------------------------------------------

## What's posted at a port right now. Each posting:
## {id, kind: "berth"|"dockside", ship, station, to, depart, leg, pay, crew: [...]}
func postings(port: String) -> Array:
	var t := now()
	var out := []
	for id in World.ships_at_port(port, t):
		if World.captained(id) and World.held(id):
			continue    # her owner works her; MY SHIP is the way aboard
		var w := World.ship_at(id, t)
		var sh: Dictionary = World.SHIPS[id]
		var crew := crew_for(id, int(w.voyage))
		var open := crew.filter(func(c): return c.robot and _seat_station(c.station))
		out.append({"id": "dock:%s" % id, "kind": "dockside", "ship": id, "station": "electrical",
			"pay": shift_quote(id, "electrical"),
			"depart": w.depart})
		if not open.is_empty():
			out.append({"id": "berth:%s:%d" % [id, w.voyage], "kind": "berth", "ship": id,
				"station": open[0].station, "to": w.to, "depart": w.depart, "leg": sh.leg,
				"pay": int(sh.fare), "voyage": w.voyage, "crew": crew})
	return out

## Is there work aboard a docked ship right now, for a hand who signs on?
## Only then is her berth advertised (Tim, 14 Dec: we show people where the
## work is; nobody signs on to sit aboard waiting for her to start). Work
## means her turnaround is under way with crates still to move (Cargo is
## worked from any berth), or she's about to cast off. A friend's ship you
## can wait aboard may come later.
const BERTH_SAIL_SOON := 60
func ship_has_work(ship: String, voyage: int) -> bool:
	var t := now()
	var w := World.ship_at(ship, t)
	if w.state != "docked" or int(w.voyage) != voyage:
		return false
	if w.depart - t <= BERTH_SAIL_SOON:
		return true
	var turn := World.turnaround(ship, voyage, t)
	return turn.phase in ["unload", "load"] and int(turn.left) > 0

## The crew of a voyage as it stands now: one entry per seat,
## {station, seat, who ("" = the ship's robot), robot, you}. Ships are
## crewed by robots; a hand who takes a seat stands its robot down.
func crew_for(ship: String, voyage: int) -> Array:
	var out := []
	var mine = _state.berths.get("%s:%d" % [ship, voyage])
	var slots: Array = World.SHIPS[ship].slots
	for i in slots.size():
		var you: bool = mine != null and int(mine) == i
		out.append({"station": slots[i], "seat": i, "who": _state.profile.name if you else "",
			"robot": not you, "you": you})
	return out

## Sign on for a voyage. Refused if the ship has gone, the slot filled, or
## the hand is not at that port.
func sign_berth(ship: String, voyage: int) -> Dictionary:
	var loc := location()
	var w := World.ship_at(ship, now())
	if loc.kind != "port" or w.state != "docked" or w.at != loc.port or int(w.voyage) != voyage:
		return {"ok": false, "why": "That ship isn't taking crew here now."}
	var crew := crew_for(ship, voyage)
	for i in crew.size():
		if crew[i].robot and _seat_station(crew[i].station):
			_state.berths["%s:%d" % [ship, voyage]] = i
			_on_duty(ship, voyage)
			_state.location = {"kind": "ship", "ship": ship, "voyage": voyage}
			_log_ship(ship, voyage, "%s signed on as %s; the robot stood down." % [_state.profile.name, World.STATIONS[crew[i].station].name])
			_commit()
			return {"ok": true}
	return {"ok": false, "why": "The berth has just been filled."}

## A station you sign on to as a berth (Cargo and Mining are worked from
## whatever seat you hold, when she's at a dock or a field).
static func _seat_station(st: String) -> bool:
	var d: Dictionary = World.STATIONS[st]
	return d.open and not d.get("docked_only", false) and not d.get("field_only", false)

## What a finished shift at a station on this ship would pay you now: her
## owner's pay, your grade and how rested you are. No ship: restowing.
func shift_quote(ship: String, station: String) -> int:
	if is_mine(ship):
		return 0    # her purse keeps the whole saving (docs/ownership)
	var n := ShiftRules.quote(StationSkill.grade(skill(station)),
		ShipInfo.pay_rate(ship, station) if ship != "" else float(RESTOW_PAY), rested())
	if ship != "" and World.captained(ship):
		n = mini(n, int(Economy.books(_state.economy, ship).purse))    # no more than she has
	return n

## Places to work a station right now, for the station sheet:
## {dockside: [...], underway: [...]}. Dockside entries are ships docked at
## your port. Underway entries are ships in flight with that station open;
## you can join one straight away (you teleport aboard).
## Underway entry: {ship, voyage, station, pay (a good shift, at your grade),
## left (seconds still in space at her present pace), to, grade (needed),
## ok (you qualify), wage (fare for the rest of the leg), speed}.
func station_offers(station: String) -> Dictionary:
	var t := now()
	var loc := location()
	var g := StationSkill.grade(skill(station))
	var dock := []
	if loc.kind == "port" and World.STATIONS[station].open:
		for id in World.ships_at_port(loc.port, t):
			if not World.has_work(id, station):
				continue
			var w := World.ship_at(id, t)
			if World.STATIONS[station].get("docked_only", false) and World.turnaround(id, int(w.voyage), t).left <= 0:
				continue
			dock.append({"ship": id, "voyage": w.voyage, "left": w.depart - t,
				"pay": shift_quote(id, station)})
	var up := []
	if World.STATIONS[station].get("field_only", false):
		# Mining: miners out on a field with ore still to cut; you teleport
		# aboard and stay for the run home.
		for id in World.SHIPS:
			var w := World.ship_at(id, t)
			if w.state != "docked" or not World.is_field(w.at) or w.depart - t < MIN_JOIN_LEFT:
				continue
			if loc.kind == "ship" and loc.ship == id:
				continue
			var mn := World.mining(id, int(w.voyage), t)
			if int(mn.left) <= 0:
				continue    # full, and lying there for her captain's orders
			var sh: Dictionary = World.SHIPS[id]
			up.append({"ship": id, "voyage": w.voyage, "station": station, "to": w.to, "field": w.at,
				"left": w.depart - t, "scoops": int(mn.left), "grade": int(sh.grade), "ok": g >= int(sh.grade),
				"pay": shift_quote(id, station),
				"wage": int(sh.fare), "speed": 1.0})
		up.sort_custom(func(a, b): return a.left > b.left)
		return {"dockside": [], "underway": up, "grade": g}
	for id in ([] if World.STATIONS[station].get("docked_only", false) else World.SHIPS.keys()):
		var w := World.ship_at(id, t)
		# a miner on her field takes a Helm hand too: it multiplies her mining (Tim, 15 Dec)
		var on_field: bool = station == "helm" and w.state == "docked" and World.is_field(w.at) and w.depart - t >= MIN_JOIN_LEFT \
			and int(World.mining(id, int(w.voyage), t).left) > 0
		if not on_field and (w.state != "transit" or w.arrive - t < MIN_JOIN_LEFT):
			continue
		if loc.kind == "ship" and loc.ship == id:
			continue
		var crew := crew_for(id, int(w.voyage))
		var open := false
		for c in crew:
			if c.station == station and c.robot:
				open = true
		if not open:
			continue
		var sh: Dictionary = World.SHIPS[id]
		if on_field:
			up.append({"ship": id, "voyage": w.voyage, "station": station, "to": w.to, "field": w.at,
				"left": w.depart - t, "grade": int(sh.grade), "ok": g >= int(sh.grade),
				"mult": float(World.mining(id, int(w.voyage), t).mult),
				"pay": shift_quote(id, station),
				"wage": int(sh.fare), "speed": 1.0})
			continue
		up.append({"ship": id, "voyage": w.voyage, "station": station, "to": w.to,
			"left": w.arrive - t, "grade": int(sh.grade), "ok": g >= int(sh.grade),
			"pay": shift_quote(id, station),
			"wage": roundi(float(sh.fare) * (1.0 - float(w.progress))), "speed": w.speed})
	up.sort_custom(func(a, b): return a.left > b.left)
	return {"dockside": dock, "underway": up, "grade": g}

## Join a ship already in flight: you teleport aboard, stand down the robot
## at an open seat and are aboard until she docks. The fare counts from the
## distance she has left. Leaving another berth mid-flight pays for the
## distance covered there.
func join_underway(ship: String, voyage: int, station := "electrical") -> Dictionary:
	var t := now()
	var w := World.ship_at(ship, t)
	var at_field: bool = w.state == "docked" and World.is_field(w.at)
	if at_field:
		if int(w.voyage) != voyage or w.depart - t < MIN_JOIN_LEFT:
			return {"ok": false, "why": "She's about to head home."}
	elif w.state != "transit" or int(w.voyage) != voyage or w.arrive - t < MIN_JOIN_LEFT:
		return {"ok": false, "why": "She's too close to port to take anyone on."}
	var sh: Dictionary = World.SHIPS[ship]
	if StationSkill.grade(skill(station)) < int(sh.grade):
		return {"ok": false, "why": "She wants grade %d %s." % [sh.grade, World.STATIONS[station].name]}
	if not _can_collect(ship):
		return {"ok": false, "why": "You need %d CR to teleport." % TELEPORT_FARE}
	var crew := crew_for(ship, voyage)
	for i in crew.size():
		if crew[i].station == station and crew[i].robot:
			_leave_current(t)
			var key := "%s:%d" % [ship, voyage]
			_state.berths[key] = i
			_on_duty(ship, voyage)
			_collect(ship)
			if not _state.has("joined"):
				_state.joined = {}
			_state.joined[key] = float(w.progress)
			_state.location = {"kind": "ship", "ship": ship, "voyage": voyage}
			_log_ship(ship, voyage, "%s teleported aboard (on %s) and took %s from the robot." % [_state.profile.name, "her purse" if is_mine(ship) else "the owner's account", World.STATIONS[station].name])
			_commit()
			state_changed.emit()
			return {"ok": true}
	return {"ok": false, "why": "Someone beat you to that berth."}

## How far along the leg she was when you came aboard (0 if you sailed
## with her from port).
func joined_progress(ship: String, voyage: int) -> float:
	return float(_state.get("joined", {}).get("%s:%d" % [ship, voyage], 0.0))

## The fare earned on a voyage from where you came aboard up to `upto`
## (share of the leg; 1.0 = her arrival).
func fare_due(ship: String, voyage: int, upto := 1.0) -> int:
	return roundi(float(World.SHIPS[ship].fare) * maxf(0.0, upto - joined_progress(ship, voyage)))

## Give up whatever berth you hold now (paying for time served in flight).
func _leave_current(t: int) -> void:
	var loc: Dictionary = _state.location
	if loc.kind != "ship":
		return
	var key := "%s:%d" % [loc.ship, int(loc.voyage)]
	var vt := World.voyage_times(loc.ship, int(loc.voyage))
	if t > vt.depart:
		var sh: Dictionary = World.SHIPS[loc.ship]
		var wage := fare_due(loc.ship, int(loc.voyage), World.progress_at(loc.ship, int(loc.voyage), t))
		if wage > 0:
			_pay_from(loc.ship, "Berth wage (part), %s" % sh.name, wage, t)
		_log_ship(loc.ship, int(loc.voyage), "%s teleported off; the robot took the seat back." % _state.profile.name, t)
	_state.berths.erase(key)
	_off_duty(loc.ship, int(loc.voyage))
	if _state.has("joined"):
		_state.joined.erase(key)

## Step ashore before departure (the berth goes back on the board).
func leave_berth() -> Dictionary:
	var loc := location()
	if loc.kind != "ship":
		return {"ok": false, "why": "You're not aboard."}
	var w := World.ship_at(loc.ship, now())
	if w.state != "docked" or int(w.voyage) != int(loc.voyage):
		return {"ok": false, "why": "Too late: the ship has left port."}
	if World.is_field(w.at):
		return leave_ship()
	_state.berths.erase("%s:%d" % [loc.ship, int(loc.voyage)])
	_off_duty(loc.ship, int(loc.voyage))
	_state.location = {"kind": "port", "port": w.at}
	_commit()
	return {"ok": true}

## Leave the ship wherever she is (Tim, 14 Dec: a way off from DECK). Docked,
## you step ashore and the berth goes back on the board. Underway, you
## teleport to the nearer port, paid the wage for the distance you rode.
func leave_ship() -> Dictionary:
	var loc := location()
	if loc.kind != "ship":
		return {"ok": false, "why": "You're not aboard."}
	var t := now()
	var w := World.ship_at(loc.ship, t)
	if w.state == "docked" and int(w.voyage) == int(loc.voyage) and not World.is_field(w.at):
		return leave_berth()
	var port: String = leave_to()
	_leave_current(t)
	_state.location = {"kind": "port", "port": port}
	_log_player("Teleported off the %s to %s." % [World.SHIPS[loc.ship].name, World.port_name(port)])
	_commit()
	return {"ok": true, "port": port}

## Where leave_ship would put you: her port if docked, else the nearer one.
func leave_to() -> String:
	var loc := location()
	if loc.kind != "ship":
		return ""
	var w := World.ship_at(loc.ship, now())
	if w.state == "docked":
		return World.field_port(w.at) if World.is_field(w.at) else w.at
	var near: String = w.from if float(w.progress) < 0.5 else w.to
	if not Array(w.get("via", [])).is_empty():
		# an express: the nearest port on her path, passes included
		var at := World.map_pos(loc.ship, now())
		for p in World.voyage_path(loc.ship, int(w.voyage)):
			if World.port_at(p).distance_to(at) < World.port_at(near).distance_to(at):
				near = p
	return World.field_port(near) if World.is_field(near) else near

## Teleport ashore from this port to another (Tim, 15 Dec: from the chart,
## TELEPORT_FARE credits, not much but enough for a moment's thought). You
## land at the other port's Docks. Arriving this way doesn't count as having
## sailed there (the Kettle Reach goal wants a berth). Aboard a ship works
## too (Tim, 19 Dec: teleport to most places from most places): you give up
## the berth as leave_ship does, paid for the distance ridden.
func teleport_to(port: String) -> Dictionary:
	var loc := location()
	var why := teleport_why(port)
	if why != "":
		return {"ok": false, "why": why}
	var from: String = World.port_name(loc.port) if loc.kind == "port" else "the %s" % World.SHIPS[loc.ship].name
	_leave_current(now())
	_add_ledger("Teleport to %s" % World.port_name(port), -TELEPORT_FARE)
	_state.location = {"kind": "port", "port": port}
	_state["venue"] = "ships"
	_log_player("Teleported from %s to %s for %d CR." % [from, World.port_name(port), TELEPORT_FARE])
	_commit()
	return {"ok": true, "port": port}

## Why teleport_to(port) would be refused right now ("" if it wouldn't).
func teleport_why(port: String) -> String:
	var loc := location()
	if not World.PORTS.has(port) or World.is_field(port):
		return "No such port."
	if loc.kind == "port" and port == loc.port:
		return "You're here."
	if loc.kind == "ship":
		var w := World.ship_at(loc.ship, now())
		if w.state == "docked" and int(w.voyage) == int(loc.voyage) and w.at == port:
			return "She's docked here. Go ashore."
	if credits() < TELEPORT_FARE:
		return "You have %s." % Fmt.cr(credits())
	return ""

## Who pays a hand's teleport aboard a ship to work her: her owner, like a
## call collect (Tim, 15 Dec), out of the ship's purse.
func teleport_payer(ship: String) -> String:
	return str(World.SHIPS[ship].get("owner", ""))

# --- shifts -----------------------------------------------------------------

## Your seat aboard, as a station name ("" if you're not aboard).
func berth_station() -> String:
	var loc := location()
	if loc.kind != "ship":
		return ""
	var seat := int(_state.berths.get("%s:%d" % [loc.ship, int(loc.voyage)], -1))
	var slots: Array = World.SHIPS[loc.ship].slots
	return slots[seat] if seat >= 0 and seat < slots.size() else ""

## Aboard: move to another station's seat, standing its robot down (yours
## takes back the seat you leave). Refused if the ship has no such seat.
func take_seat(station: String) -> Dictionary:
	var loc := location()
	if loc.kind != "ship":
		return {"ok": false, "why": "You're not aboard."}
	var key := "%s:%d" % [loc.ship, int(loc.voyage)]
	var slots: Array = World.SHIPS[loc.ship].slots
	var seat := slots.find(station)
	if World.STATIONS.get(station, {}).get("docked_only", false) or World.STATIONS.get(station, {}).get("field_only", false):
		return {"ok": false, "why": "%s is worked from wherever you're berthed." % World.STATIONS[station].name}
	if seat < 0 or not World.STATIONS[station].open:
		return {"ok": false, "why": "She has no %s seat." % World.STATIONS.get(station, {"name": station}).name}
	if int(_state.berths.get(key, -1)) == seat:
		return {"ok": true}
	_state.berths[key] = seat
	_log_ship(loc.ship, int(loc.voyage), "%s moved to %s; the robot there stood down." % [_state.profile.name, World.STATIONS[station].name])
	_commit()
	state_changed.emit()
	return {"ok": true}

## Start a puzzle shift. context: {kind: "dockside"|"aboard", ship, station}.
## Returns {ok, id, seed, grade, station, rested}.
func begin_shift(context: Dictionary) -> Dictionary:
	var loc := location()
	var ship: String = context.get("ship", "")
	if context.kind == "aboard" and (loc.kind != "ship" or loc.ship != ship):
		return {"ok": false, "why": "You're not aboard that ship."}
	var voyage := -1
	var seat := -1
	var station: String = context.get("station", "electrical")
	if not World.STATIONS.has(station) or not World.STATIONS[station].open:
		return {"ok": false, "why": "Nobody works that station yet."}
	if context.kind == "warehouse":
		# the port's own sheds: restowing, at any port, any time
		if station != "cargo" or loc.kind != "port" or loc.port != context.get("port", ""):
			return {"ok": false, "why": "You're not at that port."}
		return _open_shift(context, station, -1, -1, 0, true)
	if station == "mining" and context.kind != "aboard":
		# Work the Face: sample rock from Cinder Cut's face, from anywhere,
		# for nominal pay (docs/mining/README.md: always playable)
		context = {"kind": "face", "station": "mining"}
		return _open_shift(context, station, -1, -1, 0, true)
	if not World.has_work(ship, station):
		return {"ok": false, "why": "She has no %s seat." % World.STATIONS[station].name}
	if context.kind == "dockside":
		var w := World.ship_at(ship, now())
		if loc.kind != "port" or w.state != "docked" or w.at != loc.port:
			return {"ok": false, "why": "That ship isn't at your dock."}
		voyage = int(w.voyage)
		seat = World.SHIPS[ship].slots.find(station)
	else:
		voyage = int(loc.voyage)
		seat = int(_state.berths.get("%s:%d" % [ship, voyage], -1))
		# Cargo has no seat of its own: you load from the berth you hold
		if station in World.SHIPS[ship].slots and (seat < 0 or World.SHIPS[ship].slots[seat] != station):
			seat = World.SHIPS[ship].slots.find(station)
	var cap := 0
	var restow := false
	if World.STATIONS[station].get("docked_only", false):
		# her manifest while she's in port, and nothing else: no restowing
		# aboard (Tim, 15 Dec); the port's sheds are the work ashore
		cap = cargo_left(ship, voyage)
		if cap <= 0:
			return {"ok": false, "why": cargo_idle_why(ship, voyage)}
	elif World.STATIONS[station].get("field_only", false):
		# her hopper while she's out on a field; otherwise the face
		var w3 := World.ship_at(ship, now())
		if w3.state == "docked" and int(w3.voyage) == voyage and World.is_field(w3.at):
			var mn0 := World.mining(ship, voyage, now())
			cap = int(ceil(float(mn0.left) / float(mn0.mult)))   # her Helm multiplies what you cut
		restow = cap <= 0
		if restow:
			return _open_shift({"kind": "face", "station": "mining"}, station, -1, -1, 0, true)
	return _open_shift(context, station, voyage, seat, cap, restow)

## Crates still on her manifest for a hand on this voyage: 0 unless she's
## docked on it with crates to move.
func cargo_left(ship: String, voyage: int) -> int:
	var w := World.ship_at(ship, now())
	if w.state != "docked" or int(w.voyage) != voyage:
		return 0
	return int(World.turnaround(ship, voyage, now()).left)

## Why there's nothing in her hold to work right now.
func cargo_idle_why(ship: String, voyage: int) -> String:
	var w := World.ship_at(ship, now())
	if w.state == "docked" and int(w.voyage) == voyage:
		return "Her manifest is done. Try the sheds."
	return "Nothing to move till she makes port."

func _open_shift(context: Dictionary, station: String, voyage: int, seat: int, cap: int, restow: bool) -> Dictionary:
	_state.shift_seq = int(_state.get("shift_seq", 0)) + 1
	var id := "S%d" % _state.shift_seq
	var seed := hash("%s:%d:%d" % [_state.profile.name, _state.shift_seq, now()]) & 0x7fffffff
	_state["last_station"] = station
	var grade := StationSkill.grade(float(_state.skills.get(station, 1.0)))
	_state.fatigue.min = ShiftRules.recover(float(_state.fatigue.min), now() - int(_state.fatigue.t))
	_state.fatigue.t = now()
	_state.open_shift = {"id": id, "seed": seed, "grade": grade, "station": station,
		"context": context, "started": now(), "voyage": voyage, "seat": seat, "cap": cap, "restow": restow}
	_commit()
	return {"ok": true, "id": id, "seed": seed, "grade": grade, "station": station, "cap": cap, "restow": restow,
		"rested": ShiftRules.rested(float(_state.fatigue.min))}

## Walk away from a shift unfinished: nothing is paid or logged.
func abandon_shift(id: String) -> void:
	var sh = _state.get("open_shift")
	if sh != null and sh.id == id:
		_state.open_shift = null
		_commit()

## Hand in a shift: its action log and the seconds it took. The authority
## replays the log, so the result never depends on what the client claims.
func submit_shift(id: String, log: Array, seconds: float) -> Dictionary:
	var sh = _state.get("open_shift")
	if sh == null or sh.id != id:
		return {"ok": false, "why": "No such shift."}
	_state.open_shift = null
	var o := _settle_puzzle(sh, log)
	if o.is_empty():
		_commit()
		return {"ok": false, "why": "That shift didn't add up."}
	# the authority's clock, not the client's, says how long the shift took
	seconds = clampf(seconds, 0.0, float(now() - int(sh.started)) + 5.0)
	var fatigue := ShiftRules.recover(float(_state.fatigue.min), now() - int(_state.fatigue.t))
	var restow := bool(sh.get("restow", false))
	var rate := float(RESTOW_PAY) if restow else ShipInfo.pay_rate(sh.context.ship, sh.station)
	var pay := ShiftRules.pay(int(sh.grade), o.share, o.cleared, fatigue, rate)
	var mine := not restow and is_mine(sh.context.ship)
	if mine:
		pay.base = 0
		pay.bonus = 0
	elif not restow and World.captained(sh.context.ship):
		# a hand's ship pays what her purse has
		_settle_economy()
		var has := int(Economy.books(_state.economy, sh.context.ship).purse)
		pay.base = mini(int(pay.base), has)
		pay.bonus = mini(int(pay.bonus), has - int(pay.base))
	_state.fatigue.min = ShiftRules.add_play(fatigue, seconds)
	_state.fatigue.t = now()
	var before := float(_state.skills.get(sh.station, 1.0))
	var q := ShipStats.quality(o.cleared, o.share, o.spare, int(sh.grade), float(pay.rested))
	var impact := ({"applied": false, "mining": true, "face": true} if sh.station == "mining" else {"applied": false, "cargo": true, "restow": true}) if restow \
		else _apply_cargo(sh.context.ship, int(sh.get("voyage", -1)), int(sh.get("seat", 0)), int(o.crates)) if sh.station == "cargo" \
		else _apply_mining(sh.context.ship, int(sh.get("voyage", -1)), int(sh.get("seat", 0)), int(o.scoops)) if sh.station == "mining" \
		else _apply_grip(sh.context.ship, int(sh.get("voyage", -1)), int(sh.get("seat", 0)), ShipStats.gain(q)) if _on_field_helm(sh) \
		else _apply_work(sh.context.ship, int(sh.get("voyage", -1)), sh.station, int(sh.get("seat", 0)), ShipStats.gain(q))
	var after := StationSkill.apply(before, o.cleared, o.share, o.spare)
	_state.skills[sh.station] = after
	_state["shifts_worked"] = int(_state.get("shifts_worked", 0)) + 1
	var ship_name: String = World.port_name(sh.context.get("port", "")) + " sheds" if sh.context.kind == "warehouse" \
		else "the Face" if sh.context.kind == "face" else World.SHIPS[sh.context.ship].name
	var nominal := ("Working the Face, Cinder Cut" if sh.station == "mining" else "Restowing, %s" % ship_name)
	if mine:
		impact.mine = true
		impact.worth = _worth(sh.context.ship, impact)
	else:
		_add_ledger(nominal if restow else "%s shift, %s" % [World.STATIONS[sh.station].name, ship_name], pay.base)
		if pay.bonus > 0:
			_add_ledger("Rested bonus", pay.bonus)
		if not restow:
			_settle_economy()
			Economy.pay_hand(_state.economy, sh.context.ship, int(pay.base) + int(pay.bonus))
	var what: String = o.what
	if impact.get("grip", false):
		what = "found %d of %d seams of ore; her mining is x%.1f" % [int(o.found), int(o.contacts), float(impact.mult_after)]
	if sh.context.kind == "aboard" and int(sh.get("voyage", -1)) >= 0:
		_log_ship(sh.context.ship, int(sh.voyage), "%s worked %s: %s." % [_state.profile.name, World.STATIONS[sh.station].name, what])
	else:
		_log_player(("Restowed at %s: %s." % [ship_name, what]) if sh.context.kind == "warehouse" \
			else ("Worked the Face at Cinder Cut: %s." % what) if sh.context.kind == "face" \
			else "Dockside shift on the %s (%s): %s." % [ship_name, World.STATIONS[sh.station].name, what])
	_commit()
	return {"ok": true, "station": sh.station, "cleared": o.cleared, "lit": o.share, "score": o.score,
		"chain": o.chain, "best_boost": o.get("best_boost", 0), "trips": o.get("trips", 0),
		"why_ended": o.get("why", ""), "found": o.get("found", 0), "crates": o.get("crates", 0), "scoops": o.get("scoops", 0), "rocks": o.get("rocks", 0), "keys": o.get("keys", 0), "contacts": o.get("contacts", 0), "target": o.get("target", 0), "base": pay.base, "bonus": pay.bonus, "rested": pay.rested,
		"grade_before": int(sh.grade), "grade_after": StationSkill.grade(after),
		"rating": after, "rated_up": after > before, "context": sh.context, "ship": impact, "restow": restow}

## Replay a shift's log with its station's puzzle. {} if it doesn't add up.
## {cleared, share (0..1 of the job done), spare (0..1, how comfortably),
## score, chain, what (for the logs)}.
func _settle_puzzle(sh: Dictionary, log: Array) -> Dictionary:
	match String(sh.station):
		"electrical":
			var s := ShiftRules.replay_shunt(int(sh.seed), int(sh.grade), log)
			if s == null:
				return {}
			return {"cleared": s.cleared, "share": s.lit_share(), "spare": float(s.pushes) / maxf(1, s.start_pushes),
				"score": s.score, "chain": s.best_chain,
				"what": "restored the panel" if s.cleared else "lit %d%% of the panel" % roundi(100 * s.lit_share())}
		"engine":
			var b := ShiftRules.replay_burn(int(sh.seed), int(sh.grade), log)
			if b == null or b.live():
				return {}
			return {"cleared": b.cleared(), "share": b.share(), "spare": b.spare_share(), "score": b.score,
				"chain": 0, "best_boost": int(b.stats.best_dash), "trips": b.tripped, "why": b.why,
				"what": "lit the drive" if b.cleared() else "kept the drive %d%% lit" % roundi(100 * b.share())}
		"helm":
			var w := ShiftRules.replay_sweep(int(sh.seed), int(sh.grade), log)
			if w == null or w.live():
				return {}
			return {"cleared": w.cleared(), "share": w.share(), "spare": w.spare_share(), "score": w.score(),
				"chain": 0, "found": w.right, "contacts": w.mines, "target": w.target, "lost": w.lost,
				"what": "plotted a clean course" if w.cleared() else "found %d of %d contacts" % [w.right, w.mines]}
		"cargo":
			var hz := ShiftRules.replay_hoist(int(sh.seed), int(sh.grade), log, int(sh.get("cap", 0)))
			if hz == null:
				return {}
			return {"cleared": hz.cleared(), "share": hz.share(), "spare": hz.spare_share(), "score": hz.score,
				"chain": hz.best_chain, "crates": hz.freed(), "keys": hz.keys_total,
				"what": "moved %d crate%s" % [hz.freed(), "" if hz.freed() == 1 else "s"]}
		"mining":
			var hw := ShiftRules.replay_hew(int(sh.seed), int(sh.grade), log, int(sh.get("cap", 0)))
			if hw == null or hw.live():
				return {}
			return {"cleared": hw.cleared(), "share": hw.share(), "spare": hw.spare_share(), "score": hw.score,
				"chain": hw.best_pop, "scoops": hw.scoops(), "rocks": hw.rocks_done,
				"what": "cut %d scoop%s of ore" % [hw.scoops(), "" if hw.scoops() == 1 else "s"]}
	return {}

## Add a shift's boost to a voyage and measure what it did for her:
## {applied, ship, station, level_before/after (0..1), speed_before/after
## (x1 = robots), saved (seconds sooner, no more work assumed), eta
## (seconds from now), docked, capped}. Not applied if she's already in.
func _apply_work(ship: String, voyage: int, station: String, seat: int, g: float) -> Dictionary:
	var t := now()
	if voyage < 0 or not World.SHIPS.has(ship):
		return {"applied": false}
	var sh: Dictionary = World.SHIPS[ship]
	var vt := World.voyage_times(ship, voyage)
	if t >= vt.arrive:
		return {"applied": false, "ship": ship, "why": "She'd already docked."}
	if not _state.fleet.has(ship):
		_state.fleet[ship] = {"av": voyage, "as": vt.dwell_start, "ev": {}, "done": {}}
	var rt: Dictionary = _state.fleet[ship]
	var ev: Array = rt.ev.get(str(voyage), [])
	var now_ev := World.events_for(ship, voyage)    # with what she carried in
	var dep := int(vt.depart)
	var out := {"applied": true, "ship": ship, "station": station, "docked": t < dep,
		"level_before": ShipStats.station_level(sh, now_ev, dep, t, station),
		"speed_before": ShipStats.speed(sh, now_ev, dep, t)}
	ev.append({"t": t, "station": station, "seat": maxi(0, seat), "gain": g})
	rt.ev[str(voyage)] = ev
	_timetable_moved()
	var vt2 := World.voyage_times(ship, voyage)
	now_ev = World.events_for(ship, voyage)
	out.level_after = ShipStats.station_level(sh, now_ev, dep, t, station)
	out.speed_after = ShipStats.speed(sh, now_ev, dep, t)
	out.saved = int(vt.arrive) - int(vt2.arrive)
	out.eta = int(vt2.arrive) - t
	out.to = vt2.to
	out.capped = out.level_after >= float(ShipStats.CFG.cap) - 0.001
	return out

## A Cargo shift's crates come off her manifest (Tim, 14 Dec 2026: concrete
## work, not a multiplier), so she casts off sooner. Only what's still on the
## manifest counts (the robots kept working meanwhile). {applied, cargo,
## ship, crates (credited), saved (seconds sooner), left (crates still to
## move), depart_in (seconds), docked}.
func _apply_cargo(ship: String, voyage: int, seat: int, crates: int) -> Dictionary:
	var t := now()
	if voyage < 0 or not World.SHIPS.has(ship):
		return {"applied": false}
	var vt := World.voyage_times(ship, voyage)
	if t >= int(vt.depart):
		return {"applied": false, "cargo": true, "ship": ship, "why": "She'd already cast off."}
	var ta := World.turnaround(ship, voyage, t)
	var n := mini(crates, int(ta.left))
	if n <= 0:
		return {"applied": false, "cargo": true, "ship": ship, "crates": 0}
	if World.waiting(ship, voyage, t):
		# lying in port: you're moving what her captain has traded
		var p: Dictionary = _state.fleet[ship].pend
		var named := Economy.name_crates(_state.economy, ship, voyage, 0, n)
		_state.fleet[ship].pend = {"n": int(ta.left) - n, "of": int(p.of), "good": p.good, "t": t}
		return {"applied": true, "cargo": true, "ship": ship, "station": "cargo", "crates": n, "goods": named, "phase": "load",
			"saved": roundi(float(World.SHIPS[ship].dwell) / World.manifest_size(ship) * n), "left": int(ta.left) - n, "total": int(p.of),
			"depart_in": -1, "docked": true, "to": vt.to}
	_settle_economy()
	var goods := Economy.name_crates(_state.economy, ship, voyage, int(ta.total) - int(ta.left), n)
	if not _state.fleet.has(ship):
		_state.fleet[ship] = {"av": voyage, "as": vt.dwell_start, "ev": {}, "done": {}}
	var rt: Dictionary = _state.fleet[ship]
	var ev: Array = rt.ev.get(str(voyage), [])
	ev.append({"t": t, "station": "cargo", "seat": maxi(0, seat), "gain": 0.0, "crates": n})
	rt.ev[str(voyage)] = ev
	_timetable_moved()
	var vt2 := World.voyage_times(ship, voyage)
	var ta2 := World.turnaround(ship, voyage, t)
	return {"applied": true, "cargo": true, "ship": ship, "station": "cargo", "crates": n,
		"goods": goods, "phase": ta.phase,
		"saved": int(vt.depart) - int(vt2.depart), "left": int(ta2.left), "total": int(ta2.total),
		"depart_in": int(vt2.depart) - t, "docked": true, "to": vt2.to}

## A Mining shift's scoops go into her hopper (docs/mining/README.md: the
## same concrete work as Cargo), so she heads home sooner. Only what's still
## to cut counts. {applied, mining, ship, scoops, saved, left, total,
## depart_in, field}.
func _apply_mining(ship: String, voyage: int, seat: int, scoops: int) -> Dictionary:
	var t := now()
	if voyage < 0 or not World.SHIPS.has(ship):
		return {"applied": false, "mining": true}
	var vt := World.voyage_times(ship, voyage)
	if t >= int(vt.depart):
		return {"applied": false, "mining": true, "ship": ship, "why": "She'd already headed home."}
	var mn := World.mining(ship, voyage, t)
	# her Helm's multiplier: someone else's work on another station (Tim)
	var mult := float(mn.mult)
	var n := mini(roundi(scoops * mult), int(mn.left))
	if n <= 0:
		return {"applied": false, "mining": true, "ship": ship, "scoops": 0}
	if not _state.fleet.has(ship):
		_state.fleet[ship] = {"av": voyage, "as": vt.dwell_start, "ev": {}, "done": {}}
	var rt: Dictionary = _state.fleet[ship]
	var ev: Array = rt.ev.get(str(voyage), [])
	ev.append({"t": t, "station": "mining", "seat": maxi(0, seat), "gain": 0.0, "scoops": n, "cut": scoops})
	rt.ev[str(voyage)] = ev
	_timetable_moved()
	var vt2 := World.voyage_times(ship, voyage)
	var mn2 := World.mining(ship, voyage, t)
	return {"applied": true, "mining": true, "ship": ship, "station": "mining", "scoops": n, "cut": scoops,
		"mult": mult, "helm_by": _helm_hands(ship, voyage),
		"saved": int(vt.depart) - int(vt2.depart), "left": int(mn2.left), "total": int(mn2.total),
		"depart_in": int(vt2.depart) - t, "field": vt.from, "to": vt2.to}

## A Helm shift aboard a miner on her field (before she heads home).
func _on_field_helm(sh: Dictionary) -> bool:
	if sh.station != "helm" or sh.context.kind != "aboard" or int(sh.get("voyage", -1)) < 0:
		return false
	var vt := World.voyage_times(sh.context.ship, int(sh.voyage))
	return World.is_field(vt.from) and now() < int(vt.depart) and World.is_miner(sh.context.ship)

## Tim (15 Dec 2026): on a field the Helm holds her over richer rock, a
## multiplier on her mining, robots' and hands' (World.mine_mult), not
## speed. {applied, grip, ship, mult_before, mult_after, saved, depart_in,
## field, to, capped}.
func _apply_grip(ship: String, voyage: int, seat: int, g: float) -> Dictionary:
	var t := now()
	var vt := World.voyage_times(ship, voyage)
	if not _state.fleet.has(ship):
		_state.fleet[ship] = {"av": voyage, "as": vt.dwell_start, "ev": {}, "done": {}}
	var rt: Dictionary = _state.fleet[ship]
	var ev: Array = rt.ev.get(str(voyage), [])
	var before := World.mine_mult(ship, ev, t)
	ev.append({"t": t, "station": "helm", "seat": maxi(0, seat), "gain": g, "grip": true, "by": _state.profile.name})
	rt.ev[str(voyage)] = ev
	_timetable_moved()
	var vt2 := World.voyage_times(ship, voyage)
	var after := World.mine_mult(ship, ev, t)
	return {"applied": true, "grip": true, "ship": ship, "station": "helm", "mult_before": before, "mult_after": after,
		"saved": int(vt.depart) - int(vt2.depart), "depart_in": int(vt2.depart) - t, "field": vt.from, "to": vt2.to,
		"capped": after >= 1.0 + World.MINE_HELM - 0.001}

## Who has worked her Helm on this stay on the field (names, latest last).
func _helm_hands(ship: String, voyage: int) -> Array:
	var out := []
	for e in World.events_for(ship, voyage):
		if e.get("grip", false) and String(e.get("by", "")) != "" and not String(e.by) in out:
			out.append(String(e.by))
	return out

## How rested the hand is right now, 0..1 (for showing before a shift).
func rested() -> float:
	if not has_profile():
		return 1.0
	return ShiftRules.rested(ShiftRules.recover(float(_state.fatigue.min), now() - int(_state.fatigue.t)))

func skill(station: String) -> float:
	return float(_state.skills.get(station, 1.0)) if has_profile() else 1.0

# --- logs --------------------------------------------------------------------

## A voyage's ship's log: her robots' watch, casting off, plus what was
## written to it. Newest last.
func ship_log(ship: String, voyage: int) -> Array:
	var vt := World.voyage_times(ship, voyage)
	var t := now()
	var out := []
	if t >= vt.dwell_start:
		out.append({"t": vt.dwell_start, "text": "Robots on every station at %s." % World.port_name(vt.from)})
	if t >= vt.depart:
		out.append({"t": vt.depart, "text": "Cast off from %s, bound for %s." % [World.port_name(vt.from), World.port_name(vt.to)]})
	for e in _state.ship_logs.get("%s:%d" % [ship, voyage], []):
		out.append(e)
	out.sort_custom(func(a, b): return a.t < b.t)
	return out

func player_log() -> Array:
	return _state.player_log.duplicate(true)

# --- venues, work pick, goals, dispatch ------------------------------------------

## The venue you were last in at a location ("social", "ships", "trade").
func venue() -> String:
	return str(_state.get("venue", "ships"))

func set_venue(v: String) -> void:
	if v != venue():
		_state["venue"] = v
		_commit()

## Save a new look from the locker.
func set_look(look: Dictionary) -> Dictionary:
	if not has_profile():
		return {"ok": false, "why": "Sign on first."}
	_state.profile.look = Crew.normalize(look)
	_commit()
	return {"ok": true}

## The one-tap WORK lever's pick: the best shift you can start right now.
## Ranking: a dockside shift at the station you last worked, then dockside
## at any other open station, then joining a ship underway (shown with its
## terms first). Nothing: {kind: "none", due_ship, due_in} for the next
## arrival. Pass the previous pick to keep it while it's still good, so the
## lever doesn't flicker between ships.
## {kind: "dockside"|"join"|"none", ship, voyage, station, pay, left, ...}
func pick_work(prev := {}) -> Dictionary:
	if not prev.is_empty() and work_still_good(prev):
		return _refresh_pick(prev)
	return best_work()

func best_work() -> Dictionary:
	var loc := location()
	var t := now()
	var last := str(_state.get("last_station", "electrical"))
	var order := [last]
	for st in World.STATIONS:
		if st != last and World.STATIONS[st].open:
			order.append(st)
	if loc.kind == "port":
		for st in order:
			var best := {}
			for d in station_offers(st).dockside:
				if d.left >= MIN_DOCKSIDE_LEFT and (best.is_empty() or d.left > best.left):
					best = d
			if not best.is_empty():
				return {"kind": "dockside", "ship": best.ship, "voyage": int(best.voyage), "station": st,
					"pay": best.pay, "left": best.left}
	for st in order:
		for o in station_offers(st).underway:
			if o.ok:
				return {"kind": "join", "ship": o.ship, "voyage": int(o.voyage), "station": st,
					"pay": o.pay, "wage": o.wage, "left": o.left, "to": o.to, "grade": o.grade}
	var due := {"kind": "none", "due_ship": "", "due_in": 0}
	var port: String = loc.get("port", "")
	for id in World.SHIPS:
		var w := World.ship_at(id, t)
		if w.state == "transit" and w.to == port and (due.due_ship == "" or w.arrive - t < due.due_in):
			due.due_ship = id
			due.due_in = w.arrive - t
	return due

const MIN_DOCKSIDE_LEFT := 60   # a ship about to sail isn't offered for a shift

## Everything you could work from here, for the Docks' WORK lever and the
## ALL WORK sheet (Tim, 14 Dec: one generic WORK button showing the best
## pay on offer, which opens all the work to choose from).
## {count, best_pay, stations: {st: {count, best_pay}}, due_ship, due_in}
## due_ship/due_in name the next arrival, for when nothing's on offer.
func work_summary() -> Dictionary:
	var out := {"count": 0, "best_pay": 0, "stations": {}, "due_ship": "", "due_in": 0}
	for st in World.STATIONS:
		if not World.STATIONS[st].open:
			continue
		var offers := station_offers(st)
		var n := 0
		var top := 0
		for d in offers.dockside:
			if d.left >= MIN_DOCKSIDE_LEFT:
				n += 1
				top = maxi(top, int(d.pay))
		for o in offers.underway:
			if o.ok:
				n += 1
				top = maxi(top, int(o.pay))
		out.stations[st] = {"count": n, "best_pay": top}
		out.count += n
		out.best_pay = maxi(out.best_pay, top)
	var loc := location()
	if loc.kind == "port":
		var t := now()
		for id in World.SHIPS:
			var w := World.ship_at(id, t)
			if w.state == "transit" and w.to == loc.port and (out.due_ship == "" or w.arrive - t < out.due_in):
				out.due_ship = id
				out.due_in = w.arrive - t
	return out

## Is a pick still on offer (the lever re-checks this on tap)?
func work_still_good(p: Dictionary) -> bool:
	var t := now()
	var loc := location()
	match p.get("kind", ""):
		"dockside":
			var w := World.ship_at(p.ship, t)
			return loc.kind == "port" and w.state == "docked" and w.at == loc.port \
				and int(w.voyage) == int(p.voyage) and w.depart - t >= MIN_DOCKSIDE_LEFT / 2
		"join":
			for o in station_offers(p.station).underway:
				if o.ship == p.ship and int(o.voyage) == int(p.voyage):
					return o.ok
			return false
	return false

func _refresh_pick(p: Dictionary) -> Dictionary:
	var out := p.duplicate()
	var t := now()
	var w := World.ship_at(p.ship, t)
	out.left = (w.depart - t) if p.kind == "dockside" else (w.arrive - t)
	if p.kind == "join":
		out.wage = roundi(float(World.SHIPS[p.ship].fare) * (1.0 - float(w.progress)))
	return out

## Goals you can pin. One is pinned (the ticket on every venue); a goal
## gets a DONE stamp when complete and is never swapped out automatically.
const GOALS := ["tug", "grade3", "kettle", "shifts5"]

func goals() -> Array:
	var out := []
	for id in GOALS:
		out.append(goal(id))
	return out

func goal(id: String) -> Dictionary:
	var g := {"id": id, "pinned": pinned_goal_id() == id, "progress": 0.0, "title": "", "sub": ""}
	match id:
		"tug":
			g.title = "Save for your own ship"
			g.progress = float(credits()) / World.TUG_PRICE
			g.sub = "%s of %s" % [Fmt.cr(credits()).trim_suffix(" CR"), Fmt.cr(World.TUG_PRICE)]
			if my_ship() != "":
				g.progress = 1.0
				g.sub = "You own the %s" % World.SHIPS[my_ship()].name
		"grade3":
			var r := skill("electrical")
			g.title = "Reach Electrical grade 3"
			g.progress = (r - 1.0) / 2.0
			g.sub = "Grade %d now" % StationSkill.grade(r)
		"kettle":
			g.title = "Visit Kettle Reach"
			g.progress = 1.0 if _state.get("visited", {}).has("kettle") else 0.0
			g.sub = "Take a berth there"
		"shifts5":
			var n := int(_state.get("shifts_worked", 0))
			g.title = "Work 5 shifts"
			g.progress = n / 5.0
			g.sub = "%d of 5" % mini(n, 5)
	g.progress = clampf(g.progress, 0.0, 1.0)
	g.done = _state.get("goals_done", {}).has(id) or g.progress >= 1.0
	return g

func pinned_goal_id() -> String:
	return str(_state.get("pinned_goal", "tug"))

func pinned_goal() -> Dictionary:
	return goal(pinned_goal_id())

func pin_goal(id: String) -> Dictionary:
	if not id in GOALS:
		return {"ok": false, "why": "No such goal."}
	_state["pinned_goal"] = id
	_commit()
	return {"ok": true}

## Completed goals stay done (the stamp sticks even if you spend the money).
func _check_goals() -> void:
	if not has_profile():
		return
	if not _state.has("goals_done"):
		_state["goals_done"] = {}
	for id in GOALS:
		if not _state.goals_done.has(id):
			var g := {"tug": float(credits()) >= World.TUG_PRICE,
				"grade3": StationSkill.grade(skill("electrical")) >= 3,
				"kettle": _state.get("visited", {}).has("kettle"),
				"shifts5": int(_state.get("shifts_worked", 0)) >= 5}
			if g[id]:
				_state.goals_done[id] = now()

## The one-time dispatch: what happened since you last looked (records
## newer than the saved last-seen marker). {} when there's nothing new.
## {headline, items: [[label, amount]], total}
func dispatch() -> Dictionary:
	if not has_profile():
		return {}
	var seen := int(_state.get("seen_t", 0))
	var fresh: Array = _state.ledger.filter(func(e): return int(e.t) > seen)
	var logs: Array = _state.player_log.filter(func(e): return int(e.t) > seen)
	var runs := _ship_news()
	var run: Dictionary = runs[0] if not runs.is_empty() else {}
	if fresh.is_empty() and logs.is_empty() and run.is_empty():
		return {}
	var arrived := false
	var by := {}
	var order := []
	var total := 0
	for e in fresh:
		var what: String = e.what
		if what.begins_with("Berth wage,"):
			arrived = true
		var src := what.get_slice(", ", 1) if what.contains(", ") else what
		if not by.has(src):
			by[src] = 0
			order.append(src)
		by[src] += int(e.amount)
		total += int(e.amount)
	var items := []
	for k in order:
		items.append([k, by[k]])
	items.sort_custom(func(a, b): return a[1] > b[1])
	var loc: Dictionary = _state.location
	var head := "WHILE YOU WERE AWAY"
	if arrived and loc.kind == "port":
		head = "ARRIVED · " + World.port_name(loc.port).to_upper()
	elif items.is_empty() and not logs.is_empty() and run.is_empty():
		items.append([logs[-1].text, 0])
	return {"headline": head, "items": items, "total": total, "ship": run, "ships": runs}

## Help pages this hand has read, per station (Tim, 14 Dec 2026: a modal
## only shows for tutorial you haven't read). Keys: "intro" and page heads.
func help_read(station: String) -> Array:
	return _state.get("help_read", {}).get(station, []).duplicate()

func mark_help_read(station: String, keys: Array) -> void:
	var all: Dictionary = _state.get("help_read", {})
	var have: Array = all.get(station, [])
	for k in keys:
		if not k in have:
			have.append(k)
	all[station] = have
	_state["help_read"] = all
	_commit()

func mark_seen() -> void:
	_state["seen_t"] = now()
	_see_books()
	_commit()

# --- your ship (docs/ownership) ------------------------------------------------------

## Who the ship register knows this hand as. One hand per game today (the
## tests put a second one in the same world).
var hand := "hand:1"
## Where second-hand Drays are sold, off berth seven.
const SHIPYARD := "brassmoor"

func is_mine(ship: String) -> bool:
	return String(World.SHIPS.get(ship, {}).get("owner", "")) == hand

## How many ships a hand may buy (docs/fleet: two for now, while we learn
## what many owners with two Cobs do to the fields).
const FLEET_CAP := 2

## Your ships' ids, in the order you bought them.
func my_ships() -> Array:
	var out := []
	for id in _state.get("ships", {}):
		if is_mine(id):
			out.append(id)
	out.sort_custom(func(a, b): return int(String(a).trim_prefix("own")) < int(String(b).trim_prefix("own")))
	return out

## The ship an order means when it names none: the one of yours you're
## aboard, else your first ("" if you haven't one). Screens name their ship
## (docs/fleet: no hidden current ship); this is for one-ship callers.
func my_ship() -> String:
	var loc: Dictionary = _state.get("location", {})
	if loc.get("kind", "") == "ship" and is_mine(String(loc.ship)):
		return loc.ship
	var mine := my_ships()
	return mine[0] if not mine.is_empty() else ""

## The ship an order is for: `ship` if it's yours, else (none named) my_ship().
func _pick(ship: String) -> String:
	if ship == "":
		return my_ship()
	return ship if is_mine(ship) else ""

## Can you buy a ship (a Dray, or a Cob to mine: World.YARD) here and now? {ok, why}
func can_buy(hull := "dray") -> Dictionary:
	if not has_profile():
		return {"ok": false, "why": "Sign on first."}
	if my_ships().size() >= FLEET_CAP:
		return {"ok": false, "why": "You have %d ships, the most for now." % FLEET_CAP}
	var loc := location()
	if loc.kind != "port" or loc.port != SHIPYARD:
		return {"ok": false, "why": "She's at %s." % World.port_name(SHIPYARD)}
	var price := int(World.YARD.get(hull, World.TUG_PRICE))
	if credits() < price:
		return {"ok": false, "why": "%s to go." % Fmt.cr(price - credits())}
	return {"ok": true, "why": ""}

## Buy a second-hand Dray and name her. She's yours and that's all: she lies
## at the dock, a little in her lockers, until you captain her (Tim, 16 Dec:
## "when you buy the ship, you just buy the ship").
func buy_ship(ship_name: String, hull := "dray") -> Dictionary:
	if not World.YARD.has(hull):
		return {"ok": false, "why": "The yard hasn't one."}
	var ok := can_buy(hull)
	if not ok.ok:
		return ok
	var n := ship_name.strip_edges().left(16)
	if n == "":
		return {"ok": false, "why": "She needs a name."}
	for id in World.SHIPS:
		if String(World.SHIPS[id].name).to_lower() == n.to_lower():
			return {"ok": false, "why": "There's a %s already." % World.SHIPS[id].name}
	_settle_economy()
	var t := now()
	var k := 1
	while _state.ships.has("own%d" % k) or World.SHIPS.has("own%d" % k):
		k += 1
	var id := "own%d" % k
	_state.ships[id] = World.new_ship(hull, n, hand, _state.profile.name, SHIPYARD, World.neighbours(SHIPYARD)[0], t)
	_state.ships[id].merge({"orders": "hold", "idle_after": World.IDLE_AFTER, "seen": t}, true)
	World.commission(_state.ships)
	_state.fleet[id] = {"av": 0, "as": t, "ev": {}, "done": {}}
	Economy.enroll(_state.economy, id, t)
	var h := Economy.aboard(_state.economy, id)
	h.fuel = 2000
	h.parts = 2000
	_timetable_moved()
	_add_ledger("Bought the %s" % n, -int(World.YARD[hull]))
	_log_player("Bought the %s at %s." % [n, World.port_name(SHIPYARD)])
	_state["goals_done"] = _state.get("goals_done", {})
	_state.goals_done["tug"] = t
	Economy._wake(_state.economy, t)
	mark_seen()    # no dispatch for what you just did yourself
	settle()
	_commit()
	return {"ok": true, "ship": id}

# --- captaining her ---

## Where your ship stands, for her order and trade screens: {id, voyage,
## state: "port"|"loading"|"sea", route (a robot captain has her), at (her
## port, or the one she'll dock at next), to, left (seconds to casting off
## or docking), broke (waiting because her purse can't cover the next
## crossing), crates (still to move), purse, cargo, room, hold, fuel,
## parts (crates in her lockers), locker, field (lying at a mining field),
## miner (she can mine), mining (World.mining on a field, else {}), ore
## (whole crates cut so far there)}. {} without a ship.
func command(ship := "") -> Dictionary:
	var id := _pick(ship)
	if id == "":
		return {}
	settle()
	var t := now()
	var w := World.ship_at(id, t)
	var v := int(w.voyage)
	var vt := World.voyage_times(id, v)
	var docked: bool = w.state == "docked"
	var h := Economy.aboard(_state.economy, id)
	var state := "sea"
	if docked:
		state = "port" if World.waiting(id, v, t) else "loading"
	var mn := World.mining(id, v, t) if docked and World.is_field(vt.from) else {}
	return {"id": id, "voyage": v, "state": state, "route": not World.held(id), "at": vt.from if docked else vt.to, "to": vt.to,
		"field": docked and World.is_field(vt.from), "miner": World.is_miner(id), "mining": mn,
		"ore": (int(mn.total) - int(mn.left)) / World.SCOOPS_PER_CRATE if not mn.is_empty() else 0,
		"broke": not World.held(id) and state == "port" and Economy.broke(_state.economy, id, vt.from),
		"left": int(vt.depart) - t if docked else int(vt.arrive) - t, "crates": int(World.turnaround(id, v, t).left),
		"purse": int(Economy.books(_state.economy, id).purse), "cargo": h.cargo.duplicate(true),
		"hold": Economy.hold(id), "room": Economy.hold(id) - Economy.crates_aboard(_state.economy, id),
		"fuel": int(h.fuel) / 1000.0, "parts": int(h.parts) / 1000.0, "locker": Economy.LOCKER}

## What her hold would clear at every port today, for the chart's PRICES
## (Tim, 17 Dec): {port: {sale, net (sale less what those crates cost her),
## all (every crate finds a buyer)}}, walked down each warehouse's curve as
## a real sale would be. {} with no ship or an empty hold.
func hold_prices(ship := "") -> Dictionary:
	var c := command(ship)
	if c.is_empty() or c.cargo.is_empty():
		return {}
	var st: Dictionary = _state.economy
	var out := {}
	for p in World.PORTS:
		var sale := 0
		var cost := 0.0
		var all := true
		for g in c.cargo:
			var q := int(c.cargo[g].qty)
			if q <= 0:
				continue
			var w := Economy.walk(st, p, g, q, true)
			sale += int(w.total)
			cost += float(c.cargo[g].paid) * float(w.qty) / float(q)
			all = all and int(w.qty) >= q
		out[p] = {"sale": sale, "net": sale - roundi(cost), "all": all}
	return out

## Every port she could set a course for from her port (or the one she's
## bound for), nearest first (Tim, 17 Dec 2026: multi-leg courses). One lane
## away, or the shortest chain of lanes, passing the ports between without
## docking. [{to, path (her port to `to`, both ends), via (the ports she
## passes), legs, secs (robots alone), fuel, parts (crates it takes), sale
## (what her cargo would clear there today, less its cost), on_to, on_net
## (the best run on from there today, after fuel and parts, with the money
## she'd have), upkeep (that fuel and those parts at today's prices),
## extra (what of it her lockers can't hold, bought as it's used, CR),
## lean (her purse won't cover that)}].
func courses(ship := "") -> Array:
	var c := command(ship)
	if c.is_empty():
		return []
	var st: Dictionary = _state.economy
	var out := []
	var bill := 0
	for g in c.cargo:
		bill += int(c.cargo[g].paid)
	var hold: Dictionary = c.cargo.duplicate(true)
	if int(c.ore) > 0:    # what she's cut on this field goes aboard as she leaves
		var o: Dictionary = hold.get("ore", {"qty": 0, "paid": 0})
		hold.ore = {"qty": int(o.qty) + int(c.ore), "paid": int(o.paid)}
	var places: Array = World.PORTS.keys()
	if c.miner:
		places.append_array(World.FIELDS.keys())
	for p in places:
		if p == c.at:
			continue
		var path := World.shortest_path(c.at, p)
		if path.size() < 2:
			continue
		var need := Economy.needs(c.id, c.at, p)
		if World.is_field(p):
			# a mining field: what room her hold has, and how long her robots take to fill it
			var room := Economy.room_to_dig(st, c.id, c.voyage) if c.state == "port" else int(World.SHIPS[c.id].hold)
			var fuel0 := int(need.fuel) / 1000.0
			var parts0 := int(need.parts) / 1000.0
			out.append({"to": p, "field": true, "path": path, "via": path.slice(1, -1), "legs": path.size() - 1,
				"secs": roundi(float(World.SHIPS[c.id].pace) * World.path_length(path)),
				"room": room, "fill": roundi(World.scoop_secs(c.id, p) * room * World.SCOOPS_PER_CRATE),
				"fuel": fuel0, "parts": parts0, "sale": 0, "on_to": "", "on_net": 0,
				"extra": 0, "lean": false, "upkeep": roundi(fuel0 * Economy.mid(st, c.at, "fuel") + parts0 * Economy.mid(st, c.at, "parts"))})
			continue
		var sale := -bill
		for g in hold:
			sale += int(Economy.walk(st, p, g, int(hold[g].qty), true).total)
		var on := {"net": -INF, "to": ""}
		for q in World.neighbours(p):
			var x := Economy.crossing(st, c.id, p, q, float(int(c.purse) + sale + bill))
			if float(x.net) > float(on.net):
				on = {"net": x.net, "to": q}
		var fuel := int(need.fuel) / 1000.0
		var parts := int(need.parts) / 1000.0
		var extra := maxf(0.0, fuel - Economy.LOCKER) * Economy.mid(st, c.at, "fuel") \
			+ maxf(0.0, parts - Economy.LOCKER) * Economy.mid(st, p, "parts")
		out.append({"on_to": on.to, "on_net": roundi(float(on.net)) if on.to != "" else 0, "to": p, "path": path, "field": false,
			"via": path.slice(1, -1), "legs": path.size() - 1,
			"secs": roundi(float(World.SHIPS[c.id].pace) * World.path_length(path)),
			"fuel": fuel, "parts": parts, "sale": sale, "extra": roundi(extra), "lean": int(c.purse) < roundi(extra),
			"upkeep": roundi(fuel * Economy.mid(st, c.at, "fuel") + parts * Economy.mid(st, c.at, "parts"))})
	out.sort_custom(func(a, b): return int(a.secs) < int(b.secs))
	return out

## Her port's market for her captain: [{good, name, buy, sell, word, qty,
## paid (her crates and their bill), best, best_at (the best buying price
## one crossing away), ports ([[port, what it pays]], best first)}].
func market(ship := "") -> Array:
	var c := command(ship)
	if c.is_empty():
		return []
	var st: Dictionary = _state.economy
	var out := []
	var here: String = World.field_port(c.at) if World.is_field(c.at) else c.at    # on a field, the nearest port's
	for g in Economy.goods():
		var q := Economy.quote(st, here, g)
		var best := 0
		var where := ""
		var ports := []
		for p in World.neighbours(here):
			var s := int(Economy.quote(st, p, g).sell)
			ports.append([p, s])
			if s > best:
				best = s
				where = p
		ports.sort_custom(func(a, b): return int(a[1]) > int(b[1]))
		var has: Dictionary = c.cargo.get(g, {"qty": 0, "paid": 0})
		out.append({"good": g, "name": q.name, "buy": q.buy, "sell": q.sell, "word": q.word,
			"qty": int(has.qty), "paid": int(has.paid), "best": best, "best_at": where, "ports": ports})
	return out

## Can you trade or cast off right now? "" or why not.
func _not_in_port(c: Dictionary) -> String:
	if c.is_empty():
		return "You haven't a ship."
	if c.route:
		return "Her robot captain has her. Take over first."
	if c.state == "sea":
		return "She's at sea."
	return "She's casting off." if c.state == "loading" else ""

func buy_cargo(good: String, qty: int, ship := "") -> Dictionary:
	return _deal(ship, func(c): return Economy.buy_cargo(_state.economy, c.id, c.at, good, qty, now()))

func sell_cargo(good: String, qty: int, ship := "") -> Dictionary:
	return _deal(ship, func(c): return Economy.sell_cargo(_state.economy, c.id, c.at, good, qty, now()))

func buy_supplies(good: String, ship := "") -> Dictionary:
	return _deal(ship, func(c): return Economy.buy_supplies(_state.economy, c.id, c.at, good))

func _deal(ship: String, f: Callable) -> Dictionary:
	var c := command(ship)
	var why := _not_in_port(c)
	if why == "" and c.field:
		why = "There's no market out on a field."
	if why != "":
		return {"ok": false, "why": why}
	var r: Dictionary = f.call(c)
	if r.ok:
		_with_her(c.id)
		_commit()
	return r

## Cast off for any port: one lane away, or the shortest chain of lanes,
## passing the ports between without docking. She leaves as soon as the
## crates you've traded are moved (Cargo shifts hurry that along), or at once.
## `stops`: ports on the way where she's to dock, so you can trade there
## (Tim, 17 Dec 2026, a plan or route). She sails for the first; the rest,
## and `to`, are her plan (plan()), and SET COURSE offers it again when she
## docks.
func cast_off(to: String, stops := [], ship := "") -> Dictionary:
	var c := command(ship)
	var why := _not_in_port(c)
	var path := World.shortest_path(c.at, to) if why == "" else []
	if why == "" and (to == c.at or path.size() < 2):
		why = "There's no course there."
	if why == "" and World.is_field(to):
		if not c.miner:
			why = "She can't mine. A Cob can."
		elif Economy.room_to_dig(_state.economy, c.id, c.voyage) <= 0:
			why = "Her hold's full. Sell first."
	var plan: Array = path.slice(1, -1).filter(func(p): return p in stops) + [to] if why == "" else []
	if why == "":
		to = plan.pop_front()
	if why == "":
		var g := Economy.short_of(_state.economy, c.id, c.at, to)
		if g != "":
			why = "She needs more %s for that." % g
	if why != "":
		return {"ok": false, "why": why}
	Economy.cast_off(_state.economy, c.id, c.voyage, to, now())
	if plan.is_empty():
		World.SHIPS[c.id].erase("plan")
	else:
		World.SHIPS[c.id].plan = plan
	var via: Array = World.shortest_path(c.at, to).slice(1, -1)
	if c.field:
		var ore := World.ore_cut(c.id, c.voyage)
		_log_ship(c.id, c.voyage, "Left %s with %d crate%s of ore." % [World.port_name(c.at), ore, "" if ore == 1 else "s"])
	_log_ship(c.id, c.voyage, "%s set her course for %s%s%s." % [_state.profile.name, World.port_name(to),
		"" if via.is_empty() else ", by " + ", ".join(via.map(func(p): return World.port_name(p))),
		"" if plan.is_empty() else ", then " + ", ".join(plan.map(func(p): return World.port_name(p)))])
	_ordered(c.id)
	return {"ok": true}

## Where her captain means her to go after the port she's bound for or lies
## at: the stops still to make, then the end of the course. [] if none.
func plan(ship := "") -> Array:
	var id := _pick(ship)
	return Array(World.SHIPS[id].get("plan", [])) if id != "" else []

## Take her from her robot captain, or stop her casting off. At sea she docks
## first, then waits for you.
func take_command(ship := "") -> Dictionary:
	var c := command(ship)
	if c.is_empty():
		return {"ok": false, "why": "You haven't a ship."}
	if c.state == "loading" or (c.state == "port" and c.route):
		Economy.stay(_state.economy, c.id, c.voyage, now())
	if c.state == "loading":
		World.SHIPS[c.id].erase("plan")    # she isn't going after all
	World.SHIPS[c.id].orders = "hold"
	_ordered(c.id)
	return {"ok": true}

## Hand her to a robot captain now, who trades for you till you take over:
## from port, on the lane to `to` if you name one and it pays; from sea, once
## she docks.
func start_route(to := "", ship := "") -> Dictionary:
	var c := command(ship)
	if c.is_empty():
		return {"ok": false, "why": "You haven't a ship."}
	if to == "":
		to = c.to
	if c.state != "sea" and not World.has_lane(c.at, to):
		return {"ok": false, "why": "There's no lane there."}
	if c.state == "loading":
		Economy.stay(_state.economy, c.id, c.voyage, now())
	if World.SHIPS[c.id].get("orders", "") != "route":
		Economy.reset_register(_state.economy, c.id, now())    # his run starts a fresh register (Tim, 17 Dec)
	World.SHIPS[c.id].orders = "route"
	World.SHIPS[c.id].erase("plan")
	if c.state != "sea":
		Economy.start_route(_state.economy, c.id, c.voyage, to, now())
	_ordered(c.id)
	return {"ok": true}

## What her standing orders have her robot captain do: "mine" or "trade"
## (World.work). Only a ship that can mine can be told to mine.
func set_work(kind: String, ship := "") -> Dictionary:
	var c := command(ship)
	if c.is_empty():
		return {"ok": false, "why": "You haven't a ship."}
	if kind == "mine" and not c.miner:
		return {"ok": false, "why": "She can't mine. A Cob can."}
	World.SHIPS[c.id].work = "mine" if kind == "mine" else "trade"
	if c.route and c.state == "port":
		Economy.start_route(_state.economy, c.id, c.voyage, c.to, now())    # he looks again, with his new orders
		_timetable_moved()
	_ordered(c.id)
	return {"ok": true}

## How long you may be away before her robot captain takes over (0: never).
func set_idle_after(secs: int, ship := "") -> void:
	var c := command(ship)
	if c.is_empty():
		return
	World.SHIPS[c.id].idle_after = maxi(0, secs)
	_ordered(c.id)

## How her robot captain sees things (the IDLE MODE screen): {on (he has
## her), after (secs, 0 never), takes_at (when he takes over, -1 if he won't),
## state, at, lanes (Economy.lanes from her port, or the one she'll dock at,
## best first), pick (the lane he's on or would take, "" to wait), looks (secs
## till he looks again, -1 if he isn't waiting), broke, more ({to, net, purse}
## the least money that would make a lane pay, when none does on what she has), move
## (Economy.move_on, when nothing pays from here and he'd go where it does)}.
func idle_plan(ship := "") -> Dictionary:
	var c := command(ship)
	if c.is_empty():
		return {}
	var st: Dictionary = _state.economy
	var sh: Dictionary = World.SHIPS[c.id]
	var t := now()
	# at sea he'll go by her purse once this cargo's sold
	var purse := float(c.purse)
	var book := Economy.books(st, c.id)
	if c.state == "sea":
		purse += int(book.goods)
	for g in c.cargo:
		purse += int(Economy.walk(st, c.at, g, int(c.cargo[g].qty), true).total)
	var seen := Economy.lanes(st, c.id, c.at, purse)
	var on: String = World.voyage_times(c.id, int(c.voyage) + 1).to if c.state == "sea" else c.to
	var pick: String = c.to if c.route and c.state == "loading" else Economy.pick_lane(seen, on)
	var more := {}
	var move := {}
	var lane := seen.filter(func(l): return l.to == pick)
	if pick == "" or lane.is_empty() or lane[0].net < 0.0:
		move = Economy.move_on(st, c.id, c.at, purse)
		if pick == "":
			pick = move.get("to", "")
	if pick == "":
		for money in [500, 1000, 1500, 2000, 3000, 5000, 10000]:
			if money <= purse or not more.is_empty():
				continue
			for l in Economy.lanes(st, c.id, c.at, money):
				if l.can and l.net >= 0.0 and (more.is_empty() or l.net > more.net):
					more = {"to": l.to, "net": roundi(l.net), "purse": money}
	seen.sort_custom(func(a, b): return a.net > b.net)
	# a ship that can mine: her mining runs first, one a field (on a field,
	# one a market for her ore), and he goes mining while one pays
	var runs := []
	var mine := World.work(c.id) == "mine"
	if mine or World.is_field(c.at):
		var keys := {}
		var on_field := World.is_field(c.at)
		for d in Economy.digs(st, c.id, c.at, int(c.voyage) + (1 if c.state == "sea" else 0)):
			var key: String = d.to if on_field else d.field
			if keys.has(key):
				continue
			keys[key] = true
			runs.append({"to": key, "field": d.field, "sell": d.to, "dig": true, "net": float(d.net), "can": purse >= float(d.keep),
				"keep": float(d.keep), "out": {}, "back": {}, "secs": float(d.secs), "sale": float(d.sale), "goods": 0.0,
				"cost": float(d.cost), "crates": int(d.crates), "rate": float(d.rate), "lnet": float(d.lnet)})
		if not (c.route and c.state == "loading"):
			if on_field:
				pick = runs[0].to if not runs.is_empty() else c.to
				move = {}
				more = {}
			elif not runs.is_empty() and runs[0].rate > 0.0 and runs[0].can:
				pick = runs[0].to
				move = {}
				more = {}
			elif mine:
				pick = ""    # a miner who won't trade waits for a run that pays
				move = {}
	seen = runs if mine else runs + seen
	var vt := World.voyage_times(c.id, c.voyage)
	return {"on": c.route, "work": World.work(c.id), "miner": c.miner, "after": int(sh.get("idle_after", 0)), "takes_at": World.idle_at(c.id), "state": c.state, "at": c.at,
		"lanes": seen, "pick": pick, "move": move, "more": more, "purse": roundi(purse), "cargo": not c.cargo.is_empty(),
		"broke": not seen.is_empty() and seen.all(func(l): return not l.can), "field": World.is_field(c.at),
		"looks": int(vt.dwell_start) + World.waited(c.id, c.voyage) - t if c.route and c.state == "port" else -1}

func _ordered(id := "") -> void:
	_with_her(id)
	_timetable_moved()
	settle()
	_commit()
	state_changed.emit()

## Put your own money in her purse.
func fund_purse(n: int, ship := "") -> Dictionary:
	var id := _pick(ship)
	n = mini(n, credits())
	if id == "" or n <= 0:
		return {"ok": false, "why": "You've nothing to put in."}
	_settle_economy()
	var b := Economy.books(_state.economy, id)
	b.purse = int(b.purse) + n
	b.taken = int(b.get("taken", 0)) - n
	Economy.note(_state.economy, id, "fund", n, now())
	_add_ledger("Into her purse, %s" % World.SHIPS[id].name, -n)
	var c := command(ship)
	if c.route and c.state == "port":
		Economy.start_route(_state.economy, id, c.voyage, c.to, now())    # he looks again, with money in hand
		_timetable_moved()
	_commit()
	return {"ok": true, "amount": n}

## A wage as the screens show it: your own ship pays you nothing.
func pay_words(ship: String, n: int) -> String:
	return "yours" if is_mine(ship) else "%d CR" % n

## A ship's books (Economy.books), a copy.
func books(ship: String) -> Dictionary:
	_settle_economy()
	return Economy.books(_state.economy, ship).duplicate(true)

## Your ship's register (Economy.register), a copy.
func register(ship: String) -> Dictionary:
	_settle_economy()
	return Economy.register(_state.economy, ship, now()).duplicate(true)

## Your ship's P/L since her register opened (Economy.statement).
func statement(ship: String) -> Dictionary:
	_settle_economy()
	return Economy.statement(_state.economy, ship, now())

## Start your ship's register again from now.
func reset_register(ship := "") -> void:
	var id := _pick(ship)
	if id == "":
		return
	_settle_economy()
	Economy.reset_register(_state.economy, id, now())
	_commit()

## Move up to n credits of your ship's earnings to your own pocket.
func take_purse(most := 1 << 40, ship := "") -> Dictionary:
	var id := _pick(ship)
	if id == "":
		return {"ok": false, "why": "You haven't a ship."}
	_settle_economy()
	var b := Economy.books(_state.economy, id)
	var n := mini(most, int(b.purse))
	if n <= 0:
		return {"ok": false, "why": "Her purse is empty."}
	b.purse = int(b.purse) - n
	b.taken = int(b.get("taken", 0)) + n
	Economy.note(_state.economy, id, "take", -n, now())
	_add_ledger("From her purse, %s" % World.SHIPS[id].name, n)
	_commit()
	return {"ok": true, "amount": n}

## Go aboard your own ship, wherever she is: free if you're at her dock, or
## by teleport on her purse. You stay aboard, port after port, till you
## step ashore.
func board_mine(ship := "") -> Dictionary:
	var id := _pick(ship)
	if id == "":
		return {"ok": false, "why": "You haven't a ship."}
	var loc := location()
	if loc.kind == "ship" and loc.ship == id:
		return {"ok": true}
	var t := now()
	var w := World.ship_at(id, t)
	if w.state == "transit":
		return join_underway(id, int(w.voyage))
	if at_her_dock(id):
		if loc.kind == "ship":    # across the dock from another ship there: a walk, not a teleport
			_leave_current(t)
			_state.location = {"kind": "port", "port": w.at}
	else:
		if not _can_collect(id):
			return {"ok": false, "why": "You need %d CR to teleport." % TELEPORT_FARE}
		_leave_current(t)
		_collect(id)
		_state.location = {"kind": "port", "port": w.at}
	return sign_berth(id, int(w.voyage))

## Are you at the dock where she lies: ashore in that port, or aboard another
## ship docked there? Then boarding her is a walk, free (docs/fleet).
func at_her_dock(id: String) -> bool:
	var t := now()
	var w := World.ship_at(id, t)
	if w.state != "docked" or World.is_field(w.at):
		return false
	var loc := location()
	if loc.kind == "port":
		return loc.port == w.at
	var v := World.ship_at(loc.ship, t)
	return v.state == "docked" and int(v.voyage) == int(loc.voyage) and v.at == w.at

## Which of your ships a port's offers are for (docs/fleet): the one you're
## aboard if she lies there, else one docked there under your orders, else
## any docked there, else my_ship().
## Your ships lying at port's dock, in buying order.
func ships_in_port(port: String) -> Array:
	var t := now()
	return my_ships().filter(func(id):
		var w := World.ship_at(id, t)
		return w.state == "docked" and w.at == port)

func ship_in_port(port: String) -> String:
	var t := now()
	var here := my_ships().filter(func(id):
		var w := World.ship_at(id, t)
		return w.state == "docked" and w.at == port)
	var you := my_ship()
	if you in here:
		return you
	for id in here:
		if World.held(id):
			return id
	return here[0] if not here.is_empty() else you

## Your ships as the Docks shows them: [{id, name, hull, status, docked, at}],
## in the order you bought them.
func owned_ships() -> Array:
	var out := []
	for id in my_ships():
		out.append(_ship_line(id))
	return out

## Your fleet as the FLEET sheet shows it (docs/fleet): [{id, name, hull,
## aboard (you're on her), here (aboard, or at the port you're at), captained
## (she's yours to run, no robot), orders ("mining" | "trading", what her
## robot captain does), status, purse, crates, hold, stuck ("broke": too
## little to sail; "full": captained and lying full at a field; "")}],
## ships here first, then stuck ones, then the rest, each in buying order.
func fleet() -> Array:
	settle()
	var loc := location()
	var t := now()
	var out := []
	for id in my_ships():
		var c := command(id)
		var w := World.ship_at(id, t)
		var docked: bool = w.state == "docked"
		var aboard: bool = loc.kind == "ship" and loc.ship == id
		var stuck := ""
		if docked and not c.field and c.state == "port" and Economy.broke(_state.economy, id, c.at):
			stuck = "broke"
		elif not c.route and c.field and String(c.mining.get("phase", "")) == "full":
			stuck = "full"
		var mining: bool = c.miner and (c.field or World.is_field(c.to))
		out.append({"id": id, "name": World.SHIPS[id].name, "hull": World.SHIPS[id].hull, "aboard": aboard,
			"here": aboard or at_her_dock(id), "captained": not c.route,
			"orders": ("mining" if World.work(id) == "mine" else "trading") if c.route else ("mining" if mining else "trading"),
			"status": _ship_line(id).status, "purse": int(c.purse), "crates": int(c.hold) - int(c.room), "hold": int(c.hold), "stuck": stuck})
	var rank := func(f: Dictionary) -> int:
		return 0 if f.aboard else 1 if f.here else 2 if f.stuck != "" else 3
	var order := range(out.size())
	order.sort_custom(func(a, b): return rank.call(out[a]) < rank.call(out[b]) or (rank.call(out[a]) == rank.call(out[b]) and a < b))
	return order.map(func(i): return out[i])

func _ship_line(id: String) -> Dictionary:
	var t := now()
	var w := World.ship_at(id, t)
	var docked: bool = w.state == "docked"
	var status := "Bound for %s" % World.port_name(w.to)
	if docked:
		status = ("In port, %s" if World.held(id) and World.waiting(id, int(w.voyage), t) else "Waiting at %s" if World.waiting(id, int(w.voyage), t) \
			else "Docked at %s") % World.port_name(w.at)
	return {"id": id, "name": World.SHIPS[id].name, "hull": World.SHIPS[id].hull, "status": status, "docked": docked, "at": w.at}

# --- missions (docs/missions/README.md) ------------------------------------------

## A port's mission board as you see it (yours by default): Missions.board's
## entries, each with what it should pay her today if she sails straight
## there with robots alone (est: {fee, costs, total}) and `why` you can't
## take it ("" if you can).
func missions_here(port := "", ship := "") -> Array:
	settle()
	if port == "":
		port = location().get("port", "")
	var st: Dictionary = _state.economy
	var t := now()
	Missions.tidy(st, t)
	var why := _why_no_mission(port, ship)
	var out := []
	for m in Missions.board(st, port, t):
		var e: Dictionary = m.duplicate(true)
		e.est = Missions.pay(st, m, int(m.secs))
		e.why = why
		out.append(e)
	return out

## Why you can't take a mission at this port now ("" if you can).
func _why_no_mission(port: String, ship := "") -> String:
	if ship == "":
		ship = ship_in_port(port)
	var c := command(ship)
	if c.is_empty():
		return "A packet goes in your own ship. You haven't one yet."
	if c.at != port or c.state == "sea":
		return "Your ship isn't in port here."
	if c.route:
		return "Her robot captain has her. Take command first."
	if not Missions.held(_state.economy, c.id).is_empty():
		return "She carries a packet already. One at a time."
	return ""

## Take a mission for your ship, lying here under your orders.
func take_mission(id: String, ship := "") -> Dictionary:
	settle()
	if ship == "":
		ship = ship_in_port(String(location().get("port", "")))
	var c := command(ship)
	var port: String = location().get("port", "")
	var why := _why_no_mission(port, ship)
	if why != "":
		return {"ok": false, "why": why}
	var r := Missions.take(_state.economy, c.id, id, port, now())
	if r.ok:
		_with_her(c.id)
		_log_ship(c.id, int(c.voyage), "Took a packet for %s." % World.port_name(r.mission.to))
		_commit()
	return r

## The packet your ship carries: Missions.held's entry plus left (seconds
## till it's due), est (what it pays if she docks there now: Missions.pay
## for the time flown so far plus the rest at robots' pace), or {}.
func packet(ship := "") -> Dictionary:
	var id := _pick(ship)
	if id == "":
		return {}
	var st: Dictionary = _state.economy
	Missions.tidy(st, now())
	var m := Missions.held(st, id)
	if m.is_empty():
		return {}
	var e: Dictionary = m.duplicate(true)
	e.left = int(m.due) - now()
	e.est = Missions.pay(st, m, int(m.secs))
	return e

## Packets your ship has delivered or let lapse lately, newest first.
func missions_done(ship := "") -> Array:
	var id := _pick(ship)
	var out: Array = Missions.state(_state.economy).done.filter(func(d): return d.ship == id) if _state.has("economy") else []
	out.reverse()
	return out

## A hired hand on a captained ship for a voyage: her captain sails with them
## aboard, and won't change lanes under them.
func _on_duty(ship: String, voyage: int) -> void:
	if World.captained(ship) and not is_mine(ship):
		_state.fleet[ship].get_or_add("aboard", {})[str(voyage)] = 1

func _off_duty(ship: String, voyage: int) -> void:
	if World.captained(ship):
		_state.fleet[ship].get("aboard", {}).erase(str(voyage))

## Pay a hand out of a ship's purse into the ledger (nothing, on your own).
func _pay_from(ship: String, what: String, n: int, t: int) -> void:
	if is_mine(ship):
		return
	n = Economy.pay_hand(_state.economy, ship, n)
	if n > 0:
		_add_ledger(what, n, t)

## The teleport that brings a hand aboard is on her purse. Your own ship's
## falls to you when her purse is short. Can it be paid?
func _can_collect(ship: String) -> bool:
	return not is_mine(ship) or int(Economy.books(_state.economy, ship).purse) + credits() >= TELEPORT_FARE

func _collect(ship: String) -> void:
	var paid := Economy.pay_hand(_state.economy, ship, TELEPORT_FARE, "teleport")
	if is_mine(ship) and paid < TELEPORT_FARE:
		_add_ledger("Teleport to the %s" % World.SHIPS[ship].name, paid - TELEPORT_FARE)

## What a shift saved your ship, in credits: the parts those minutes of
## flying would have worn out.
func _worth(ship: String, impact: Dictionary) -> int:
	if not impact.get("applied", false) or impact.get("cargo", false):
		return 0
	_settle_economy()
	var port: String = impact.get("to", "brassmoor")
	return roundi(float(impact.get("saved", 0)) / 3600.0 * float(Economy.cfg().parts_per_hour) * Economy.mid(_state.economy, port, "parts"))

## Each of your ships' crossings since you last looked: [{id, name, trips,
## sold, spent, net, held, status}], only ships that crossed.
func _ship_news() -> Array:
	var out := []
	var seen := _seen_books()
	var stuck := {}
	for f in fleet():
		if not f.here:
			stuck[f.id] = f.stuck    # one lying here with you, you can see
	for id in my_ships():
		var b := books(id)
		var s: Dictionary = seen.get(id, {})
		var n := int(b.trips) - int(s.get("trips", 0))
		var sold := int(b.sold) - int(s.get("sold", 0))
		var spent := int(b.spent) - int(s.get("spent", 0))
		# news is a crossing, money moving (a Cob can mine and sell for half a
		# day without one), or getting stuck since you last looked (docs/fleet)
		var st: String = stuck.get(id, "")
		var newly_stuck := st != "" and st != String(s.get("stuck", ""))
		if n <= 0 and sold == 0 and spent == 0 and not newly_stuck:
			continue
		out.append({"id": id, "name": World.SHIPS[id].name, "trips": maxi(0, n), "sold": sold, "spent": spent, "net": sold - spent,
			"held": World.held(id), "status": _ship_line(id).status, "stuck": st, "miner": World.is_miner(id)})
	# stuck ships first
	var order := range(out.size())
	order.sort_custom(func(a, c): return (out[a].stuck != "" and out[c].stuck == "") or ((out[a].stuck != "") == (out[c].stuck != "") and a < c))
	return order.map(func(i): return out[i])

## The books as you last saw them, per ship ({ship: {trips, sold, spent}}).
## Saves from one-ship days kept one ship's, which was own1's.
func _seen_books() -> Dictionary:
	var s: Dictionary = _state.get("seen_books", {})
	return {"own1": s} if s.has("trips") else s

func _see_books() -> void:
	var seen := {}
	var stuck := {}
	for f in fleet():
		if not f.here:
			stuck[f.id] = f.stuck
	for id in my_ships():
		var b := books(id)
		seen[id] = {"trips": b.trips, "sold": b.sold, "spent": b.spent, "stuck": stuck.get(id, "")}
	_state["seen_books"] = seen

## Dev (--own=NAME --lane=kettle --away=DAYS): own a Dray, on an idle route if
## a lane's given, and have been away.
func dev_own(ship_name: String, to: String, days: float, purse := 0, hull := "dray") -> void:
	if not my_ships().any(func(id): return String(World.SHIPS[id].name).to_lower() == ship_name.to_lower()):
		dev_place(SHIPYARD)
		_add_ledger("Dev", int(World.YARD.get(hull, World.TUG_PRICE)))
		var id := String(buy_ship(ship_name, hull).get("ship", ""))
		if purse > 0 and id != "":
			dev_credits(purse)
			fund_purse(purse, id)
		if to != "" and id != "":
			start_route(to, id)
	if days > 0.0:
		advance_time(roundi(days * 86400))

func dev_credits(n: int) -> void:
	_add_ledger("Dev", n)

## Dev: put the hand ashore at a port (--at=kettle).
func dev_place(port: String) -> void:
	if not has_profile() or not World.PORTS.has(port):
		return
	_state.location = {"kind": "port", "port": port}
	_state["venue"] = "ships"
	if not _state.has("visited"):
		_state["visited"] = {}
	_state.visited[port] = true
	_commit()

# --- persistence -------------------------------------------------------------

func load_or_new() -> void:
	_state = _new_state()
	_bind_fleet()
	if not FileAccess.file_exists(save_path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if parsed is Dictionary and int(parsed.get("version", 0)) == SAVE_VERSION:
		_state = parsed
	elif parsed is Dictionary and int(parsed.get("version", 0)) in [3, 4]:
		_state = _from_old(parsed)
	_bind_fleet()
	_econ_due = 0
	# Saves older than 3 are dropped; proper migrations come once there are players.

## Version 3 knew two ports; version 4 (until 15 Dec 2026) had faster robots
## and other prices. Either way the timetables and the warehouses start over:
## you keep your name, money, skills and logs, and a hand who was aboard steps
## ashore where she was bound, paid for the crossing (version 3: at Brassmoor).
func _from_old(old: Dictionary) -> Dictionary:
	var st: Dictionary = old.duplicate(true)
	var v4 := int(old.get("version", 0)) == 4
	st.version = SAVE_VERSION
	st.fleet = {}
	st.ships = {}
	st.berths = {}
	st.joined = {}
	st.open_shift = null
	st.erase("economy")
	var loc: Dictionary = st.get("location", {})
	if v4 and loc.get("kind", "") == "ship" and World.SHIPS.has(loc.get("ship", "")):
		var sh: Dictionary = World.SHIPS[loc.ship]
		var to: String = sh.route[posmod(int(loc.voyage) + 1, 2)]
		st.location = {"kind": "port", "port": World.field_port(to) if World.is_field(to) else to}
		st.venue = "ships"
		st.credits = int(st.get("credits", 0)) + int(sh.fare)
		st.ledger.append({"t": int(Time.get_unix_time_from_system()) + int(st.get("clock_offset", 0)),
			"what": "Berth wage, %s" % sh.name, "amount": int(sh.fare)})
	elif loc.get("kind", "") != "port" or not World.PORTS.has(loc.get("port", "")):
		st.location = {"kind": "port", "port": "brassmoor"}
		st.venue = "ships"
	return st

func reset() -> void:
	_state = _new_state()
	_bind_fleet()
	_econ_due = 0
	_commit()

## The world's timetable reads this hand's view of the fleet (shared, not
## copied, so a shift's events move the ship at once).
func _bind_fleet() -> void:
	if not _state.has("fleet"):
		_state["fleet"] = {}
	if not _state.has("ships"):
		_state["ships"] = {}
	for id in _state.ships:
		if not _state.ships[id].has("orders"):
			_state.ships[id].orders = "hold"    # bought before owners captained
		if not _state.ships[id].has("idle_after"):
			_state.ships[id].merge({"idle_after": World.IDLE_AFTER, "seen": now()})    # or before idle was set ahead
	World.fleet = _state.fleet
	World.commission(_state.ships)
	if _state.has("economy"):
		Economy.pay_up_front(_state.economy)

func _new_state() -> Dictionary:
	return {"version": SAVE_VERSION, "profile": null, "credits": 0, "ledger": [],
		"clock_offset": 0, "location": {"kind": "port", "port": "brassmoor"},
		"berths": {}, "skills": {"electrical": 1.0}, "fatigue": {"min": 0.0, "t": 0},
		"open_shift": null, "shift_seq": 0, "ship_logs": {}, "player_log": [], "fleet": {}, "ships": {}}

func _add_ledger(what: String, amount: int, t := -1) -> void:
	_state.credits = int(_state.get("credits", 0)) + amount
	_state.ledger.append({"t": now() if t < 0 else t, "what": what, "amount": amount})

func _log_ship(ship: String, voyage: int, text: String, t := -1) -> void:
	var k := "%s:%d" % [ship, voyage]
	if not _state.ship_logs.has(k):
		_state.ship_logs[k] = []
	_state.ship_logs[k].append({"t": now() if t < 0 else t, "text": text})

func _log_player(text: String) -> void:
	_state.player_log.append({"t": now(), "text": text})

func _commit() -> void:
	_check_goals()
	_save()
	state_changed.emit()

func _save() -> void:
	_state["saved"] = now()
	if persist:
		var f := FileAccess.open(save_path, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(_state))
