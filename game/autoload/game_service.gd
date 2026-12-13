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
## clock, the world (World), who holds which crew slot, shift seeds and the
## replay that settles a shift (ShiftRules), wages, the rested bonus, skills.

signal state_changed

const SAVE_VERSION := 2
const START_CREDITS := 120
const DOCKSIDE_RATE := 1.3   # dockside shifts pay better right now (Codex)
const MIN_JOIN_LEFT := 300   # a ship this close to port takes no one on

var save_path := "user://save.json"
var persist := true
var _state: Dictionary = {}

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--no-save" in args:
		persist = false
	if "--fresh" in args or not persist:
		_state = _new_state()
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
	_add_ledger("Savings", START_CREDITS)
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
	var loc: Dictionary = _state.location
	if loc.kind == "ship":
		var vt := World.voyage_times(loc.ship, int(loc.voyage))
		if now() >= vt.arrive:
			var sh: Dictionary = World.SHIPS[loc.ship]
			var key := "%s:%d" % [loc.ship, int(loc.voyage)]
			var from := maxi(vt.depart, int(_state.get("joined", {}).get(key, vt.depart)))
			var wage := roundi(float(sh.wage) * (vt.arrive - from) / 60.0)
			_state.get("joined", {}).erase(key)
			_add_ledger("Berth wage, %s" % sh.name, wage, vt.arrive)
			_log_ship(loc.ship, int(loc.voyage), "Arrived at %s. Paid off: %d CR." % [World.port_name(vt.to), wage], vt.arrive)
			_state.location = {"kind": "port", "port": vt.to}
			_state.berths.erase("%s:%d" % [loc.ship, int(loc.voyage)])
			state_changed.emit()

# --- the job board ------------------------------------------------------------

## What's posted at a port right now. Each posting:
## {id, kind: "berth"|"dockside", ship, station, to, depart, leg, pay, crew: [...]}
func postings(port: String) -> Array:
	var t := now()
	var out := []
	for id in World.ships_at_port(port, t):
		var w := World.ship_at(id, t)
		var sh: Dictionary = World.SHIPS[id]
		var crew := crew_for(id, int(w.voyage))
		var open := crew.filter(func(c): return c.who == "" and World.STATIONS[c.station].open)
		out.append({"id": "dock:%s" % id, "kind": "dockside", "ship": id, "station": "electrical",
			"pay": roundi(ShiftRules.value(1, 0.8, false, DOCKSIDE_RATE) * ShiftRules.BASE_SHARE),
			"depart": w.depart})
		if not open.is_empty():
			out.append({"id": "berth:%s:%d" % [id, w.voyage], "kind": "berth", "ship": id,
				"station": open[0].station, "to": w.to, "depart": w.depart, "leg": sh.leg,
				"pay": roundi(float(sh.wage) * sh.leg / 60.0), "voyage": w.voyage, "crew": crew})
	return out

## The crew of a voyage as it stands now: one entry per slot,
## {station, who ("" = open), npc, you}.
func crew_for(ship: String, voyage: int) -> Array:
	var vt := World.voyage_times(ship, voyage)
	var t := now()
	var out := []
	var mine = _state.berths.get("%s:%d" % [ship, voyage])
	for c in World.npc_crew(ship, voyage):
		var who := ""
		var you := false
		if mine != null and int(mine) == c.slot:
			who = _state.profile.name
			you = true
		elif c.npc and t >= vt.dwell_start + int(c.at):
			who = c.name
		out.append({"station": c.station, "who": who, "npc": c.npc and not you, "you": you})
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
		if crew[i].who == "" and World.STATIONS[crew[i].station].open:
			_state.berths["%s:%d" % [ship, voyage]] = i
			_state.location = {"kind": "ship", "ship": ship, "voyage": voyage}
			_log_ship(ship, voyage, "%s signed on as %s." % [_state.profile.name, World.STATIONS[crew[i].station].name])
			_commit()
			return {"ok": true}
	return {"ok": false, "why": "The berth has just been filled."}

