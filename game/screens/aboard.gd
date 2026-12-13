extends Screen
## Aboard a ship: where it's bound, the crew in their slots, your station,
## and the ship's log. The berth wage is paid when the ship arrives.

var status: Label
var prog: PixelBar
var crew_box: VBoxContainer
var log_box: VBoxContainer
var ashore: PixelButton
var work: PixelButton
var rested_label: Label
var _ship := ""
var _voyage := 0
var _refresh_t := 0.0

func build() -> void:
	var loc := Game.location()
	_ship = loc.ship
	_voyage = int(loc.voyage)
	var sh: Dictionary = World.SHIPS[_ship]
	var vt := World.voyage_times(_ship, _voyage)
	var v := column(4, 4)

	var head := PixelPanel.new("", true)
	var top := HBoxContainer.new()
	var nm := label(sh.name, Pal.GOLD)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.autowrap_mode = TextServer.AUTOWRAP_OFF
	top.add_child(nm)
	var hull := label(sh.hull, Pal.HAZE)
	hull.autowrap_mode = TextServer.AUTOWRAP_OFF
	top.add_child(hull)
	head.add_child(top)
	head.add_child(label("%s TO %s. BERTH WAGE %d CR ON ARRIVAL." % [World.port_name(vt.from), World.port_name(vt.to), roundi(float(sh.wage) * sh.leg / 60.0)], Pal.MIST))
	status = label("", Pal.PALE)
	head.add_child(status)
	prog = PixelBar.new(Pal.ORANGE, Pal.CREAM)
	head.add_child(prog)
	v.add_child(head)

	var crew := PixelPanel.new("CREW")
	crew_box = VBoxContainer.new()
	crew_box.add_theme_constant_override("separation", 1)
	crew.add_child(crew_box)
	v.add_child(crew)

	work = PixelButton.new("WORK ELECTRICAL", "primary")
	work.custom_minimum_size = Vector2(0, 17)
	work.pressed.connect(func(): Router.go("electrical", {"context": {"kind": "aboard", "ship": _ship}}))
	v.add_child(work)
	rested_label = label("", Pal.HAZE)
	rested_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(rested_label)

	var lg := PixelPanel.new("SHIP'S LOG")
	log_box = VBoxContainer.new()
	log_box.add_theme_constant_override("separation", 2)
	lg.add_child(log_box)
	v.add_child(lg)
	v.add_child(spacer())
	ashore = PixelButton.new("STEP ASHORE", "ghost")
	ashore.pressed.connect(func():
		if Game.leave_berth().ok:
			Router.go_home())
	v.add_child(ashore)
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
	var vt := World.voyage_times(_ship, _voyage)
	if t < vt.depart:
		status.text = "DOCKED AT %s. CASTS OFF IN %s." % [World.port_name(vt.from), Fmt.dur(vt.depart - t)]
		prog.value = 0.0
		ashore.visible = true
	else:
		status.text = "UNDERWAY. %s TO %s." % [Fmt.dur(vt.arrive - t), World.port_name(vt.to)]
		prog.value = float(t - vt.depart) / (vt.arrive - vt.depart)
		ashore.visible = false
	rested_label.text = "YOU'RE %s." % Fmt.rested_word(Game.rested())
	for ch in crew_box.get_children():
		ch.queue_free()
	for c in Game.crew_for(_ship, _voyage):
		var row := HBoxContainer.new()
		var st := label(World.STATIONS[c.station].name, Pal.MIST)
		st.custom_minimum_size = Vector2(52, 0)
		st.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(st)
		var who: String = "YOU" if c.you else (c.who if c.who != "" else "OPEN")
		var wl := label(who, Pal.GOLD if c.you else (Pal.PALE if c.who != "" else Pal.STEEL))
		wl.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(wl)
		crew_box.add_child(row)
	for ch in log_box.get_children():
		ch.queue_free()
	var entries := Game.ship_log(_ship, _voyage)
	for e in entries.slice(maxi(0, entries.size() - 5)):
		log_box.add_child(label(e.text, Pal.PALE))
