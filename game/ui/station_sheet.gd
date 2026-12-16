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
	if loc.kind == "ship" and (World.STATIONS[st].get("docked_only", false) or World.STATIONS[st].get("field_only", false)) and World.has_work(loc.ship, st) and not cargo_idle:
		# Cargo: worked from your berth while her manifest has crates; else
		# the sheet says why (no restowing aboard, Tim 15 Dec)
		Router.go_station(st, {"kind": "aboard", "ship": loc.ship})
		return null
	elif loc.kind == "ship" and World.STATIONS[st].open and World.has_work(loc.ship, st):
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
	# no blurb: the briefing book teaches the station (Tim, 16 Dec: save room)
	var grade := Label.new()
	grade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grade.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grade.add_theme_color_override("font_color", Pal.CELADON)
	head.add_child(grade)
	board.add_child(head)
	var sname: String = World.STATIONS[station].name
	if not World.STATIONS[station].open:
		board.note = "No ship needs a hand here yet." if Game.location().kind != "ship" else "Robots work this seat until it opens to hands."
		_close_button()
		return
	var offers := Game.station_offers(station)
	grade.text = "Your grade: %d · %s" % [offers.grade, Fmt.rested_word(Game.rested())]
	var room := 5 if vp.y >= 360 else 4
	var loc := Game.location()
	var t := Game.now()
	if World.STATIONS[station].get("field_only", false):
		_fill_field(offers, room)
		return
	if loc.kind == "ship" and World.STATIONS[station].get("docked_only", false):
		# Cargo waits for crates to move (Tim, 15 Dec: no restowing aboard)
		board.note = Game.cargo_idle_why(loc.ship, int(loc.voyage)) if World.has_work(loc.ship, station) \
			else "The %s has no %s seat." % [World.SHIPS[loc.ship].name, sname]
		_close_button()
		return
	if loc.kind == "ship":
		var sh: Dictionary = World.SHIPS[loc.ship]
		_section("RIGHT HERE", Pal.GOLD)
		if Game.berth_station() == station:
			var c := Card.new(sh.name, ["Your berth"],
				Game.pay_words(loc.ship, Game.shift_quote(loc.ship, station)), Pal.BONE)
			c.pressed.connect(func(): Router.go_station(station, {"kind": "aboard", "ship": loc.ship}))
			board.add_child(c)
			room -= 1
		elif station in sh.slots:
			var c := Card.new(sh.name, ["Take her seat from the robot"],
				Game.pay_words(loc.ship, Game.shift_quote(loc.ship, station)), Pal.BONE)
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
			var c := Card.new(World.SHIPS[d.ship].name, ["%d crates to move" % World.turnaround(d.ship, int(d.voyage), t).left],
				Game.pay_words(d.ship, d.pay), Pal.BONE)
			c.pressed.connect(func(): Router.go_station(station, {"kind": "dockside", "ship": d.ship}))
			board.add_child(c)
			room -= 1
		var shed := Card.new("%s sheds" % World.port_name(loc.port), ["Restow the stacks · nominal pay"], "%d CR" % Game.shift_quote("", station), Pal.BONE)
		shed.pressed.connect(func(): Router.go_station(station, {"kind": "warehouse", "port": loc.port}))
		board.add_child(shed)
		_close_button()
		return
	elif not offers.dockside.is_empty():
		_section("AT THE DOCK", Pal.GOLD)
		for d in offers.dockside.slice(0, mini(2, room - 1)):
			var c := Card.new(World.SHIPS[d.ship].name, ["Dockside shift"], Game.pay_words(d.ship, d.pay), Pal.BONE)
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
		# the grade she needs, not how long she's been out (Tim, 16 Dec)
		var lines := ["Open berth · grade %d" % o.grade]
		if o.has("field"):
			# a miner on her field: the Helm multiplies her mining
			lines = ["Hunting ore at %s · grade %d" % [World.port_name(o.field), o.grade]]
		var c := Card.new(sh.name, lines, Game.pay_words(o.ship, o.pay), Pal.BONE)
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
		var c := Card.new(sh.name, ["At %s · grade %d" % [World.port_name(o.field), int(o.grade)]], Game.pay_words(o.ship, o.pay), Pal.BONE)
		c.dim = not o.ok
		c.pressed.connect(_join.bind(o))
		board.add_child(c)
	var f := Card.new("The Face, Cinder Cut", ["Cut sample rock · nominal pay"], "%d CR" % Game.shift_quote("", station), Pal.BONE)
	f.pressed.connect(func(): Router.go_station(station, {"kind": "face"}))
	board.add_child(f)
	if shown.is_empty():
		board.note = "No miner is out on the field right now."
	_close_button()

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
