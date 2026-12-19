extends Node2D
## App shell: the backdrop (the room around the game), the screen root, and
## (in debug builds) the dev bar with the time-advance button.
## Command-line user args (after `--`): --screen=<name>, --view=nav|ship|deck
## (with --screen=aboard), --no-save, --fresh,
## --demo (a station screen plays itself), --sheet=<station> (open that
## station's sheet on the start screen), --join (with --screen=electrical:
## teleport to a ship underway first), --at=<port> (put the hand ashore
## there), --venue=<social|ships|trade>, --open=<sheet> (goals, allwork,
## chart, comms, locker, fleet, join: open a venue sheet), --tap-band=<slot>, --arrive (ride a
## berth to the other port first, for the dispatch), --no-devbar,
## --alert (red alert for the motion layer), --next-sighting (skip to a passing ship), --room=<id> (with --screen=aboard),
## --board=<ship id> (which ship --screen=aboard boards), --underway (a third of the way across),
## --own=<name> [--lane=<port>] [--away=<days>] [--purse=<CR>] [--mine] (own a Dray, on an idle route, with money, go aboard),
## --cargo=<good>:<n>, --sell=<good>, --cast=<port>, --then=<seconds> (captain her, in the order given),
## --field (with --screen=helm|mining: join a miner out on her field).

const BACKDROPS := {"title": "hull", "port": "port"}

@onready var ui: CanvasLayer = $UI
@onready var screen_root: Control = $UI/ScreenRoot
var backdrop: Backdrop

## Integer scaling leaves a black margin where the screen isn't a multiple
## of the scale. Size the game's viewport to the screen instead: pick the
## largest whole scale that fits the 180x320 design, then make the viewport
## exactly screen / scale, so the art runs to every edge.
func _fit_screen() -> void:
	var win := get_window()
	var px := win.size
	if px.x <= 0 or px.y <= 0:
		return
	var k := maxi(1, mini(px.x / 180, px.y / 320))
	win.content_scale_size = Vector2i(px.x / k, px.y / k)

func _ready() -> void:
	_fit_screen()
	get_window().size_changed.connect(_fit_screen)
	RenderingServer.set_default_clear_color(Pal.VOID)
	backdrop = Backdrop.new()
	add_child(backdrop)
	move_child(backdrop, 0)
	Router.screen_changed.connect(func(n): backdrop.style = BACKDROPS.get(n, "hull"))
	screen_root.theme = UiTheme.get_theme()
	Router.root = screen_root
	var args := OS.get_cmdline_user_args()
	if OS.is_debug_build() and not "--no-devbar" in args:
		_add_dev_bar()
	var start := ""
	var sheet := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--screen="):
			start = a.trim_prefix("--screen=")
		if a.begins_with("--sheet="):
			sheet = a.trim_prefix("--sheet=")
	if start != "" and start != "title" and not Game.has_profile():
		Game.sign_on("Tester", Crew.default_look())
	if "--alert" in args:
		Motion.world["alert"] = true   # dev: red alert, to see what reacts
	var open_sheet := ""
	var band_tap := ""
	for a in args:
		if a.begins_with("--at="):
			Game.dev_place(a.trim_prefix("--at="))
		if a.begins_with("--venue="):
			Game.set_venue(a.trim_prefix("--venue="))
		if a.begins_with("--open="):
			open_sheet = a.trim_prefix("--open=")
		if a.begins_with("--tap-band="):
			band_tap = a.trim_prefix("--tap-band=")
	var own := ""
	var lane := ""
	var away := 0.0
	var purse := 0
	var hull := "dray"
	for a in args:
		if a.begins_with("--hull="):
			hull = a.trim_prefix("--hull=")    # dev: --own=NAME --hull=cob
		if a.begins_with("--own="):
			own = a.trim_prefix("--own=")
		if a.begins_with("--lane="):
			lane = a.trim_prefix("--lane=")
		if a.begins_with("--away="):
			away = float(a.trim_prefix("--away="))
		if a.begins_with("--purse="):
			purse = int(a.trim_prefix("--purse="))
		if a.begins_with("--credits="):
			Game.dev_credits(int(a.trim_prefix("--credits=")))
	if own != "":
		if not Game.has_profile():
			Game.sign_on("Tester", Crew.default_look())
		var v := Game.venue()
		var names := own.split(",")
		var hulls := hull.split(",")
		for i in names.size():    # --own=TESS,ROSIE --hull=dray,cob: a fleet
			Game.dev_own(names[i], lane if i == 0 else "", away if i == names.size() - 1 else 0.0, purse, hulls[mini(i, hulls.size() - 1)])
		Game.set_venue(v)
	if "--mine" in args:
		Game.board_mine()
	for a in args:
		# dev: captain her, in the order given
		if a.begins_with("--cargo="):
			var b := a.trim_prefix("--cargo=").split(":")
			Game.buy_cargo(b[0], int(b[1]))
		if a.begins_with("--cast="):
			Game.cast_off(a.trim_prefix("--cast="))
		if a.begins_with("--sell="):
			Game.sell_cargo(a.trim_prefix("--sell="), 999)
		if a.begins_with("--idle="):
			Game.set_idle_after(int(a.trim_prefix("--idle=")))
		if a == "--take":
			Game.take_command()
		if a.begins_with("--then="):
			Game.advance_time(int(a.trim_prefix("--then=")))
	if "--arrive" in args:
		_board_any_ship()
		var loc := Game.location()
		if loc.kind == "ship":
			Game.advance_time(World.voyage_times(loc.ship, int(loc.voyage)).arrive - Game.now() + 30)
	if start == "afar":
		var which := Game.my_ship()
		for a in args:
			if a.begins_with("--ship="):
				which = a.trim_prefix("--ship=")    # dev: which of your ships (own2)
		Router.go("aboard", {"afar": which})
		if open_sheet != "":
			await get_tree().process_frame
			Router.current.open_sheet(open_sheet)
		return
	if start == "aboard" and Game.location().kind != "ship":
		_board_any_ship()
	if "--underway" in args and Game.location().kind == "ship":
		var lv := Game.location()
		var vt := World.voyage_times(lv.ship, int(lv.voyage))
		Game.advance_time(int(vt.depart) + (int(vt.arrive) - int(vt.depart)) / 3 - Game.now())
	if "--next-sighting" in args:
		_skip_to_sighting()
	var params := {}
	if start in ["electrical", "engine", "helm", "cargo"]:
		params = {"context": _dev_dockside(start)}
	if start == "mining":
		params = {"context": {"kind": "face", "station": "mining"}}   # Work the Face
	if start in ["helm", "mining"] and "--field" in args:
		# dev: join a miner out on her field (Helm there hunts ore)
		Game.dev_place("cinder")
		for i in 48:
			var off: Array = Game.station_offers(start).underway.filter(func(o): return o.has("field") and o.ok)
			if not off.is_empty() and Game.join_underway(off[0].ship, int(off[0].voyage), start).ok:
				params = {"context": {"kind": "aboard", "ship": off[0].ship, "station": start}, "teleport": true}
				break
			Game.advance_time(1800)
	if start in ["electrical", "engine", "helm"] and OS.get_cmdline_user_args().has("--join"):
		for o in Game.station_offers(start).underway:
			if o.ok and Game.join_underway(o.ship, int(o.voyage), start).ok:
				params = {"context": {"kind": "aboard", "ship": o.ship, "station": start}, "teleport": true}
				break
	if start in ["electrical", "engine", "helm", "cargo"] and "--aboard" in args:
		# dev: board a ship and walk from the gangway to this station
		_board_any_ship()
		if Game.location().kind == "ship":
			params = {"context": {"kind": "aboard", "ship": Game.location().ship}}
	if start == "":
		if Array(args).any(func(a): return a.begins_with("--venue=")):
			Router.go_home()
		else:
			Router.go_start()
	else:
		Router.go(start, params)
	if sheet != "":
		await get_tree().process_frame
		StationSheet.open_on(Router.current, sheet)
	if open_sheet != "" and Router.current.has_method("open_sheet"):
		await get_tree().process_frame
		Router.current.open_sheet(open_sheet)
	if band_tap != "" and Router.current.get("band") != null:
		await get_tree().process_frame
		Router.current.band.tap(band_tap)

