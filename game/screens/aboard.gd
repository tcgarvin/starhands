extends Screen
## Aboard a ship (art direction v2). The picture has three views, picked by
## the NAV · SHIP · DECK band under it (docs: ship views): NAV is the closed
## hull among the stars, SHIP the same hull with its roof lifted and who's in
## each room, DECK one room side-on: your station's room at first, with
## doors to walk aft and fore, or any room tapped in SHIP. Then the ship's own
## instruments: a route plate showing where she's bound, how far along and
## how fast (x1 = her robots alone), the duty roster (robots on every seat
## but yours), the log, and your station. The fare is paid when she arrives.

var route: RoutePlate
var stations: StationStrip
var log_board: DeparturesBoard
var ashore: PixelButton
var room: RoomView
var outside: ShipView
var band: ViewBand
## The view you were last on, kept while the game runs. DECK by default.
static var view := "deck"
## The room DECK shows; "" means your station's room.
static var deck_room := ""
var aft_btn: PixelButton
var fore_btn: PixelButton
var _pic_h := 0
var _crew: Array = []

## The tug's rooms in corridor order, aft to fore (Astra's paintings in
## res://art/ships/foundry_tug/, except the workshop, which is the
## original aboard painting with its upper deck).
const DECK_ROOMS := [["engine", "ENGINE ROOM"], ["workshop", "WORKSHOP"], ["cargo", "CARGO HOLD"],
	["bunks", "BUNKS"], ["galley", "GALLEY"], ["hall", "GANGWAY HALL"], ["helm", "HELM"],
	["forepeak", "FOREPEAK"]]
const STATION_ROOM := {"electrical": "workshop", "engine": "engine", "cargo": "cargo", "helm": "helm"}
## Where robots stand in a tug room (x in the 180 frame, feet y), and facing.
const ROOM_SPOTS := [[Vector2i(72, 91), 1], [Vector2i(118, 91), -1]]
var _ship := ""
var _voyage := 0
var _refresh_t := 0.0
var _crew_shown := -1

func build() -> void:
	var loc := Game.location()
	_ship = loc.ship
	_voyage = int(loc.voyage)
	var vp := get_viewport_rect().size
	# the band takes its 15 px from the top of the picture, so the
	# instruments below keep their room (DECK crops the hull roof)
	var top := RoomView.SCENE_H - ViewBand.H - 1

	_pic_h = top
	_crew = Game.crew_for(_ship, _voyage)
	outside = ShipView.new()
	outside.size = Vector2(vp.x, top)
	outside.room_picked.connect(func(id):
		deck_room = id
		band.pick("deck"))
	add_child(outside)
	aft_btn = PixelButton.new("", "ghost")
	aft_btn.position = Vector2(2, top - 15)
	aft_btn.size = Vector2(86, 13)
	aft_btn.pressed.connect(func(): _step(-1))
	add_child(aft_btn)
	fore_btn = PixelButton.new("", "ghost")
	fore_btn.position = Vector2(vp.x - 88, top - 15)
	fore_btn.size = Vector2(86, 13)
	fore_btn.pressed.connect(func(): _step(1))
	add_child(fore_btn)

	band = ViewBand.new()
	band.position = Vector2(2, top + 1)
	band.size = Vector2(vp.x - 4, ViewBand.H)
	band.picked.connect(_show_view)
	add_child(band)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--room="):
			deck_room = a.trim_prefix("--room=")   # dev: DECK on a room
		if a.begins_with("--view="):
			view = a.trim_prefix("--view=")   # dev: open on a view
		if a.begins_with("--layer="):
			ShipView.layer = int(a.trim_prefix("--layer="))   # dev: SHIP deck
	band.current = view
	band.pick(view)
	top += ViewBand.H + 1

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

func _show_view(v: String) -> void:
	view = v
	if v == "deck":
		_make_room()
	if room:
		room.visible = v == "deck"
	if v != "deck":
		aft_btn.visible = false
		fore_btn.visible = false
	outside.visible = v != "deck"
	if v != "deck":
		outside.mode = v

