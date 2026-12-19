class_name Aboard
extends Screen
## Aboard a ship (art direction v2). The picture has three views, picked by
## the NAV · SHIP · DECK band under it (docs: ship views): NAV is the closed
## hull among the stars, SHIP the same hull with its roof lifted and who's in
## each room, DECK the room your character is in, side-on. Your character
## walks there (Tim): aboard from the gangway hall to your station, and room
## by room to a new station when you change. The work never waits for the
## walk; it starts the moment you take the seat, and the walk plays above
## the puzzle (ShiftPicture). Under the picture each view
## has its own counter (see _counters): NAV her route and orders, SHIP her
## papers and stores, DECK every seat and who's on it, and the log. The fare
## is paid when she arrives.
##
## Tapping your own ship in port boards her at once, on SHIP (Tim, 17 Dec).
## She opens here from afar (params {"afar": ship}) only when you can't
## board her: the same three views, without you in them, and GO ABOARD
## with why not.

var route: RoutePlate
var nav: NavBoard
var papers: ShipPapers
var log_board: DeparturesBoard
var ashore: PixelButton
var room: RoomView
var outside: ShipView
var band: ViewBand
var status: StatusStrip
var board: CrewBoard
var speed_plate: Label
## The view you were last on, kept while the game runs. DECK by default.
static var view := "deck"
## Your character's walk through the ship, kept while the game runs:
## {key: "ship:voyage", route: [room ids still to cross, current first],
## x: feet x in the 180 frame, dest: the station's room}.
static var walk := {}
var _pic_h := 0
var _crew: Array = []
var _room_shown := ""

## The Dray's main-deck rooms in corridor order, aft to fore (Astra's
## paintings in res://art/ships/dray/, except the workshop, which is
## the original aboard painting with its upper deck). The helm is up the
## ladder from the gangway hall.
const CORRIDOR := ["engine", "workshop", "cargo", "bunks", "galley", "hall", "forepeak"]
## This ship's corridor (her model's, ShipInfo.MODELS) and her family's
## DECK paintings folder; the Dray's until a ship is boarded.
static var corridor: Array = CORRIDOR
static var decks := "dray"
const ROOM_NAMES := {"engine": "ENGINE ROOM", "workshop": "WORKSHOP", "cargo": "CARGO HOLD",
	"bunks": "BUNKS", "galley": "GALLEY", "hall": "GANGWAY HALL", "helm": "HELM", "forepeak": "FOREPEAK"}
const STATION_ROOM := {"electrical": "workshop", "engine": "engine", "cargo": "cargo", "helm": "helm", "mining": "cargo"}
## Where you stand to work in each room (feet x in the 180 frame).
const WORK_X := {"workshop": 131, "engine": 100, "cargo": 100, "helm": 122}
## The hall's ladder up to the helm, and where it comes out on the bridge.
const LADDER_HALL := 114
const LADDER_HELM := 22
const WALK_SPEED := 40.0     # px a second
const OFF_LEFT := -30
const OFF_RIGHT := 210
## Where robots stand in a tug room (x in the 180 frame, feet y), and facing.
const ROOM_SPOTS := [[Vector2i(72, 91), 1], [Vector2i(118, 91), -1]]
var _ship := ""
var _voyage := 0
## Looking in on your own ship from a port.
var _afar := false
var _aboard_btn: PixelButton
var _note: Label
var _refresh_t := 0.0
var _crew_shown := ""
var _open_chart := false

