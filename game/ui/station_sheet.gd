class_name StationSheet
extends Control
## A duty station up close: what the work is, your grade, and places you can
## do it right now. Nobody waits to play: at port there are dockside shifts
## on the ships at the dock, and anywhere there are ships underway with the
## berth open; you teleport aboard and start straight away.
## Tap outside the panel, or CLOSE, to dismiss.

signal closed

var station := "electrical"
var board: DeparturesBoard
var _shade: ImageTexture

## Aboard, a station she has a seat for skips the sheet: you take the seat
## and start the puzzle at once (Tim, 14 Dec: no option to jump ship).
static func open_on(parent: Control, st: String) -> StationSheet:
	var loc := Game.location()
	var cargo_idle: bool = loc.kind == "ship" and World.STATIONS[st].get("docked_only", false) \
		and Game.cargo_left(loc.ship, int(loc.voyage)) <= 0
	if loc.kind == "ship" and (World.STATIONS[st].get("docked_only", false) or World.STATIONS[st].get("field_only", false)) and st in World.SHIPS[loc.ship].slots and not cargo_idle:
		# Cargo: worked from your berth while her manifest has crates; else
		# the sheet says why (no restowing aboard, Tim 15 Dec)
		Router.go_station(st, {"kind": "aboard", "ship": loc.ship})
		return null
	elif loc.kind == "ship" and World.STATIONS[st].open and st in World.SHIPS[loc.ship].slots:
		if Game.take_seat(st).ok:
			Router.go_station(st, {"kind": "aboard", "ship": loc.ship})
			return null
	var s := StationSheet.new()
	s.station = st
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(s)
	return s

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var vp := get_viewport_rect().size
	# the scene behind, screened by a 50% soot dither (stays on palette)
	var img := Image.create_empty(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.set_pixel(0, 0, Pal.VOID)
	img.set_pixel(1, 1, Pal.VOID)
	_shade = ImageTexture.create_from_image(img)
	board = DeparturesBoard.new()
	board.title = World.STATIONS[station].name.to_upper()
	board.position = Vector2(4, 0)
	board.size = Vector2(vp.x - 8, 0)
	add_child(board)
	_fill(vp)
	board.reset_size()
	var h := board.get_combined_minimum_size().y
	board.size = Vector2(vp.x - 8, h)
	board.position = Vector2(4, vp.y - h - maxi(4, Safe.insets(self).bottom))

func _fill(vp: Vector2) -> void:
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 4)
	var ic := TextureRect.new()
	ic.texture = StationArt.icon(station)
	ic.custom_minimum_size = Vector2(24, 24)
	head.add_child(ic)
	var blurb := Label.new()
	blurb.text = World.STATION_INFO[station].blurb
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	blurb.custom_minimum_size = Vector2(vp.x - 50, 0)
	blurb.add_theme_color_override("font_color", Pal.MIST)
	head.add_child(blurb)
	board.add_child(head)
	var sname: String = World.STATIONS[station].name
	if not World.STATIONS[station].open:
		board.note = "No ship needs a hand here yet." if Game.location().kind != "ship" else "Robots work this seat until it opens to hands."
		_close_button()
		return
	var offers := Game.station_offers(station)
	_section("Your grade: %d.  You're %s." % [offers.grade, Fmt.rested_word(Game.rested())], Pal.CELADON)
	var room := 5 if vp.y >= 360 else 4
	var loc := Game.location()
	var t := Game.now()
	if World.STATIONS[station].get("field_only", false):
		_fill_field(offers, room)
		return
	if loc.kind == "ship" and World.STATIONS[station].get("docked_only", false):
		# her Cargo seat waits for crates to move (Tim, 15 Dec: no restowing aboard)
		board.note = Game.cargo_idle_why(loc.ship, int(loc.voyage)) if station in World.SHIPS[loc.ship].slots \
			else "The %s has no %s seat." % [World.SHIPS[loc.ship].name, sname]
		_close_button()
		return
	if loc.kind == "ship":
		var w := World.ship_at(loc.ship, t)
		var sh: Dictionary = World.SHIPS[loc.ship]
		_section("RIGHT HERE", Pal.GOLD)
		var where := ("In space %s more" % Fmt.dur(w.arrive - t)) if w.state == "transit" else "At the dock"
		if Game.berth_station() == station:
			var c := Card.new(sh.name, ["Your berth: %s" % sname, where],
				"%d CR" % _here_pay(offers.grade, ShipInfo.pay_rate(loc.ship, station)), Pal.BONE)
			c.pressed.connect(func(): Router.go_station(station, {"kind": "aboard", "ship": loc.ship}))
			board.add_child(c)
			room -= 1
		elif station in sh.slots:
			var c := Card.new(sh.name, ["Take her %s seat from the robot" % sname, where],
				"%d CR" % _here_pay(offers.grade, ShipInfo.pay_rate(loc.ship, station)), Pal.BONE)
			c.pressed.connect(func():
				if Game.take_seat(station).ok:
					Router.go_station(station, {"kind": "aboard", "ship": loc.ship}))
			board.add_child(c)
			room -= 1
		else:
			board.note = "The %s has no %s seat." % [sh.name, sname]
		# aboard, the work is here: no berths on other ships to jump to
		_close_button()
		return
	if loc.kind == "port" and World.STATIONS[station].get("docked_only", false):
		# the port's sheds always have stacks to restow (Tim, 14 Dec: every
		# puzzle is always playable), below any ship that needs loading
		_section("AT THE DOCK", Pal.GOLD)
		for d in offers.dockside.slice(0, mini(2, room - 2)):
			var c := Card.new(World.SHIPS[d.ship].name, ["Dockside shift, %s" % sname,
				"%d crates to move · sails in %s" % [World.turnaround(d.ship, int(d.voyage), t).left, Fmt.dur(d.left)]],
				"%d CR" % d.pay, Pal.BONE)
			c.pressed.connect(func(): Router.go_station(station, {"kind": "dockside", "ship": d.ship}))
			board.add_child(c)
			room -= 1
		var shed := Card.new("%s sheds" % World.port_name(loc.port), ["Restow the stacks, any time",
			"No ship to load · nominal pay"], "%d CR" % _here_pay(offers.grade, Game.RESTOW_RATE), Pal.BONE)
		shed.pressed.connect(func(): Router.go_station(station, {"kind": "warehouse", "port": loc.port}))
		board.add_child(shed)
		board.note = "Crates moved for a ship get her away sooner."
		_close_button()
		return
	elif not offers.dockside.is_empty():
		_section("AT THE DOCK", Pal.GOLD)
		for d in offers.dockside.slice(0, mini(2, room - 1)):
			var c := Card.new(World.SHIPS[d.ship].name, ["Dockside shift, %s" % sname, "Sails in %s" % Fmt.dur(d.left)], "%d CR" % d.pay, Pal.BONE)
			c.pressed.connect(func(): Router.go_station(station, {"kind": "dockside", "ship": d.ship}))
			board.add_child(c)
			room -= 1
	_section("SHIPS UNDERWAY", Pal.GOLD)
	var up: Array = offers.underway
	# the ones you can take first, then the ones to aim for
	var ok := up.filter(func(o): return o.ok)
	var later := up.filter(func(o): return not o.ok)
	var shown := ok.slice(0, room) + later.slice(0, maxi(0, mini(1, room - ok.size())))
	if shown.is_empty():
		board.note = "No open berths in flight right now."
	for o in shown:
		var sh: Dictionary = World.SHIPS[o.ship]
		var lines := ["Open berth: %s" % sname, "%s in space. Grade %d" % [Fmt.dur(o.left), o.grade]]
		if o.has("field"):
			# a miner on her field: the Helm multiplies her mining
			lines = ["Hunting ore at %s" % World.port_name(o.field),
				"Mining x%.1f · home in %s" % [float(o.mult), Fmt.dur(o.left)]]
		var c := Card.new(sh.name, lines, "%d CR" % o.pay, Pal.BONE)
		c.dim = not o.ok
		c.pressed.connect(_join.bind(o))
		board.add_child(c)
	if board.note == "":
		board.note = "Shift pay shown. Berth wage on top."
	_close_button()