func _your_room() -> String:
	for c in _crew:
		if c.you:
			return STATION_ROOM.get(c.station, "workshop")
	return "workshop"

func _room_index(id: String) -> int:
	for i in DECK_ROOMS.size():
		if DECK_ROOMS[i][0] == id:
			return i
	return 1

## Walk one door aft (-1) or fore (+1).
func _step(d: int) -> void:
	var i := clampi(_room_index(_current_room()) + d, 0, DECK_ROOMS.size() - 1)
	deck_room = DECK_ROOMS[i][0]
	_make_room()

func _current_room() -> String:
	return deck_room if deck_room != "" else _your_room()

## DECK's painting for the room on show: you stand in it if it's your
## station's room; robots stand in the rooms of the seats they hold.
func _make_room() -> void:
	var id := _current_room()
	if room:
		room.queue_free()
	room = RoomView.new()
	room.size = Vector2(get_viewport_rect().size.x, _pic_h)
	add_child(room)
	move_child(room, 0)
	var look: Dictionary = Game.profile().get("look", {}) if id == _your_room() else {}
	if id == "workshop":
		room.stack = ["upper_deck", "hull_top"]
		room.setup("workshop", Vector2i(131, 91), look)
	else:
		room.stack = ["res://art/ships/foundry_tug/deck_%s_above.png" % id]
		room.setup_texture(load("res://art/ships/foundry_tug/deck_%s.png" % id), Vector2i(100, 91), look)
	var i := _room_index(id)
	room.caption = DECK_ROOMS[i][1]
	room.caption_plate = true
	aft_btn.text = "< " + DECK_ROOMS[i - 1][1] if i > 0 else ""
	aft_btn.visible = i > 0 and view == "deck"
	fore_btn.text = DECK_ROOMS[i + 1][1] + " >" if i < DECK_ROOMS.size() - 1 else ""
	fore_btn.visible = i < DECK_ROOMS.size() - 1 and view == "deck"
	_show_robots(_crew)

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
	route.wage = Game.fare_due(_ship, _voyage)
	var w := World.ship_at(_ship, t)
	if t < vt.depart:
		route.status = "Docked. Casts off in %s." % Fmt.dur(vt.depart - t)
		route.progress = 0.0
		ashore.visible = true
	else:
		route.status = "Underway, %s. ~%s to go." % [Fmt.speed(float(w.speed)), Fmt.dur(vt.arrive - t)]
		route.progress = float(w.progress)
		ashore.visible = false
	route.queue_redraw()
	var crew := Game.crew_for(_ship, _voyage)
	outside.progress = route.progress
	outside.docked = t < vt.depart
	outside.crew = crew
	var aboard := 0
	for c in crew:
		if c.you:
			aboard += 1
	if aboard != _crew_shown:
		_crew_shown = aboard
		var subs := {}
		var cols := {}
		_crew = crew
		_show_robots(crew)
		for c in crew:
			# robots work every seat no hand holds
			var who: String = "You" if c.you else "Robot"
			if not subs.has(c.station) or c.you:
				subs[c.station] = who
				cols[c.station] = Pal.GOLD if c.you else Pal.STEEL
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

## Robots at work on every seat no hand holds, each in its station's room.
## In the workshop: the bench, the floor and the upper deck by the bunks
## (the player has the electrical cabinet).
const ROBOT_SPOTS := [[Vector2i(98, 91), 1], [Vector2i(66, 91), -1], [Vector2i(30, -10), 1]]

func _show_robots(crew: Array) -> void:
	if room == null:
		return
	room.clear_figures()
	var id := _current_room()
	var spots: Array = ROBOT_SPOTS if id == "workshop" else ROOM_SPOTS
	var k := 0
	for c in crew:
		if c.robot and STATION_ROOM.get(c.station, "") == id and k < spots.size():
			room.add_figure(spots[k][0], Crew.robot_look(int(c.seat)), spots[k][1], "work")
			k += 1