func build() -> void:
	var loc := Game.location()
	_afar = params.get("afar", "") != "" and not (loc.kind == "ship" and loc.ship == params.afar)
	if _afar:
		_ship = params.afar
		_voyage = World.voyage_at(_ship, Game.now())
		corridor = ShipInfo.model(_ship).corridor
		decks = String(ShipInfo.model(_ship).decks)
	else:
		_ship = loc.ship
		_voyage = int(loc.voyage)
		board_ship(_ship, _voyage)
	var vp := get_viewport_rect().size
	# the band takes its 15 px from the top of the picture, so the
	# instruments below keep their room (DECK crops the hull roof)
	var top := RoomView.SCENE_H - ViewBand.H - 1

	_pic_h = top
	_crew = Game.crew_for(_ship, _voyage)
	outside = ShipView.new()
	outside.size = Vector2(vp.x, top)
	outside.set_ship_model(_ship)
	add_child(outside)

	# the ship's state over the top of the picture, in every view
	status = StatusStrip.new()
	status.position = Vector2(0, Safe.insets(self).top)
	status.size = Vector2(vp.x, StatusStrip.H)
	status.ship = _ship
	status.voyage = _voyage
	add_child(status)
	status.refresh()
	MenuChip.attach(self, Safe.insets(self).top + 2)
	band = ViewBand.new()
	band.position = Vector2(2, top + 1)
	band.size = Vector2(vp.x - 4, ViewBand.H)
	band.picked.connect(_show_view)
	add_child(band)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--from="):
			walk = {"key": "%s:%d" % [_ship, _voyage], "route": [a.trim_prefix("--from=")], "x": 90.0, "dest": ""}   # dev: start a walk here
		if a.begins_with("--view="):
			view = a.trim_prefix("--view=")   # dev: open on a view
		if a.begins_with("--nav="):
			outside.dev_at = a.trim_prefix("--nav=")   # dev: a moment of the voyage
		if a.begins_with("--layer="):
			ShipView.layer = int(a.trim_prefix("--layer="))   # dev: SHIP deck
		if a == "--ship-chart":
			_open_chart = true    # dev: open her chart, as a tap on the route plate
	if String(params.get("open", "")) != "":
		view = "ship" if params.open == "purse" else "nav"    # where that order lives
	band.current = view
	band.pick(view)
	top += ViewBand.H + 1

	var bottom := vp.y - maxi(4, Safe.insets(self).bottom)
	# the way ashore sits at the foot of every view while she's docked
	# (Tim, 17 Dec); underway it is LEAVE SHIP, on DECK only (14 Dec)
	ashore = PixelButton.new("GO ASHORE", "ghost")
	ashore.position = Vector2(4, bottom - 15)
	ashore.size = Vector2(vp.x - 8, 15)
	ashore.pressed.connect(func():
		if Game.leave_ship().ok:
			Router.go_home())
	add_child(ashore)
	if not _afar:
		bottom -= 18
	var v := VBoxContainer.new()
	v.position = Vector2(4, top + 2)
	v.size = Vector2(vp.x - 8, bottom - top - 2)
	v.add_theme_constant_override("separation", 3)
	add_child(v)
	# NAV: where she's bound and her orders
	route = RoutePlate.new()
	route.tapped.connect(func(): _sheet(ChartSheet.new(_ship)))
	route.fleet_tapped.connect(func(): _sheet(FleetSheet.new()))
	v.add_child(route)
	nav = NavBoard.new()
	nav.ship = _ship
	nav.voyage = _voyage
	nav.ordered.connect(_order)
	v.add_child(nav)
	# SHIP: whose she is, her hold and bonuses
	papers = ShipPapers.new()
	papers.ship = _ship
	papers.voyage = _voyage
	papers.trade.connect(func(): _sheet(TradeSheet.new()))
	papers.money.connect(func(adding): _sheet(PurseSheet.new(adding)))
	v.add_child(papers)
	papers.refresh()
	# DECK: every seat, who holds it and how it's running; tap for the station
	board = CrewBoard.new()
	board.ship = _ship
	board.voyage = _voyage
	for st in STATION_ROOM:
		board.rooms[st] = String(ROOM_NAMES[STATION_ROOM[st]]).capitalize()
	board.picked.connect(func(st):
		if not _afar:
			StationSheet.open_on(self, st))
	v.add_child(board)
	board.refresh()
	if _afar:
		_aboard_btn = PixelButton.new("GO ABOARD", "primary")
		_aboard_btn.custom_minimum_size = Vector2(0, 17)
		_aboard_btn.pressed.connect(_go_aboard)
		v.add_child(_aboard_btn)
		# where you really are (docs/fleet: looking never moves you)
		var here := Game.location()
		var back := PixelButton.new("BACK TO %s" % ("THE " + String(World.SHIPS[here.ship].name).to_upper() if here.kind == "ship" else "PORT"), "plain")
		back.custom_minimum_size = Vector2(0, 15)
		back.pressed.connect(func():
			if Game.location().kind == "ship":
				Router.go("aboard")
			else:
				Router.go_home())
		v.add_child(back)
		_note = label("", Pal.HAZE)
		_note.visible = false
		v.add_child(_note)
	log_board = DeparturesBoard.new()
	log_board.title = "SHIP'S LOG"
	log_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(log_board)
	Game.state_changed.connect(_refresh)
	_refresh()
	_counters()
	if _open_chart:
		_sheet.call_deferred(ChartSheet.new(_ship))
	if String(params.get("open", "")) != "":
		open_sheet.call_deferred(String(params.open))    # the fleet opens a stuck ship on her fix

