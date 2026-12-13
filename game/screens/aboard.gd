extends Screen
## Aboard a ship (art direction v2): the workshop above with the crew who've
## signed on standing about, then the ship's own instruments: a route plate
## showing where she's bound and how far along, the duty roster, the log,
## and your station. The berth wage is paid when the ship arrives.

const BOTTOM := 214

var route: RoutePlate
var roster: DeparturesBoard
var log_board: DeparturesBoard
var ashore: PixelButton
var work: PixelButton
var room: RoomView
var _ship := ""
var _voyage := 0
var _refresh_t := 0.0
var _crew_shown := -1

func build() -> void:
	var loc := Game.location()
	_ship = loc.ship
	_voyage = int(loc.voyage)
	var vp := get_viewport_rect().size
	var top := int(vp.y) - BOTTOM

	room = RoomView.new()
	room.size = Vector2(vp.x, top)
	add_child(room)
	room.stack = ["upper_deck", "hull_top"]
	room.setup("workshop", Vector2i(137, 51), Game.profile().get("look", {}))

	var v := VBoxContainer.new()
	v.position = Vector2(4, top + 2)
	v.size = Vector2(vp.x - 8, BOTTOM - 4)
	v.add_theme_constant_override("separation", 3)
	add_child(v)
	route = RoutePlate.new()
	v.add_child(route)
	roster = DeparturesBoard.new()
	roster.title = "DUTY ROSTER"
	v.add_child(roster)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	work = PixelButton.new("WORK ELECTRICAL", "primary")
	work.custom_minimum_size = Vector2(0, 17)
	work.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	work.pressed.connect(func(): Router.go("electrical", {"context": {"kind": "aboard", "ship": _ship}}))
	row.add_child(work)
	ashore = PixelButton.new("ASHORE", "ghost")
	ashore.custom_minimum_size = Vector2(44, 17)
	ashore.pressed.connect(func():
		if Game.leave_berth().ok:
			Router.go_home())
	row.add_child(ashore)
	v.add_child(row)
	log_board = DeparturesBoard.new()
	log_board.title = "SHIP'S LOG"
	log_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(log_board)
	Game.state_changed.connect(_refresh)
	_refresh()

func _process(d: float) -> void:
	_refresh_t += d
	if _refresh_t > 0.5:
		_refresh_t = 0.0
		var loc := Game.location()
		if loc.kind != "ship" or loc.ship != _ship:
			Router.go_home()   # arrived and paid off while we watched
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
	route.wage = roundi(float(sh.wage) * sh.leg / 60.0)
	if t < vt.depart:
		route.status = "Docked. Casts off in %s." % Fmt.dur(vt.depart - t)
		route.progress = 0.0
		ashore.visible = true
	else:
		route.status = "Underway. %s to go." % Fmt.dur(vt.arrive - t)
		route.progress = float(t - vt.depart) / (vt.arrive - vt.depart)
		ashore.visible = false
	route.queue_redraw()
	var crew := Game.crew_for(_ship, _voyage)
	var aboard := 0
	for c in crew:
		if c.who != "":
			aboard += 1
	if aboard != _crew_shown:
		_crew_shown = aboard
		for ch in roster.get_children():
			ch.queue_free()
		var rng := RandomNumberGenerator.new()
		var spots := [Vector2i(30, 51), Vector2i(70, 51), Vector2i(104, 51)]
		var k := 0
		for c in crew:
			var who: String = "You" if c.you else (c.who if c.who != "" else "open")
			roster.add_child(_roster_row(World.STATIONS[c.station].name, who, c.you, c.who != ""))
			if c.npc and c.who != "" and k < spots.size() and not room.has_meta("crew_" + c.who):
				rng.seed = hash(c.who)
				room.add_figure(spots[k], Microsprite.random_look(rng))
				room.set_meta("crew_" + c.who, true)
				k += 1
		roster.note = "You're %s." % Fmt.rested_word(Game.rested())
	for ch in log_board.get_children():
		ch.queue_free()
	var entries := Game.ship_log(_ship, _voyage)
	for e in entries.slice(maxi(0, entries.size() - 4)):
		var l := label(e.text, Pal.CELADON)
		log_board.add_child(l)
	log_board.queue_sort()
	roster.queue_sort()

func _roster_row(station: String, who: String, you: bool, filled: bool) -> Control:
	var row := HBoxContainer.new()
	var st := label(station, Pal.MIST)
	st.custom_minimum_size = Vector2(62, 0)
	st.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(st)
	var wl := label(who, Pal.GOLD if you else (Pal.BONE if filled else Pal.STEEL))
	wl.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(wl)
	return row
