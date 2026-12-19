class_name CourseSheet
extends Sheet
## Her captain's chart table: every port she could sail for, nearest first,
## and CAST OFF for the one you pick, with what her cargo clears there and
## the best run on from it (an outward crossing often loses and the one home
## pays, so a captain looks two ports ahead). Idle mode has its own screen
## (IdleSheet).
##
## Multi-leg courses (Tim, 17 Dec 2026: "we need multi-leg jumps"): a port
## past the next one is reached by the shortest chain of lanes, and she
## passes the ports between without docking, the way an express does. CHART
## shows the course plotted in gold before you commit, and the note warns
## when her lockers or her purse won't cover the whole of it.
##
## Stops (a plan, or route): on a course past the next port, a chip for each
## port she'd pass. Lit, she docks there so you can trade, and her plan
## (Game.plan(ship)) waits: open SET COURSE again there and it's picked for you.
##
## A ship that can mine sees the mining fields too (Tim, 17 Dec 2026): how
## many crates of ore she'd fill there and how long her robots take. On a
## field, every port prices the ore she's cut so far.

## The ship this sheet is about (docs/fleet: every order names its ship);
## "" for the one you're aboard, else your first.
var ship := ""
var to := ""
var board: RowsBoard
var _go: PixelButton
var _chart: PixelButton
var _note: Label
var _ks: Array = []
var _ks_at := -1000000
var stops: Array = []          # ports on the way she's to dock at
var _chips: Array = []         # [port, PixelButton]
var _chip_y := 0.0
var _a := Rect2()

func _init(pick := "") -> void:
	title = "SET COURSE"
	close_text = "BACK"
	to = pick
	var plan := Game.plan(ship)
	var c := Game.command(ship)
	if to == "" and not plan.is_empty() and not c.is_empty() and c.state == "port" and not c.route:
		to = plan[-1]    # carry on with her plan
		stops = plan.slice(0, -1)

func build_body(a: Rect2) -> void:
	var c := Game.command(ship)
	if c.is_empty():
		return
	var n: int = _courses().size()
	var y := a.position.y
	board = RowsBoard.new("FROM %s" % World.port_name(c.at).to_upper())
	board.position = Vector2(a.position.x, y)
	board.size = Vector2(a.size.x, minf(29 + n * 20, a.size.y - 17 - 4 - 16 - 48))
	board.scrolls = true
	board.row_tapped.connect(func(id):
		if id != to:
			stops = []
		to = id
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--course-stop="):
				stops.append(arg.trim_prefix("--course-stop="))    # dev: a stop lit
		_make_chips()
		tick()
		if "--course-chart" in OS.get_cmdline_user_args():
			_show_chart.call_deferred())    # dev: the pick plotted on the chart
	add_child(board)
	y += board.size.y + 4
	_chart = PixelButton.new("CHART", "plain")
	_chart.position = Vector2(a.position.x, y)
	_chart.size = Vector2(38, 17)
	_chart.pressed.connect(_show_chart)
	add_child(_chart)
	_go = PixelButton.new("", "primary")
	_go.position = Vector2(a.position.x + 41, y)
	_go.size = Vector2(a.size.x - 41, 17)
	_go.pressed.connect(_order)
	add_child(_go)
	_chip_y = y + 20
	_a = a
	_note = text("", Vector2(a.position.x + 2, y + 20), a.size.x - 4, Pal.HAZE)
	_make_chips()
	tick()

## A chip for each port the picked course passes: tap to stop there.
func _make_chips() -> void:
	for ch in _chips:
		ch[1].queue_free()
	_chips = []
	var k := _pick()
	var via: Array = k.get("via", [])
	if via.is_empty() or _note == null:
		if _note != null:
			_note.position.y = _chip_y
		return
	var w := floorf((_a.size.x - 2.0 * (via.size() - 1)) / via.size())
	for i in via.size():
		var p: String = via[i]
		var b := PixelButton.new(_chip_name(p, w), "plain")
		b.position = Vector2(_a.position.x + i * (w + 2), _chip_y)
		b.size = Vector2(w, 13)
		b.pressed.connect(func():
			if p in stops:
				stops.erase(p)
			else:
				stops.append(p)
			tick())
		add_child(b)
		_chips.append([p, b])
	_note.position.y = _chip_y + 16

## A port's name that fits a chip: whole, or its first word.
static func _chip_name(p: String, w: float) -> String:
	var n := World.port_name(p).to_upper()
	var f := PixelFont.get_font()
	if f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x > w - 4:
		n = n.get_slice(" ", 0)
	while n.length() > 3 and f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x > w - 4:
		n = n.left(n.length() - 1)
	return n

func _pick() -> Dictionary:
	for k in _courses():
		if k.to == to:
			return k
	return {}

## Game.courses(ship), worked out afresh every few seconds (it prices every port).
func _courses() -> Array:
	var t := Time.get_ticks_msec()
	if t - _ks_at > 4000:
		_ks = Game.courses(ship)
		_ks_at = t
	return _ks

func _short(c: Dictionary, k: Dictionary) -> String:
	for g in ["fuel", "parts"]:
		if float(c[g]) < minf(float(k[g]), Economy.LOCKER) and float(c[g]) <= Economy.LOCKER - 1:
			return g
	return ""