func _go_aboard() -> void:
	var r := Game.board_mine(_ship)
	if r.ok:
		view = "ship"
		Router.go("aboard")
	else:
		_note.text = r.why
		_note.visible = true

## An order from the conn: pick where on a sheet, or done here and now.
func _order(what: String) -> void:
	if what == "take":
		Game.take_command(_ship)
		nav.refresh()
		return
	_sheet(IdleSheet.new() if what == "idle" else CourseSheet.new())

func _sheet(s: Sheet) -> void:
	if "ship" in s and Game.is_mine(_ship):
		s.ship = _ship    # docs/fleet: a sheet names its ship
		if Game.my_ships().size() > 1 and s.title != "":
			var short := {"TRADE AND SUPPLIES": "TRADE", "HER PURSE": "PURSE", "STANDING ORDERS": "ORDERS"}
			s.title = "%s: %s" % [String(World.SHIPS[_ship].name).to_upper(), short.get(s.title, s.title)]
	s.closed.connect(func():
		_refresh()
		nav.refresh()
		papers.refresh())
	Sheet.open_on(self, s)

## Open a sheet by name (dev: --open=course, idle, trade or purse).
func open_sheet(n: String) -> void:
	var what := n.get_slice(":", 0)
	var pick := n.trim_prefix(what).trim_prefix(":")    # "trade:parts", "course:kettle"
	if what == "trade":
		_sheet(TradeSheet.new())
	elif what == "purse":
		var ps := PurseSheet.new(true)
		ps.pl = pick == "pl"    # --open=purse:pl
		_sheet(ps)
		return
	elif what in ["course", "idle"]:
		_order(what)
	if pick != "":
		var s: Sheet = get_children().filter(func(c): return c is Sheet)[-1]
		(s.market if what == "trade" else s.board).tap_row(pick)

func _sheet_open() -> bool:
	return get_children().any(func(c): return c is Sheet or c is StationSheet)

func _show_view(v: String) -> void:
	view = v
	if v == "deck":
		_make_room()
	if room:
		room.visible = v == "deck"
	outside.visible = v != "deck"
	if v != "deck":
		outside.mode = v
	_counters()

## Each distance has its own counter (Tim, 14 Dec): NAV is control (where
## she's bound, her orders), SHIP her papers (owner, flag, stores, perks)
## with the status strip over the picture, DECK the nitty-gritty (every seat,
## who's on it, how it's running), the ship's log and the way off: STEP
## ASHORE docked, LEAVE SHIP (teleport to the nearer port) in flight.
func _counters() -> void:
	if board == null:
		return
	status.visible = true
	status.compact = view != "ship"
	status.size.x = 36 if status.compact else get_viewport_rect().size.x
	status.queue_redraw()
	route.visible = view == "nav"
	nav.visible = view == "nav"
	papers.visible = view == "ship"
	board.visible = view == "deck"
	ashore.visible = not _afar and (view == "deck" or not _underway())
	log_board.visible = view == "deck"
	if room:
		room.caption_top = StatusStrip.H + 1

