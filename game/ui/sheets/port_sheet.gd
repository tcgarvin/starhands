class_name PortSheet
extends Sheet
## A port tapped on the chart: what it is, what's at its dock and coming in,
## and what you can do about it. Today that's TELEPORT THERE for
## Game.TELEPORT_FARE (Tim, 15 Dec), from another port's dock; you land at
## its Docks. Aboard a ship, or already there, there's no teleport.
##
## With your ship lying in port under your orders, SET COURSE HERE too (Tim,
## 17 Dec 2026: multi-leg courses): the shortest chain of lanes there,
## plotted on the chart behind, its legs and time, and she casts off for it.
##
## A mining field tapped (Tim, 17 Dec 2026): what it is, who's mining there,
## where its ore sells, and SET HER COURSE HERE if your ship can mine. No
## teleport: nobody lives on a field.

## The ship this sheet is about (docs/fleet: every order names its ship);
## "" from a chart about no ship (the Docks'): then every ship of yours that
## could sail here now gets her own SEND <her> HERE.
var ship := ""
var port := ""
var sailed := false      # her course was set from here
var _go: PixelButton
var _note: Label
var _set: PixelButton
var _k := {}
## [[ship, her course here]] for each ship of yours that could sail here now.
var _ks := []
var _why := ""

func _init(p := "", ship_ := "") -> void:
	port = p
	ship = ship_
	panel = true
	panel_h = 114
	close_text = "NOT NOW"
	_k = course()
	if not _k.is_empty():
		panel_h += 40
	if World.is_field(port):
		panel_h -= 20 if _k.is_empty() else 37

## Her course here, if you could set it now: Game.courses(ship)'s entry, or {}.
## From a chart about no ship, the first of yours that could.
func course() -> Dictionary:
	if not _k.is_empty():
		return _k
	_ks = []
	for id in ([ship] if ship != "" else Game.my_ships()):
		var k := course_of(id)
		if not k.is_empty():
			_ks.append([id, k])
	if ship == "" and _ks.size() == 1:
		ship = _ks[0][0]    # only one could go: the sheet is about her
	return _ks[0][1] if not _ks.is_empty() else {}

func course_of(id: String) -> Dictionary:
	var c := Game.command(id)
	if c.is_empty() or c.state != "port" or c.route or c.at == port:
		return {}
	for k in Game.courses(id):
		if k.to == port:
			return k
	return {}

func build_body(a: Rect2) -> void:
	title = World.port_name(port).to_upper()
	var y := a.position.y
	var field := World.is_field(port)
	var rest := str((World.FIELDS if field else World.PORTS)[port].blurb)
	for i in 3:   # the blurb, wrapped to three lines at most
		var two := CommsSheet._split(rest, int(a.size.x) - 4)
		var l := text(two[0], Vector2(a.position.x + 2, y + i * 9), a.size.x - 4, Pal.MIST)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		rest = two[1]
		if rest == "":
			break
	y += 29
	var t := Game.now()
	var docked := World.ships_at_port(port, t)
	var bound := []
	for id in World.SHIPS:
		var s := World.ship_at(id, t)
		if s.state == "transit" and s.to == port:
			bound.append([s.arrive - t, id])
	bound.sort()
	var b := RowsBoard.new()
	b.position = Vector2(a.position.x, y)
	b.size = Vector2(a.size.x, 28)
	var next := ("Next in: %s, %s" % [World.SHIPS[bound[0][1]].name, Fmt.dur(int(bound[0][0]))]) if not bound.is_empty() else "Nothing bound here now."
	if field:
		var wants := World.PORTS.keys().filter(func(p): return Economy._consumes(p, "ore")).map(func(p): return World.port_name(p))
		b.set_rows([
			{"title": "Mining here: %d ship%s" % [docked.size(), "" if docked.size() == 1 else "s"],
				"line": "Ore wanted at %s" % ", ".join(wants), "colour": Pal.PALE},
		])
	else:
		b.set_rows([
			{"title": "At the dock: %d ship%s" % [docked.size(), "" if docked.size() == 1 else "s"], "line": next, "colour": Pal.PALE},
		])
	add_child(b)
	y += 31
	if not _k.is_empty():
		var l := "%s, %s" % ["one lane" if int(_k.legs) == 1 else "%d legs, passing %s" % [int(_k.legs), ", ".join(Array(_k.via).map(func(p): return World.port_name(p)))], Fmt.dur(int(_k.secs))]
		if bool(_k.get("field", false)):
			l = "%s; robots fill %d crates in %s" % [Fmt.dur(int(_k.secs)), int(_k.room), Fmt.dur(int(_k.fill))]
		text(l, Vector2(a.position.x + 2, y), a.size.x - 4, Pal.GOLD)
		if _ks.size() > 1:
			# two of yours could go (docs/fleet: from the Docks chart, pick the ship)
			var half := floorf((a.size.x - 3) / 2)
			for i in 2:
				var id: String = _ks[i][0]
				var b2 := PixelButton.new("SEND %s" % String(World.SHIPS[id].name).to_upper(), "primary")
				b2.position = Vector2(a.position.x + i * (half + 3), y + 20)
				b2.size = Vector2(half if i == 0 else a.size.x - half - 3, 17)
				b2.pressed.connect(func(): _course(id))
				add_child(b2)
		else:
			var two := Game.my_ships().size() > 1
			_set = PixelButton.new("SEND %s HERE" % String(World.SHIPS[ship].name).to_upper() if two else "SET HER COURSE HERE", "primary")
			_set.position = Vector2(a.position.x, y + 20)
			_set.size = Vector2(a.size.x, 17)
			_set.pressed.connect(func(): _course(ship))
			add_child(_set)
		y += 40
	if field:
		var c := Game.command(ship)
		var why := ""
		if not c.is_empty() and not c.miner:
			why = "A Cob can mine here. The %s can't." % World.SHIPS[c.id].name
		elif _k.is_empty():
			why = "Ships that can mine set their course here."
		_note = text(why, Vector2(a.position.x + 2, y), a.size.x - 4, Pal.HAZE)
		return
	_go = PixelButton.new("TELEPORT THERE · %d CR" % Game.TELEPORT_FARE, "plain" if not _k.is_empty() else "primary")
	_go.position = Vector2(a.position.x, y)
	_go.size = Vector2(a.size.x, 17)
	_go.pressed.connect(_teleport)
	add_child(_go)
	_note = text("", Vector2(a.position.x + 2, y + 19), a.size.x - 4, Pal.HAZE)
	_update()

func tick() -> void:
	_update()

## Why you can't teleport, if you can't; else what it costs you.
func _update() -> void:
	if _go == null:
		if _why != "" and _note != null:
			_note.text = _why
		return
	var why := Game.teleport_why(port)
	_go.disabled = why != ""
	_note.text = why if why != "" else "Lands you at its Docks."
	if _why != "":
		_note.text = _why

func _teleport() -> void:
	if _go.disabled:
		return
	var r := Game.teleport_to(port)
	if r.ok:
		Router.go("port", {"venue": "ships"})
	else:
		_why = r.why
		_update()

func _course(id: String) -> void:
	var r := Game.cast_off(port, [], id)
	if r.ok:
		sailed = true
		close_sheet()
	else:
		_why = r.why
		_update()