func tick() -> void:
	var c := Game.command(ship)
	if c.is_empty() or board == null:
		return
	var rows := []
	var pick := {}
	rows.append({"text": "Aboard: %.1f fuel, %.1f parts" % [c.fuel, c.parts], "colour": Pal.HAZE})
	var pk := Game.packet(ship)
	if not pk.is_empty():
		rows.append({"text": "Her packet: for %s, due in %s" % [World.port_name(pk.to), Fmt.dur(maxi(0, int(pk.left)))], "colour": Pal.GOLD})
	var plan := Game.plan(ship)
	if not plan.is_empty():
		rows.append({"text": "Her plan: on to " + ", ".join(plan.map(func(p): return World.port_name(p))), "colour": Pal.GOLD})
	for k in _courses():
		if k.to == to:
			pick = k
		var row := {"title": World.port_name(k.to), "lamp": true, "id": k.to, "colour": Pal.GOLD if k.to == to else Pal.BONE}
		var n: int = k.sale
		if bool(k.get("field", false)):
			row.right = "MINE"
			row.right_colour = Pal.BLUSH
			row.line = "%s; fills %d crates in %s" % [Fmt.dur(k.secs), int(k.room), Fmt.dur(int(k.fill))]
			rows.append(row)
			continue
		if not c.cargo.is_empty() or int(c.ore) > 0:
			row.right = ("+" if n >= 0 else "") + Fmt.cr(n)
			row.right_colour = Pal.GREEN if n >= 0 else Pal.RED
		var legs := "" if int(k.legs) == 1 else "%d legs, " % int(k.legs)
		row.line = "%s%s" % [legs, Fmt.dur(k.secs)]
		if not pk.is_empty() and k.to == pk.to:
			row.line += ", packet +%d" % int(pk.fee)
		if String(k.on_to) != "":
			row.line += ", then %s %s%d" % [World.port_name(k.on_to), "+" if int(k.on_net) >= 0 else "", int(k.on_net)]
		rows.append(row)
	board.set_rows(rows)
	for ch in _chips:
		ch[1].variant = "primary" if ch[0] in stops else "plain"
	var first := to
	for p in pick.get("via", []):
		if p in stops:
			first = p
			break
	_go.text = "CAST OFF" if to == "" else "CAST OFF FOR %s" % World.port_name(first).to_upper()
	_go.disabled = to == "" or c.state != "port" or c.route
	_chart.disabled = to == ""
	_note.text = "Pick a port. Past the next one, she passes the ports between without docking."
	if pick.is_empty():
		return
	if bool(pick.get("field", false)):
		_note.text = "She fills %d crates of ore at %s: %s with robots alone, sooner with hands at Mining. Takes %.1f fuel, %.1f parts to get there." % [
			int(pick.room), World.port_name(to), Fmt.dur(int(pick.fill)), pick.fuel, pick.parts]
		if int(pick.room) <= 0:
			_note.text = "Her hold's full. Sell first."
		return
	if first != to:
		var on := Array(pick.via).filter(func(p): return p in stops) + [to]
		on.pop_front()
		_note.text = "She docks at %s for you to trade, then on to %s when you cast off again. Takes %.1f fuel, %.1f parts to there." % [
			World.port_name(first), ", ".join(on.map(func(p): return World.port_name(p))), _leg(c, first).fuel, _leg(c, first).parts]
		if _short(c, _leg(c, first)) != "":
			_note.text = "She's short of %s even for %s. Buy it on SHIP, under TRADE AND SUPPLIES." % [_short(c, _leg(c, first)), World.port_name(first)]
		return
	var sells := "Her hold's empty." if c.cargo.is_empty() and int(c.ore) <= 0 else "Her cargo clears %s%s there." % ["+" if int(pick.sale) >= 0 else "", Fmt.cr(int(pick.sale))]
	var course := "" if int(pick.legs) == 1 else "By %s, %s. " % [", ".join(Array(pick.via).map(func(p): return World.port_name(p))), Fmt.dur(int(pick.secs))]
	_note.text = "%s%s Takes %.1f fuel, %.1f parts (%s).%s" % [course, sells, pick.fuel, pick.parts, Fmt.cr(int(pick.upkeep)),
		" %d crates to move first." % int(c.crates) if int(c.crates) > 0 else ""]
	if _short(c, pick) != "":
		_note.text = "%sShe's short of %s for that. Buy it on SHIP, under TRADE AND SUPPLIES." % [course, _short(c, pick)]
	elif bool(pick.lean):
		_note.text = "%sMore than her lockers hold: about %s more, bought on the way, and her purse has %s. ADD FUNDS first." % [course, Fmt.cr(int(pick.extra)), Fmt.cr(int(c.purse))]
	elif int(pick.extra) > 0:
		_note.text += " Her lockers won't hold it all: about %s more comes out of her purse on the way." % Fmt.cr(int(pick.extra))

## The course to a port, from _courses() (a first stop's own leg).
func _leg(_c: Dictionary, p: String) -> Dictionary:
	for k in _courses():
		if k.to == p:
			return k
	return {"fuel": 0.0, "parts": 0.0}

func _show_chart() -> void:
	if to == "":
		return
	var c := Game.command(ship)
	var s := ChartSheet.new(c.id)
	s.plan = World.shortest_path(c.at, to)
	s.stops = stops.duplicate()
	Sheet.open_on(self, s)

func _order() -> void:
	var r := Game.cast_off(to, stops, ship)
	if r.ok:
		close_sheet()
	else:
		_note.text = r.why