## No shore to step onto: she's between ports, or lying at a mining field
## (the way off is LEAVE SHIP, a teleport).
func _underway() -> bool:
	var w := World.ship_at(_ship, Game.now())
	return w.state != "docked" or int(w.voyage) != _voyage or World.is_field(w.at)

func _your_room() -> String:
	for c in _crew:
		if c.you:
			return STATION_ROOM.get(c.station, "workshop")
	return "workshop"

func _here() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--room=") and OS.is_debug_build():
			return a.trim_prefix("--room=")   # dev: look at one room's painting
	if _afar:
		return "cargo" if World.ship_at(_ship, Game.now()).state == "docked" else "workshop"
	return walk.route[0] if not walk.get("route", []).is_empty() else _your_room()

## The rooms from a to b, both included: along the corridor, by the hall's
## ladder for the helm.
static func path(a: String, b: String) -> Array:
	if a == b:
		return [a]
	var ca := "hall" if a == "helm" else a
	var cb := "hall" if b == "helm" else b
	var i := corridor.find(ca)
	var j := corridor.find(cb)
	var out := []
	if a == "helm":
		out.append("helm")
	var step := 1 if j >= i else -1
	for k in range(i, j + step, step):
		out.append(corridor[k])
	if b == "helm":
		out.append("helm")
	return out

## Where you leave room r for room nxt (feet x), and where you come in.
static func exit_x(r: String, nxt: String) -> float:
	if r == "hall" and nxt == "helm":
		return LADDER_HALL
	if r == "helm":
		return LADDER_HELM
	return OFF_RIGHT if corridor.find(nxt) > corridor.find(r) else OFF_LEFT

static func entry_x(r: String, prev: String) -> float:
	if r == "helm":
		return LADDER_HELM
	if r == "hall" and prev == "helm":
		return LADDER_HALL
	return OFF_LEFT if corridor.find(prev) < corridor.find(r) else OFF_RIGHT

## Her model's corridor and paintings, and a walk for this voyage if there
## isn't one yet: just aboard, in through the gangway door, then to your
## station. The duty screens call this too (ShiftPicture).
static func board_ship(ship: String, voyage: int) -> void:
	corridor = ShipInfo.model(ship).corridor
	decks = String(ShipInfo.model(ship).decks)
	var key := "%s:%d" % [ship, voyage]
	if World.captained(ship) and String(walk.get("key", "")).get_slice(":", 0) == ship:
		walk.key = key    # she docked with you aboard: you are where you were
	if walk.get("key", "") != key:
		walk = {"key": key, "route": ["hall"], "x": 40.0, "dest": ""}

## Already standing in room r at x (teleported aboard to a station).
static func stand_at(ship: String, voyage: int, r: String, x: float) -> void:
	board_ship(ship, voyage)
	walk = {"key": "%s:%d" % [ship, voyage], "route": [r], "x": x, "dest": r}