## Places to work a station right now, for the station sheet:
## {dockside: [...], underway: [...]}. Dockside entries are ships docked at
## your port. Underway entries are ships in flight with that station open;
## you can join one straight away (a shuttle runs you out to it).
## Underway entry: {ship, voyage, station, pay (a good shift, at your grade),
## left (seconds still in space), to, grade (needed), ok (you qualify)}.
func station_offers(station: String) -> Dictionary:
	var t := now()
	var loc := location()
	var g := StationSkill.grade(skill(station))
	var dock := []
	if loc.kind == "port" and station == "electrical":
		for id in World.ships_at_port(loc.port, t):
			var w := World.ship_at(id, t)
			dock.append({"ship": id, "voyage": w.voyage, "left": w.depart - t,
				"pay": roundi(ShiftRules.value(g, 1.0, true, DOCKSIDE_RATE) * ShiftRules.BASE_SHARE)})
	var up := []
	for id in World.SHIPS:
		var w := World.ship_at(id, t)
		if w.state != "transit" or w.arrive - t < MIN_JOIN_LEFT:
			continue
		if loc.kind == "ship" and loc.ship == id:
			continue
		var crew := crew_for(id, int(w.voyage))
		var open := false
		for c in crew:
			if c.station == station and c.who == "":
				open = true
		if not open:
			continue
		var sh: Dictionary = World.SHIPS[id]
		up.append({"ship": id, "voyage": w.voyage, "station": station, "to": w.to,
			"left": w.arrive - t, "grade": int(sh.grade), "ok": g >= int(sh.grade),
			"pay": roundi(ShiftRules.value(g, 1.0, true, float(sh.rate)) * ShiftRules.BASE_SHARE),
			"wage": roundi(float(sh.wage) * (w.arrive - t) / 60.0)})
	up.sort_custom(func(a, b): return a.left > b.left)
	return {"dockside": dock, "underway": up, "grade": g}

## Join a ship already in flight: the shuttle takes you out, you take the
## open berth and are aboard until she docks. The berth wage counts from
## now. Leaving another berth mid-flight pays for the time served there.
func join_underway(ship: String, voyage: int, station := "electrical") -> Dictionary:
	var t := now()
	var w := World.ship_at(ship, t)
	if w.state != "transit" or int(w.voyage) != voyage or w.arrive - t < MIN_JOIN_LEFT:
		return {"ok": false, "why": "She's too close to port to take anyone on."}
	var sh: Dictionary = World.SHIPS[ship]
	if StationSkill.grade(skill(station)) < int(sh.grade):
		return {"ok": false, "why": "She wants grade %d %s." % [sh.grade, World.STATIONS[station].name]}
	var crew := crew_for(ship, voyage)
	for i in crew.size():
		if crew[i].station == station and crew[i].who == "":
			_leave_current(t)
			var key := "%s:%d" % [ship, voyage]
			_state.berths[key] = i
			if not _state.has("joined"):
				_state.joined = {}
			_state.joined[key] = t
			_state.location = {"kind": "ship", "ship": ship, "voyage": voyage}
			_log_ship(ship, voyage, "%s came aboard by shuttle as %s." % [_state.profile.name, World.STATIONS[station].name])
			_commit()
			state_changed.emit()
			return {"ok": true}
	return {"ok": false, "why": "Someone beat you to that berth."}

## When you came aboard a voyage underway (or its departure, if you sailed
## with her from port).
func joined_at(ship: String, voyage: int) -> int:
	var vt := World.voyage_times(ship, voyage)
	return int(_state.get("joined", {}).get("%s:%d" % [ship, voyage], vt.depart))

## Give up whatever berth you hold now (paying for time served in flight).
func _leave_current(t: int) -> void:
	var loc: Dictionary = _state.location
	if loc.kind != "ship":
		return
	var key := "%s:%d" % [loc.ship, int(loc.voyage)]
	var vt := World.voyage_times(loc.ship, int(loc.voyage))
	if t > vt.depart:
		var sh: Dictionary = World.SHIPS[loc.ship]
		var from := maxi(vt.depart, int(_state.get("joined", {}).get(key, vt.depart)))
		var wage := roundi(float(sh.wage) * (t - from) / 60.0)
		if wage > 0:
			_add_ledger("Berth wage (part), %s" % sh.name, wage, t)
		_log_ship(loc.ship, int(loc.voyage), "%s left by shuttle." % _state.profile.name, t)
	_state.berths.erase(key)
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
	_state.berths.erase("%s:%d" % [loc.ship, int(loc.voyage)])
	_state.location = {"kind": "port", "port": w.at}
	_commit()
	return {"ok": true}

# --- shifts -----------------------------------------------------------------

## Start a puzzle shift. context: {kind: "dockside"|"aboard", ship}.
## Returns {ok, id, seed, grade, station, rested}.
func begin_shift(context: Dictionary) -> Dictionary:
	var loc := location()
	var ship: String = context.get("ship", "")
	if context.kind == "aboard" and (loc.kind != "ship" or loc.ship != ship):
		return {"ok": false, "why": "You're not aboard that ship."}
	if context.kind == "dockside":
		var w := World.ship_at(ship, now())
		if loc.kind != "port" or w.state != "docked" or w.at != loc.port:
			return {"ok": false, "why": "That ship isn't at your dock."}
	_state.shift_seq = int(_state.get("shift_seq", 0)) + 1
	var id := "S%d" % _state.shift_seq
	var seed := hash("%s:%d:%d" % [_state.profile.name, _state.shift_seq, now()]) & 0x7fffffff
	var station := "electrical"
	var grade := StationSkill.grade(float(_state.skills.get(station, 1.0)))
	_state.fatigue.min = ShiftRules.recover(float(_state.fatigue.min), now() - int(_state.fatigue.t))
	_state.fatigue.t = now()
	_state.open_shift = {"id": id, "seed": seed, "grade": grade, "station": station,
		"context": context, "started": now()}
	_commit()
	return {"ok": true, "id": id, "seed": seed, "grade": grade, "station": station,
		"rested": ShiftRules.rested(float(_state.fatigue.min))}

