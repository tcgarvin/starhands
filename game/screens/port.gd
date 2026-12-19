extends Screen
## A location (port, planet or station): one of its three venues
## (docs/location-screens.md). On top, the venue's painting, never tappable,
## with the people here standing in it and the button band across its
## bottom that moves between venues. Below, the venue's counter: a fixed
## height on every phone that never scrolls.
##   Social (Noodle Bar): people here, crews hiring, guilds; Comms, Locker
##   Ships (Docks): the WORK lever (opens all the work here), your ship,
##     berths and arrivals; Chart, Missions (the board)
##   Trade (Freight Exchange): the price board, the tug for sale
## The painting takes whatever height is left (160 px on 180x320, about
## 260 on an iPhone 14). Arriving lands you at Ships; reopening the app
## lands you at Ships too, if you're ashore (Tim, 14 Dec); moving
## between screens returns you to the venue you were last in.

const COUNTER_H := 160   # including the bottom safe inset

var room: RoomView
var band: ButtonBand
var goal_tab: GoalTab
var specks: Specks
var lever: WorkLever
var board: RowsBoard
var tug: TugGoal
var ship_btn: PixelButton
var slip: DispatchSlip
var counter: VBoxContainer
var venue := "ships"
var _port := ""
var _refresh_t := 0.0
var _crowd_t := 0.0
var _crowd_sig := ""
var _others := 0
var _names: Array = []

func build() -> void:
	_port = Game.location().get("port", "brassmoor")
	venue = Places.resolve(_port, params.get("venue", Game.venue()))
	Game.set_venue(venue)
	var vp := get_viewport_rect().size
	var scene_h := int(vp.y) - COUNTER_H
	_build_scene(vp, scene_h)
	_build_counter(vp, scene_h)
	Game.state_changed.connect(_refresh)
	_refresh()

# --- the painting ------------------------------------------------------------

func _build_scene(vp: Vector2, scene_h: int) -> void:
	var art := Places.art(_port, venue)
	room = RoomView.new()
	room.size = Vector2(vp.x, scene_h)
	room.floor_gap = 0 if art.band else Places.BAND
	room.placeholder_h = scene_h - Places.BAND
	add_child(room)
	var feet: Array = art.feet
	var how: Array = art.crowd
	if feet.is_empty():
		feet = [Vector2i(90, room.placeholder_h - 8)]
	var me_how: Array = how[0] if not how.is_empty() else [1, "idle"]
	room.facing = int(me_how[0])
	room.action = str(me_how[1]) if str(me_how[1]) != "walk" else "idle"
	var my_look: Dictionary = Game.profile().get("look", {})
	if art.tex:
		room.setup_texture(art.tex, feet[0], my_look)
	else:
		room.setup("", feet[0], my_look)
	# who's here: NPCs at this venue (players later), you first
	var here := World.crowd(_port, Game.now()).filter(func(p): return p.venue == venue)
	_crowd_sig = ",".join(here.map(func(p): return p.name))
	_names = ["You"]
	var looks := []
	for p in here:
		var rng := RandomNumberGenerator.new()
		rng.seed = int(p.seed)
		looks.append(Crew.random_look(rng))
		if not (str(p.name).begins_with("Trader") or str(p.name).begins_with("Docker")):
			_names.append(p.name)
	var k := 0
	for i in range(1, feet.size()):
		if k >= looks.size():
			break
		var h: Array = how[i] if i < how.size() else [1 if i % 2 else -1, "idle"]
		var act := str(h[1]) if str(h[1]) != "walk" else "idle"
		room.add_figure(feet[i], looks[k], int(h[0]), act)
		k += 1
	var rest := looks.slice(k)
	_others = rest.size()
	if art.size != "full" and not art.lanes.is_empty():
		specks = Specks.new()
		specks.room = room
		specks.size = room.size
		room.add_child(specks)
		room.move_child(specks, 0)   # behind the full-size people (and the rail)
		var cap := Specks.capacity(art.lanes)
		specks.setup(rest.slice(0, cap), art.lanes, hash(_port + venue))
		_others = maxi(0, rest.size() - cap)
	if not art.windows.is_empty() and art.tex:
		# real ships coming and going, through the painting's windows
		var traffic := Traffic.new()
		traffic.size = room.size
		room.add_child(traffic)
		room.move_child(traffic, 0)
		traffic.setup(room, _port, art.tex, art.windows)
	room.caption = World.port_name(_port).to_upper()
	room.caption_plate = true
	room.plate_extra = GoalTab.W + 5
	room.right_inset = MenuChip.INSET
	var others := Control.new()
	others.mouse_filter = Control.MOUSE_FILTER_IGNORE
	others.position = Vector2(0, scene_h - Places.BAND - 14)
	others.size = Vector2(vp.x, 12)
	others.draw.connect(_draw_others.bind(others))
	add_child(others)
	band = ButtonBand.new()
	band.position = Vector2(0, scene_h - Places.BAND)
	band.size = Vector2(vp.x, Places.BAND)
	band.draw_backing = not art.band
	band.setup(_port, venue)
	band.picked.connect(go_venue)
	add_child(band)
	goal_tab = GoalTab.new()
	goal_tab.pressed.connect(func(): open_sheet("goals"))
	add_child(goal_tab)
	MenuChip.attach(self, Safe.insets(self).top + 3)