## One step of the walk toward room dest, stopping at work_x there (its
## WORK_X if not given); a new destination sets a new route from wherever
## you are. Shared with the duty screens, so the walk plays above the
## puzzle too (Tim, 15 Dec). Returns {room, x, moving, dir}.
static func step_walk(d: float, dest: String, work_x := -1.0) -> Dictionary:
	if walk.get("route", []).is_empty():
		walk.route = [dest]
		walk.x = work_x if work_x >= 0.0 else float(WORK_X.get(dest, 100))
	if walk.get("dest", "") != dest:
		walk.dest = dest
		walk.route = path(String(walk.route[0]), dest)
	var stop := work_x if work_x >= 0.0 else float(WORK_X.get(dest, 100))
	var r: Array = walk.route
	var cur: String = r[0]
	var target: float = exit_x(cur, r[1]) if r.size() > 1 else stop
	var x: float = walk.x
	var dir := signf(target - x)
	if absf(target - x) <= WALK_SPEED * d:
		x = target
		if r.size() > 1:
			r.pop_front()
			x = entry_x(r[0], cur)
	else:
		x += dir * WALK_SPEED * d
	walk.x = x
	var moving: bool = r.size() > 1 or absf(x - stop) > 0.5
	return {"room": String(r[0]), "x": x, "moving": moving, "dir": int(dir) if dir != 0 else 1}

func _walk(d: float) -> void:
	if _afar:
		if view == "deck" and _here() != _room_shown:
			_make_room()
		return
	var st := step_walk(d, _your_room())
	outside.you_room = _here()
	if view != "deck":
		return
	if _here() != _room_shown:
		_make_room()
	if room:
		room.move_player(Vector2i(roundi(st.x), 91), "walk" if st.moving else "idle", st.dir)

## A DECK painting of room id, added to parent: the workshop is the original
## aboard painting with its upper deck, the rest Astra's.
static func deck_room(parent: Control, id: String, sz: Vector2, at: Vector2i, look: Dictionary) -> RoomView:
	var r := RoomView.new()
	r.size = sz
	parent.add_child(r)
	if id == "workshop":
		r.stack = ["upper_deck", "hull_top"]
		r.setup("workshop", at, look)
	else:
		r.stack = ["res://art/ships/%s/deck_%s_above.png" % [decks, id]]
		r.setup_texture(load("res://art/ships/%s/deck_%s.png" % [decks, id]), at, look)
	return r

## DECK's painting for the room you're in; robots stand in the rooms of the
## seats they hold.
func _make_room() -> void:
	var id := _here()
	_room_shown = id
	if room:
		room.queue_free()
	var at := Vector2i(roundi(float(walk.get("x", 100.0))) if not _afar else 100, 91)
	room = deck_room(self, id, Vector2(get_viewport_rect().size.x, _pic_h), at, Game.profile().get("look", {}))
	if _afar:
		room.hide_player()
	move_child(room, 0)
	room.caption = ROOM_NAMES.get(id, "")
	room.caption_plate = true
	room.caption_top = StatusStrip.H + 1
	room.visible = view == "deck"
	_show_robots(_crew)

func _process(d: float) -> void:
	_walk(d)
	_refresh_t += d
	if _refresh_t > 0.5:
		_refresh_t = 0.0
		var loc := Game.location()
		if _afar:
			if World.voyage_at(_ship, Game.now()) != _voyage:
				Router.go("aboard", params)   # on to her next crossing
				return
		elif loc.kind != "ship" or loc.ship != _ship:
			Router.go_home()   # arrived and paid off while we watched
			return
		elif int(loc.voyage) != _voyage and not _sheet_open():
			Router.go("aboard")    # your own ship docked: you're still aboard
			return
		_refresh()

