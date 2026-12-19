class_name MissionsSheet
extends Sheet
## A port's mission board, from the Docks (docs/missions/README.md; Tim, 17
## Dec 2026). Courier missions for now: a sealed packet for another port,
## carried in your own ship, one at a time. Pick one and TAKE IT; then set
## her course there (SET COURSE marks the packet's port). The sender pays
## her fuel and parts there and a fee, which is all she makes on it: well
## under what trading clears, on purpose.

## The ship this sheet is about (docs/fleet: every order names its ship);
## "" for the one you're aboard, else your first.
var ship := ""
var board: RowsBoard
var _take: PixelButton
## Which of your ships carries it, when two lie here (docs/fleet).
var _carrier: PixelButton
var _here := []
var _note: Label
var pick := ""
var _ms: Array = []
var _why := ""

func _init(p := "") -> void:
	title = "MISSION BOARD"
	pick = p

func build_body(a: Rect2) -> void:
	var port := String(Game.location().get("port", ""))
	if ship == "":
		ship = Game.ship_in_port(port)
	_here = Game.ships_in_port(port)
	var two := _here.size() > 1
	board = RowsBoard.new(World.port_name(port).to_upper())
	board.position = a.position
	board.size = Vector2(a.size.x, a.size.y - 17 - 4 - 40 - (19 if two else 0))
	board.scrolls = true
	board.row_tapped.connect(func(id):
		pick = id
		_why = ""
		tick())
	add_child(board)
	var y := a.position.y + board.size.y + 4
	if two:
		_carrier = PixelButton.new("", "ghost")
		_carrier.position = Vector2(a.position.x, y)
		_carrier.size = Vector2(a.size.x, 15)
		_carrier.pressed.connect(func():
			ship = _here[(_here.find(ship) + 1) % _here.size()]
			_why = ""
			tick())
		add_child(_carrier)
		y += 19
	_take = PixelButton.new("TAKE IT", "primary")
	_take.position = Vector2(a.position.x, y)
	_take.size = Vector2(a.size.x, 17)
	_take.pressed.connect(_do_take)
	add_child(_take)
	_note = text("", Vector2(a.position.x + 2, y + 20), a.size.x - 4, Pal.HAZE)
	tick()
	for arg in OS.get_cmdline_user_args():
		if arg in ["--mission-pick", "--mission-take"] and not _ms.is_empty():
			pick = _ms[0].id    # dev: the newest picked (and taken)
			tick()
			if arg == "--mission-take":
				_do_take()

func tick() -> void:
	if board == null:
		return
	_ms = Game.missions_here("", ship)
	if _carrier:
		_carrier.text = "CARRY ON THE %s · SWAP" % String(World.SHIPS[ship].name).to_upper()
	var rows := []
	var held := Game.packet(ship)
	if not held.is_empty():
		rows.append({"head": "HER PACKET"})
		rows.append({"title": "Courier to %s" % World.port_name(held.to), "right": "+%s" % Fmt.cr(int(held.fee)),
			"line": ("due in %s" % _hours(int(held.left))) if int(held.left) > 0 else "late", "colour": Pal.GOLD})
	rows.append({"head": "COURIER"})
	var sel := {}
	for m in _ms:
		if m.id == pick:
			sel = m
		rows.append({"title": World.port_name(m.to), "lamp": true, "id": m.id, "colour": Pal.GOLD if m.id == pick else Pal.BONE,
			"right": "+%s" % Fmt.cr(int(m.fee)),
			"line": "%s%s · %s on the board" % ["" if int(m.legs) == 1 else "%d legs, " % int(m.legs), _hours(int(m.secs)),
				_hours(int(m.expires) - Game.now())]})
	if _ms.is_empty():
		rows.append({"text": "Nothing posted just now.", "colour": Pal.HAZE})
	for d in Game.missions_done(ship).slice(0, 3):
		if rows.filter(func(r): return r.get("head", "") == "LATELY").is_empty():
			rows.append({"head": "LATELY"})
		rows.append({"title": ("Late: %s" if d.late else "Delivered to %s") % World.port_name(d.to),
			"right": "nothing" if d.late else "+%s" % Fmt.cr(int(d.pay)), "right_colour": Pal.HAZE if d.late else Pal.GREEN,
			"line": "%s ago" % _hours(Game.now() - int(d.t))})
	board.set_rows(rows)
	_take.disabled = sel.is_empty() or str(sel.why) != ""
	if _why != "":
		_note.text = _why
	elif sel.is_empty():
		_note.text = "A packet pays its fee. Sail light (no cargo of your own) and her fuel and parts there are paid too. Pick one."
	else:
		var est: Dictionary = sel.est
		_note.text = "%sFor %s, within %s: %s. Sailing light, her fuel and parts there too (about %s, robots alone)." % [
			"" if str(sel.why) == "" else str(sel.why) + " ", World.port_name(sel.to), _hours(int(sel.allow)), Fmt.cr(int(sel.fee)), Fmt.cr(int(est.costs))]

func _do_take() -> void:
	var r := Game.take_mission(pick, ship)
	if r.ok:
		_why = "Taken. Set her course for %s on SHIP." % World.port_name(r.mission.to)
		pick = ""
	else:
		_why = r.why
	tick()

## A span to the minute at most: 4h 05m, 35m.
static func _hours(secs: int) -> String:
	secs = maxi(0, secs)
	return "%dh %02dm" % [secs / 3600, secs % 3600 / 60] if secs >= 3600 else "%dm" % maxi(1, secs / 60)