func _add_dev_bar() -> void:
	var b := PixelButton.new("+1H", "ghost")
	b.name = "DevAdvance"
	b.theme = UiTheme.get_theme()
	b.size = Vector2(24, 13)
	ui.add_child(b)
	var vp := get_viewport_rect().size
	b.position = Vector2(vp.x - 26, vp.y - 15)  # bottom-right, clear of headers
	b.pressed.connect(func(): Game.advance_time(3600))

## Dev helper for --screen=aboard: sign on to the first ship with a berth.
func _board_any_ship() -> void:
	var want := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--board="):
			want = a.trim_prefix("--board=")   # dev: wait for this ship's berth
	for i in 1000 if want != "" else 200:
		for p in Game.postings(Game.location().port):
			if p.kind == "berth" and (want == "" or p.ship == want) and Game.sign_berth(p.ship, int(p.voyage)).ok:
				return
		Game.advance_time(60)

## Dev helper for --screen=electrical|engine|helm|cargo: wait for a ship at the dock
## with that station.
func _dev_dockside(station: String) -> Dictionary:
	for i in 200:
		for id in World.ships_at_port(Game.location().get("port", "brassmoor"), Game.now()):
			if World.has_work(id, station):
				return {"kind": "dockside", "ship": id, "station": station}
		Game.advance_time(60)
	return {"kind": "dockside", "ship": "molly", "station": station}

## Dev (--next-sighting): move the clock to just before the next ship passes
## where you are, aboard (NAV) or at a port's windows.
func _skip_to_sighting() -> void:
	var aboard: bool = Game.location().kind == "ship"
	for i in 6000:
		var loc := Game.location()
		if aboard and loc.kind != "ship":
			_board_any_ship()   # she arrived without passing anyone: take another berth
			loc = Game.location()
		var t := Game.now()
		var seen := World.sightings_aboard(loc.ship, t) if loc.kind == "ship" else World.sightings_port(loc.get("port", "brassmoor"), t)
		for s in seen:
			var start := float(s.mid) - float(s.secs) / 2.0
			if start > t and start <= t + 6.0:
				return
		Game.advance_time(4)