## "and 4 others" on a dark plate just above the band, when more people are
## here than the painting has spots for.
func _draw_others(c: Control) -> void:
	if _others <= 0:
		return
	var f := PixelFont.get_font()
	var t := "and %d other%s" % [_others, "" if _others == 1 else "s"]
	var tw := int(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	c.draw_rect(Rect2(3, 0, tw + 6, 11), Pal.VOID)
	c.draw_string(f, Vector2(6, 1 + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MIST)

func go_venue(v: String) -> void:
	Game.set_venue(v)
	Router.go("port", {"venue": v})

# --- the counter ---------------------------------------------------------------

func _build_counter(vp: Vector2, scene_h: int) -> void:
	var bottom := maxi(4, int(Safe.insets(self).bottom))
	counter = VBoxContainer.new()
	counter.position = Vector2(4, scene_h + 3)
	counter.size = Vector2(vp.x - 8, COUNTER_H - 3 - bottom)
	counter.add_theme_constant_override("separation", 3)
	add_child(counter)
	var d := Game.dispatch()
	if not d.is_empty():
		slip = DispatchSlip.new(d)
		slip.dismissed.connect(func():
			slip.queue_free()
			slip = null)
		slip.fleet_tapped.connect(func(): open_sheet("ships"))
		counter.add_child(slip)
	match venue:
		"ships":
			_ships_counter()
		"social":
			_social_counter()
		"trade":
			_trade_counter()

func _two_buttons(a: String, b: String, fa: Callable, fb: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	for pair in [[a, fa], [b, fb]]:
		var btn := PixelButton.new(pair[0], "plain")
		btn.custom_minimum_size = Vector2(0, 15)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(pair[1])
		row.add_child(btn)
	counter.add_child(row)

func _ships_counter() -> void:
	lever = WorkLever.new()
	lever.pressed.connect(_work)
	counter.add_child(lever)
	if not Game.my_ships().is_empty():
		ship_btn = PixelButton.new("MY SHIP", "ghost")
		ship_btn.custom_minimum_size = Vector2(0, 13)
		ship_btn.pressed.connect(_my_ship)
		counter.add_child(ship_btn)
	_two_buttons("CHART", "MISSIONS", func(): open_sheet("chart"), func(): open_sheet("missions"))
	board = RowsBoard.new("BERTHS & ARRIVALS")
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.row_tapped.connect(_sign)
	counter.add_child(board)

func _social_counter() -> void:
	board = RowsBoard.new()
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.row_tapped.connect(_sign)
	counter.add_child(board)
	_two_buttons("COMMS", "LOCKER", func(): open_sheet("comms"), func(): open_sheet("locker"))

func _trade_counter() -> void:
	tug = TugGoal.new()
	tug.tapped.connect(func():
		if Game.can_buy().ok or (not Game.my_ships().is_empty() and Game.my_ships().size() < Game.FLEET_CAP and _port == Game.SHIPYARD):
			open_sheet("buy")
		elif not Game.my_ships().is_empty():
			_my_ship())
	counter.add_child(tug)
	board = RowsBoard.new("EXCHANGE")
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.row_tapped.connect(func(id): if id == "goods": open_sheet("goods"))
	counter.add_child(board)

# --- updating in place ---------------------------------------------------------

func _process(d: float) -> void:
	_refresh_t += d
	_crowd_t += d
	if _refresh_t > 1.0:
		_refresh_t = 0.0
		var loc := Game.location()
		if loc.kind != "port" or loc.port != _port:
			Router.go_home()
			return
		_refresh()
	if _crowd_t > 10.0:
		_crowd_t = 0.0
		var here := World.crowd(_port, Game.now()).filter(func(p): return p.venue == venue)
		if ",".join(here.map(func(p): return p.name)) != _crowd_sig and get_child_count() > 0 and not _sheet_open():
			Router.go("port", {"venue": venue})   # the crowd changed: redraw who's here

func _sheet_open() -> bool:
	for c in get_children():
		if c is Sheet or c is StationSheet:
			return true
	return false

func _refresh() -> void:
	if not is_inside_tree() or room == null:
		return
	var t := Game.now()
	var c := Game.credits()
	room.caption_right = Fmt.cr(c)
	room.queue_redraw()
	var g := Game.pinned_goal()
	goal_tab.progress = g.progress
	goal_tab.done = g.done
	var f := PixelFont.get_font()
	var cw := int(f.get_string_size(room.caption_right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	goal_tab.position = Vector2(size.x - 5 - cw - 5 - GoalTab.W - MenuChip.INSET, Safe.insets(self).top + 4)
	goal_tab.queue_redraw()
	match venue:
		"ships":
			lever.summary = Game.work_summary()
			lever.rested = Game.rested()
			lever.queue_redraw()
			if ship_btn:
				ship_btn.text = _fleet_words()
			board.set_rows(CounterRows.berths_and_arrivals(_port, t))
		"social":
			var rows := [{"head": "PEOPLE HERE"}]
			for l in CounterRows.people_lines(_names, int(size.x) - 26):
				rows.append({"text": l, "colour": Pal.PALE})
			rows.append({"head": "CREWS HIRING"})
			var hiring := CounterRows.crews_hiring(_port, t)
			if hiring.is_empty():
				rows.append({"text": "Nobody's hiring just now.", "colour": Pal.HAZE})
			rows.append_array(hiring.slice(0, 3))
			rows.append({"head": "GUILDS"})
			rows.append({"text": "No guilds in %s yet." % World.port_name(_port), "colour": Pal.HAZE})
			board.set_rows(rows)
		"trade":
			_tug_strip(c)
			tug.queue_redraw()
			board.set_rows(CounterRows.exchange(_port, t))

## The Dray for sale: what you've saved, that you can buy her (Brassmoor
## only), or your own ship's purse.
func _tug_strip(c: int) -> void:
	tug.fraction = float(c) / World.TUG_PRICE
	tug.text = "Dray for sale: %s" % Fmt.cr(World.TUG_PRICE)
	tug.sub = "You have %s. %s to go." % [Fmt.cr(c).trim_suffix(" CR"), Fmt.cr(maxi(0, World.TUG_PRICE - c)).trim_suffix(" CR")]
	tug.lit = false
	var mine := Game.my_ships()
	if not mine.is_empty() and mine.size() < Game.FLEET_CAP and _port == Game.SHIPYARD:
		# the yard stays open at the Exchange until you have your fleet
		# (docs/fleet), saving up for the next one as for the first
		var price := World.TUG_PRICE
		tug.text = "Shipyard: Dray or Cob, %s" % Fmt.cr(price)
		tug.fraction = minf(1.0, float(c) / price)
		tug.lit = c >= price
		tug.sub = "Ship %d of %d. You can afford her." % [mine.size() + 1, Game.FLEET_CAP] if c >= price \
			else "Ship %d of %d. You have %s, %s to go." % [mine.size() + 1, Game.FLEET_CAP, Fmt.cr(c).trim_suffix(" CR"), Fmt.cr(price - c).trim_suffix(" CR")]
	elif not mine.is_empty() and not Game.can_buy().ok:
		var s: Dictionary = Game.owned_ships()[0]
		tug.fraction = 1.0
		tug.lit = true
		if mine.size() == 1:
			tug.text = "%s. Purse %s" % [s.name, Fmt.cr(int(Game.books(s.id).purse))]
			tug.sub = s.status
		else:
			tug.text = "Your fleet: %d ships" % mine.size()
			tug.sub = _fleet_words()
	elif Game.can_buy().ok:
		tug.lit = true
		tug.text = "Shipyard: Dray or Cob, %s" % Fmt.cr(World.TUG_PRICE) if not mine.is_empty() else tug.text
		tug.sub = "Ship %d of %d. You can afford her." % [mine.size() + 1, Game.FLEET_CAP] if not mine.is_empty() else "You can afford her. See her."
	elif c >= World.TUG_PRICE:
		tug.sub = "She's at %s." % World.port_name(Game.SHIPYARD)

# --- actions ---------------------------------------------------------------------

## The WORK lever: all the work here, to pick a station and then a ship.
func _work() -> void:
	open_sheet("allwork")

## The MY SHIP strip's words: your ship and how she is, or with a fleet
## (docs/fleet) how many and how many are stuck.
func _fleet_words() -> String:
	var mine := Game.my_ships()
	if mine.size() == 1:
		var s: Dictionary = Game.owned_ships()[0]
		return "%s · %s" % [s.name, s.status]
	var stuck := Game.fleet().filter(func(f): return f.stuck != "").size()
	return "FLEET · %d ships%s" % [mine.size(), " · %d stuck" % stuck if stuck > 0 else ""]

## Your ship, from here: straight aboard her, on SHIP (Tim, 17 Dec). Only
## if you can't board her (no fare for the teleport) does she open from afar,
## with why. With a fleet (docs/fleet), the FLEET sheet instead.
func _my_ship() -> void:
	if Game.my_ships().size() > 1:
		open_sheet("ships")
		return
	if Game.board_mine().ok:
		Aboard.view = "ship"
		Router.go("aboard")
	else:
		Router.go("aboard", {"afar": Game.my_ship()})

func _sign(id: String) -> void:
	if not id.begins_with("berth:"):
		return
	var p := id.split(":")
	var r := Game.sign_berth(p[1], int(p[2]))
	if r.ok:
		Router.go("aboard")
	else:
		board.note = r.why
		board.queue_redraw()

## Open a venue sheet by name: goals, allwork, chart, missions, comms, goods, locker, fleet.
## "chart:<port>" opens the chart with that port's options over it.
func open_sheet(n: String) -> Sheet:
	if n.begins_with("chart:"):
		var c := open_sheet("chart") as ChartSheet
		return c.open_port(n.trim_prefix("chart:")) if World.PORTS.has(n.trim_prefix("chart:")) else c
	var s: Sheet
	match n:
		"goals":
			s = GoalsSheet.new()
			s.closed.connect(_refresh)
		"allwork":
			s = AllWorkSheet.new()
		"chart":
			s = ChartSheet.new()
		"comms":
			s = CommsSheet.new()
		"goods":
			s = GoodsSheet.new()
		"locker":
			s = LockerSheet.new()
			s.closed.connect(func(): Router.go("port", {"venue": venue}))
		"fleet":
			s = BoughtSheet.new()
		"ships":
			s = FleetSheet.new()
		"missions":
			s = MissionsSheet.new()
		"buy":
			s = BuySheet.new()
		"join":
			var p := Game.best_work()
			if p.kind != "join":
				return null
			s = JoinSheet.new(p)
		_:
			return null
	return Sheet.open_on(self, s)