func _refresh() -> void:
	if not is_inside_tree():
		return
	var t := Game.now()
	var sh: Dictionary = World.SHIPS[_ship]
	var vt := World.voyage_times(_ship, _voyage)
	route.ship = sh.name
	route.from = World.port_name(vt.from)
	route.to = World.port_name(vt.to)
	route.passes = World.path_marks(World.voyage_path(_ship, _voyage)).slice(1, -1).map(
		func(m): return [World.port_name(m[0]), m[1]])
	route.wage = Game.fare_due(_ship, _voyage)
	route.mine = Game.is_mine(_ship)
	route.fleet = Game.my_ships().size() > 1
	var w := World.ship_at(_ship, t)
	route.idle = route.mine and World.held(_ship) and World.waiting(_ship, _voyage, t)
	var mn := World.mining(_ship, _voyage, t) if t < vt.depart and World.is_field(vt.from) else {}
	if not mn.is_empty() and route.idle:
		# your own ship out on a field: mining till she's full, then she waits for you
		var cut := (int(mn.total) - int(mn.left)) / World.SCOOPS_PER_CRATE
		route.status = "Hold full of ore. Awaiting your orders." if String(mn.phase) == "full" \
			else "Mining: %d of %d crates. Full in %s." % [cut, int(mn.total) / World.SCOOPS_PER_CRATE, Fmt.dur(maxi(0, World.full_at(_ship, _voyage) - t))]
		route.progress = 0.0
	elif route.idle:
		route.status = "Awaiting your orders."
		route.progress = 0.0
	elif not mn.is_empty():
		route.status = "Mining at %s. Heads off in %s." % [World.port_name(vt.from), Fmt.dur(vt.depart - t)]
		route.progress = 0.0
	elif t < vt.depart:
		route.status = "Docked. Casts off in %s." % Fmt.dur(vt.depart - t)
		if World.waiting(_ship, _voyage, t):
			route.status = "Waiting: her purse is light." if route.mine and Game.command(_ship).broke else "Waiting: no lane pays."
		route.progress = 0.0
	else:
		route.status = "Underway, %s. ~%s to go." % [Fmt.speed(float(w.speed)), Fmt.dur(vt.arrive - t)]
		route.progress = float(w.progress)
	if not _afar:
		var off := World.port_name(Game.leave_to()).to_upper()
		ashore.text = "LEAVE SHIP, TO %s" % off if _underway() else "GO ASHORE · %s" % off
		ashore.visible = view == "deck" or not _underway()
	if _afar:
		var here := Game.at_her_dock(_ship)
		_aboard_btn.text = "GO ABOARD" if here else "GO ABOARD · %d CR%s" % [Game.TELEPORT_FARE, " FROM HER PURSE" if int(Game.books(_ship).purse) >= Game.TELEPORT_FARE else ""]
	route.queue_redraw()
	var crew := Game.crew_for(_ship, _voyage)
	outside.follow(_ship, _voyage, crew)
	if room:
		# the painting's moving parts may care whether she's flying (Motion)
		room.set_state("underway", t >= vt.depart and t < vt.arrive)
	var sig := ""
	for c in crew:
		sig += "%s%s," % [c.station, "*" if c.you else ""]
	if sig != _crew_shown:
		_crew_shown = sig
		_crew = crew
		_show_robots(crew)
		board.refresh()
		papers.refresh()
	for ch in log_board.get_children():
		ch.queue_free()
	var entries := Game.ship_log(_ship, _voyage)
	for e in entries.slice(maxi(0, entries.size() - 4)):
		var l := label(e.text, Pal.CELADON)
		log_board.add_child(l)
	log_board.queue_sort()

## Robots at work on every seat no hand holds, each in its station's room.
## In the workshop: the bench, the floor and the upper deck by the bunks
## (the player has the electrical cabinet).
const ROBOT_SPOTS := [[Vector2i(98, 91), 1], [Vector2i(66, 91), -1], [Vector2i(30, -10), 1]]

func _show_robots(crew: Array) -> void:
	if room == null:
		return
	room.clear_figures()
	put_robots(room, _here(), crew, Game.cargo_left(_ship, _voyage) > 0)

## The robots whose seats are in room id, standing at their work there. While
## she's loading, the hold has whoever's free.
static func put_robots(r: RoomView, id: String, crew: Array, loading := false) -> void:
	var spots: Array = ROBOT_SPOTS if id == "workshop" else ROOM_SPOTS
	var k := 0
	for c in crew:
		if c.robot and (STATION_ROOM.get(c.station, "") == id or (loading and id == "cargo")) and k < spots.size():
			r.add_figure(spots[k][0], Crew.robot_look(int(c.seat)), spots[k][1], "work")
			k += 1