## Mining: miners out on a field with ore to cut (you teleport aboard and
## ride home with her), then always the Face (Tim, 14 Dec: every puzzle is
## always playable).
func _fill_field(offers: Dictionary, room: int) -> void:
	var sname: String = World.STATIONS[station].name
	_section("OUT ON THE FIELD", Pal.GOLD)
	var up: Array = offers.underway
	var ok := up.filter(func(o): return o.ok)
	var later := up.filter(func(o): return not o.ok)
	var shown := ok.slice(0, room - 2) + later.slice(0, maxi(0, mini(1, room - 2 - ok.size())))
	for o in shown:
		var sh: Dictionary = World.SHIPS[o.ship]
		var c := Card.new(sh.name, ["%s at %s" % [sname, World.port_name(o.field)],
			"%d scoops to cut · home in %s" % [int(o.scoops), Fmt.dur(o.left)]], "%d CR" % o.pay, Pal.BONE)
		c.dim = not o.ok
		c.pressed.connect(_join.bind(o))
		board.add_child(c)
	var f := Card.new("The Face, Cinder Cut", ["Cut sample rock, any time, from anywhere",
		"No miner to fill · nominal pay"], "%d CR" % _here_pay(offers.grade, Game.RESTOW_RATE), Pal.BONE)
	f.pressed.connect(func(): Router.go_station(station, {"kind": "face"}))
	board.add_child(f)
	board.note = "Ore cut for a miner brings her home sooner." if not shown.is_empty() else "No miner is out on the field right now."
	_close_button()

func _here_pay(g: int, rate: float) -> int:
	return roundi(ShiftRules.value(g, 1.0, true, rate) * ShiftRules.BASE_SHARE)

func _section(text: String, c: Color) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", c)
	l.custom_minimum_size = Vector2(0, 12)
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	board.add_child(l)

func _close_button() -> void:
	var b := PixelButton.new("CLOSE", "ghost")
	b.custom_minimum_size = Vector2(0, 15)
	b.pressed.connect(close)
	board.add_child(b)

func _join(o: Dictionary) -> void:
	if not o.ok:
		board.note = "She wants grade %d %s." % [o.grade, World.STATIONS[station].name]
		board.queue_redraw()
		return
	var r := Game.join_underway(o.ship, int(o.voyage), station)
	if r.ok:
		Router.go_station(station, {"kind": "aboard", "ship": o.ship}, true)
	else:
		board.note = r.why
		board.queue_redraw()

func close() -> void:
	closed.emit()
	queue_free()

func _draw() -> void:
	draw_texture_rect(_shade, Rect2(Vector2.ZERO, size), true)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if not Rect2(board.position, board.size).has_point(e.position):
			close()
		accept_event()
