extends Screen
## Aboard a ship (art direction v2): the workshop above with the crew who've
## signed on standing about, then the ship's own instruments: a route plate
## showing where she's bound and how far along, the duty roster, the log,
## and your station. The berth wage is paid when the ship arrives.

var route: RoutePlate
var stations: StationStrip
var log_board: DeparturesBoard
var ashore: PixelButton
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
	var top := RoomView.SCENE_H

	room = RoomView.new()
	room.size = Vector2(vp.x, top)
	add_child(room)
	room.stack = ["upper_deck", "hull_top"]
	room.setup("workshop", Vector2i(131, 91), Game.profile().get("look", {}))

	var v := VBoxContainer.new()
	v.position = Vector2(4, top + 2)
	v.size = Vector2(vp.x - 8, vp.y - top - maxi(4, Safe.insets(self).bottom))
	v.add_theme_constant_override("separation", 3)
	add_child(v)
	route = RoutePlate.new()
	v.add_child(route)
	# the duty roster is the station strip: who's on each station
	stations = StationStrip.new()
	stations.picked.connect(func(st): StationSheet.open_on(self, st))
	v.add_child(stations)
	ashore = PixelButton.new("STEP ASHORE", "ghost")
	ashore.custom_minimum_size = Vector2(0, 15)
	ashore.pressed.connect(func():
		if Game.leave_berth().ok:
			Router.go_home())
	v.add_child(ashore)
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
	route.wage = roundi(float(sh.wage) * (vt.arrive - maxi(vt.depart, Game.joined_at(_ship, _voyage))) / 60.0)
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
		var subs := {}
		var cols := {}
		var rng := RandomNumberGenerator.new()
		# workshop floor, the bench, and the upper deck by the bunks
		var spots := [[Vector2i(66, 91), -1], [Vector2i(98, 91), 1], [Vector2i(30, -10), 1]]
		var k := 0
		for c in crew:
			var who: String = "You" if c.you else (c.who if c.who != "" else "Open")
			# a station with several slots shows you, else the first filled
			if not subs.has(c.station) or c.you or (subs[c.station] == "Open" and c.who != ""):
				subs[c.station] = who
				cols[c.station] = Pal.GOLD if c.you else (Pal.BONE if c.who != "" else Pal.STEEL)
			if c.npc and c.who != "" and k < spots.size() and not room.has_meta("crew_" + c.who):
				rng.seed = hash(c.who)
				room.add_figure(spots[k][0], Crew.random_look(rng), spots[k][1])
				room.set_meta("crew_" + c.who, true)
				k += 1
		for st in StationStrip.ORDER:
			if not subs.has(st):
				subs[st] = "None"
				cols[st] = Pal.GUNMETAL
		stations.subs = subs
		stations.sub_colours = cols
		stations.queue_redraw()
	for ch in log_board.get_children():
		ch.queue_free()
	var entries := Game.ship_log(_ship, _voyage)
	for e in entries.slice(maxi(0, entries.size() - 4)):
		var l := label(e.text, Pal.CELADON)
		log_board.add_child(l)
	log_board.queue_sort()