## Hand in a shift: its action log and the seconds it took. The authority
## replays the log, so the result never depends on what the client claims.
func submit_shift(id: String, log: Array, seconds: float) -> Dictionary:
	var sh = _state.get("open_shift")
	if sh == null or sh.id != id:
		return {"ok": false, "why": "No such shift."}
	_state.open_shift = null
	var s := ShiftRules.replay_shunt(int(sh.seed), int(sh.grade), log)
	if s == null:
		_commit()
		return {"ok": false, "why": "That shift didn't add up."}
	var fatigue := ShiftRules.recover(float(_state.fatigue.min), now() - int(_state.fatigue.t))
	var rate := DOCKSIDE_RATE if sh.context.kind == "dockside" else float(World.SHIPS[sh.context.ship].get("rate", 1.0))
	var pay := ShiftRules.pay(int(sh.grade), s.lit_share(), s.cleared, fatigue, rate)
	_state.fatigue.min = ShiftRules.add_play(fatigue, seconds)
	_state.fatigue.t = now()
	var before := float(_state.skills.get(sh.station, 1.0))
	var spare := float(s.pushes) / maxf(1, s.start_pushes)
	var after := StationSkill.apply(before, s.cleared, s.lit_share(), spare)
	_state.skills[sh.station] = after
	var ship_name: String = World.SHIPS[sh.context.ship].name
	_add_ledger("%s shift, %s" % [World.STATIONS[sh.station].name, ship_name], pay.base)
	if pay.bonus > 0:
		_add_ledger("Rested bonus", pay.bonus)
	var what := "restored the panel" if s.cleared else "lit %d%% of the panel" % roundi(100 * s.lit_share())
	var loc: Dictionary = _state.location
	if loc.kind == "ship":
		_log_ship(loc.ship, int(loc.voyage), "%s worked Electrical: %s." % [_state.profile.name, what])
	else:
		_log_player("Dockside shift on the %s: %s." % [ship_name, what])
	_commit()
	return {"ok": true, "cleared": s.cleared, "lit": s.lit_share(), "score": s.score,
		"chain": s.best_chain, "base": pay.base, "bonus": pay.bonus, "rested": pay.rested,
		"grade_before": int(sh.grade), "grade_after": StationSkill.grade(after),
		"rating": after, "rated_up": after > before, "context": sh.context}

## How rested the hand is right now, 0..1 (for showing before a shift).
func rested() -> float:
	if not has_profile():
		return 1.0
	return ShiftRules.rested(ShiftRules.recover(float(_state.fatigue.min), now() - int(_state.fatigue.t)))

func skill(station: String) -> float:
	return float(_state.skills.get(station, 1.0)) if has_profile() else 1.0

# --- logs --------------------------------------------------------------------

## A voyage's ship's log: NPC crew signing on (from the timetable) plus what
## was written to it. Newest last.
func ship_log(ship: String, voyage: int) -> Array:
	var vt := World.voyage_times(ship, voyage)
	var t := now()
	var out := []
	for c in World.npc_crew(ship, voyage):
		var at: int = vt.dwell_start + int(c.at)
		if c.npc and t >= at and _state.berths.get("%s:%d" % [ship, voyage]) != c.slot:
			out.append({"t": at, "text": "%s signed on as %s." % [c.name, World.STATIONS[c.station].name]})
	if t >= vt.depart:
		out.append({"t": vt.depart, "text": "Cast off from %s, bound for %s." % [World.port_name(vt.from), World.port_name(vt.to)]})
	for e in _state.ship_logs.get("%s:%d" % [ship, voyage], []):
		out.append(e)
	out.sort_custom(func(a, b): return a.t < b.t)
	return out

func player_log() -> Array:
	return _state.player_log.duplicate(true)

# --- persistence -------------------------------------------------------------

func load_or_new() -> void:
	_state = _new_state()
	if not FileAccess.file_exists(save_path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if parsed is Dictionary and int(parsed.get("version", 0)) == SAVE_VERSION:
		_state = parsed
	# Older saves are dropped for now; migrations come once there are players.

func reset() -> void:
	_state = _new_state()
	_commit()

func _new_state() -> Dictionary:
	return {"version": SAVE_VERSION, "profile": null, "credits": 0, "ledger": [],
		"clock_offset": 0, "location": {"kind": "port", "port": "brassmoor"},
		"berths": {}, "skills": {"electrical": 1.0}, "fatigue": {"min": 0.0, "t": 0},
		"open_shift": null, "shift_seq": 0, "ship_logs": {}, "player_log": []}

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
	if persist:
		var f := FileAccess.open(save_path, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(_state))
	state_changed.emit()
