extends Screen
## A port: where your hand is standing, the ships at the dock, the job board,
## and your savings against the price of a tug.

var board: DeparturesBoard
var goal: TugGoal
var stations: StationStrip
var room: RoomView
var _port := ""
var _refresh_t := 0.0
var _people := []

func build() -> void:
	_port = Game.location().get("port", "brassmoor")
	var info: Dictionary = World.PORTS[_port]
	var vp := get_viewport_rect().size
	var top := RoomView.SCENE_H

	room = RoomView.new()
	room.size = Vector2(vp.x, top)
	room.placeholder_h = top
	add_child(room)
	var spots := _spots()
	var crowd := _crowd()
	room.facing = crowd[0][0]
	room.setup(_port, spots[0], Game.profile().get("look", {}))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(_port)
	for i in range(1, spots.size()):
		var how: Array = crowd[i] if i < crowd.size() else [1 if i % 2 else -1, "idle"]
		room.add_figure(spots[i], Crew.random_look(rng), int(how[0]), str(how[1]))
	room.caption = info.name.to_upper()

	var v := VBoxContainer.new()
	v.position = Vector2(4, top + 2)
	v.size = Vector2(vp.x - 8, vp.y - top - maxi(4, Safe.insets(self).bottom))
	v.add_theme_constant_override("separation", 3)
	add_child(v)
	goal = TugGoal.new()
	v.add_child(goal)
	stations = StationStrip.new()
	stations.picked.connect(func(st): StationSheet.open_on(self, st))
	v.add_child(stations)
	board = DeparturesBoard.new()
	board.title = "BERTHS"
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(board)
	Game.state_changed.connect(_refresh)
	_refresh()
	board.resized.connect(_refresh, CONNECT_ONE_SHOT)


## Where people stand on the concourse painting: [player, others...].
func _spots() -> Array:
	var notes := "res://art/rooms/%s.json" % _port
	if FileAccess.file_exists(notes):
		var j = JSON.parse_string(FileAccess.get_file_as_string(notes))
		if j is Dictionary and j.has("feet"):
			var out := []
			for p in j.feet:
				out.append(Vector2i(int(p[0]), int(p[1])))
			if not out.is_empty():
				return out
	return [Vector2i(40, 98), Vector2i(80, 98), Vector2i(120, 98), Vector2i(156, 98)]

## How each person on the concourse stands: [facing, action], player first.
func _crowd() -> Array:
	var notes := "res://art/rooms/%s.json" % _port
	if FileAccess.file_exists(notes):
		var j = JSON.parse_string(FileAccess.get_file_as_string(notes))
		if j is Dictionary and j.has("crowd") and not j.crowd.is_empty():
			return j.crowd
	return [[1, "idle"]]

func _process(d: float) -> void:
	_refresh_t += d
	if _refresh_t > 1.0:
		_refresh_t = 0.0
		if Game.location().kind != "port" or Game.location().port != _port:
			Router.go_home()
			return
		_refresh()

func _refresh() -> void:
	if not is_inside_tree():
		return
	var c := Game.credits()
	room.caption_right = Fmt.cr(c)
	room.queue_redraw()
	goal.fraction = float(c) / World.TUG_PRICE
	goal.text = "Your tug: %s / %s" % [Fmt.cr(c).trim_suffix(" CR"), Fmt.cr(World.TUG_PRICE)]
	goal.sub = "You're %s." % Fmt.rested_word(Game.rested())
	goal.queue_redraw()
	for ch in board.get_children():
		ch.queue_free()
	var t := Game.now()
	var posts := Game.postings(_port).filter(func(p): return p.kind == "berth")
	var offers := Game.station_offers("electrical")
	var n: int = offers.dockside.size() + offers.underway.filter(func(o): return o.ok).size()
	stations.subs = {"electrical": "%d ships" % n if n != 1 else "1 ship"}
	stations.sub_colours = {"electrical": Pal.GOLD}
	stations.queue_redraw()
	for p in posts:
		var sh: Dictionary = World.SHIPS[p.ship]
		var card: Card
		if p.kind == "berth":
			var open := 0
			for cr in p.crew:
				if cr.who == "":
					open += 1
			card = Card.new(sh.name, [
				"Berth to %s, %s" % [World.port_name(p.to), Fmt.dur(p.leg)],
				"Sails in %s. %d of %d open" % [Fmt.dur(p.depart - t), open, p.crew.size()]],
				"%d CR" % p.pay, Pal.BONE)
			card.pressed.connect(_sign.bind(p))
		else:
			continue
		board.add_child(card)
	var due := []
	for id in World.SHIPS:
		var w := World.ship_at(id, t)
		if w.state == "transit" and w.to == _port:
			due.append([w.arrive - t, World.SHIPS[id].name])
	due.sort()
	# fill the board's spare height with ships due in, nearest first
	var room_left := int(board.size.y) - DeparturesBoard.HEAD - 2 * DeparturesBoard.PAD - 13 - 35 * posts.size()
	if posts.is_empty():
		room_left -= 12
		var none := label("No berths open right now.", Pal.HAZE)
		board.add_child(none)
	for d in due.slice(0, maxi(0, (room_left - 12) / 25)):
		var w2 := World.ship_at(_ship_id(d[1]), t)
		var dc := Card.new(d[1], ["Due in %s from %s" % [Fmt.dur(d[0]), World.port_name(w2.from)]], "", Pal.STEEL)
		dc.tappable = false
		board.add_child(dc)
	board.note = ""
	board.update_minimum_size()
	board.queue_sort()
	board.queue_redraw()

func _ship_id(ship_name: String) -> String:
	for id in World.SHIPS:
		if World.SHIPS[id].name == ship_name:
			return id
	return ""

func _sign(p: Dictionary) -> void:
	var r := Game.sign_berth(p.ship, int(p.voyage))
	if r.ok:
		Router.go("aboard")
	else:
		board.note = r.why
		board.queue_redraw()


