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

var to := ""
var board: RowsBoard
var _go: PixelButton
var _chart: PixelButton
var _note: Label
var _ks: Array = []
var _ks_at := -1000000

func _init(pick := "") -> void:
	title = "SET COURSE"
	close_text = "BACK"
	to = pick

func build_body(a: Rect2) -> void:
	var c := Game.command()
	if c.is_empty():
		return
	var n: int = _courses().size()
	var y := a.position.y
	board = RowsBoard.new("FROM %s" % World.port_name(c.at).to_upper())
	board.position = Vector2(a.position.x, y)
	board.size = Vector2(a.size.x, minf(29 + n * 20, a.size.y - 17 - 4 - 48))
	board.scrolls = true
	board.row_tapped.connect(func(id):
		to = id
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
	_note = text("", Vector2(a.position.x + 2, y + 20), a.size.x - 4, Pal.HAZE)
	tick()

## Game.courses(), worked out afresh every few seconds (it prices every port).
func _courses() -> Array:
	var t := Time.get_ticks_msec()
	if t - _ks_at > 4000:
		_ks = Game.courses()
		_ks_at = t
	return _ks

func _short(c: Dictionary, k: Dictionary) -> String:
	for g in ["fuel", "parts"]:
		if float(c[g]) < minf(float(k[g]), Economy.LOCKER) and float(c[g]) <= Economy.LOCKER - 1:
			return g
	return ""

func tick() -> void:
	var c := Game.command()
	if c.is_empty() or board == null:
		return
	var rows := []
	var pick := {}
	rows.append({"text": "Aboard: %.1f fuel, %.1f parts" % [c.fuel, c.parts], "colour": Pal.HAZE})
	for k in _courses():
		if k.to == to:
			pick = k
		var row := {"title": World.port_name(k.to), "lamp": true, "id": k.to, "colour": Pal.GOLD if k.to == to else Pal.BONE}
		var n: int = k.sale
		if not c.cargo.is_empty():
			row.right = ("+" if n >= 0 else "") + Fmt.cr(n)
			row.right_colour = Pal.GREEN if n >= 0 else Pal.RED
		var legs := "" if int(k.legs) == 1 else "%d legs, " % int(k.legs)
		row.line = "%s%s" % [legs, Fmt.dur(k.secs)]
		if String(k.on_to) != "":
			row.line += ", then %s %s%d" % [World.port_name(k.on_to), "+" if int(k.on_net) >= 0 else "", int(k.on_net)]
		rows.append(row)
	board.set_rows(rows)
	_go.text = "CAST OFF" if to == "" else "CAST OFF FOR %s" % World.port_name(to).to_upper()
	_go.disabled = to == "" or c.state != "port" or c.route
	_chart.disabled = to == ""
	_note.text = "Pick a port. Past the next one, she passes the ports between without docking."
	if pick.is_empty():
		return
	var sells := "Her hold's empty." if c.cargo.is_empty() else "Her cargo clears %s%s there." % ["+" if int(pick.sale) >= 0 else "", Fmt.cr(int(pick.sale))]
	var course := "" if int(pick.legs) == 1 else "By %s, %s. " % [", ".join(Array(pick.via).map(func(p): return World.port_name(p))), Fmt.dur(int(pick.secs))]
	_note.text = "%s%s Takes %.1f fuel, %.1f parts (%s).%s" % [course, sells, pick.fuel, pick.parts, Fmt.cr(int(pick.upkeep)),
		" %d crates to move first." % int(c.crates) if int(c.crates) > 0 else ""]
	if _short(c, pick) != "":
		_note.text = "%sShe's short of %s for that. Buy it on SHIP, under TRADE AND SUPPLIES." % [course, _short(c, pick)]
	elif bool(pick.lean):
		_note.text = "%sMore than her lockers hold: about %s more, bought on the way, and her purse has %s. ADD FUNDS first." % [course, Fmt.cr(int(pick.extra)), Fmt.cr(int(c.purse))]
	elif int(pick.extra) > 0:
		_note.text += " Her lockers won't hold it all: about %s more comes out of her purse on the way." % Fmt.cr(int(pick.extra))

func _show_chart() -> void:
	if to == "":
		return
	var c := Game.command()
	var s := ChartSheet.new(c.id)
	s.plan = World.shortest_path(c.at, to)
	Sheet.open_on(self, s)

func _order() -> void:
	var r := Game.cast_off(to)
	if r.ok:
		close_sheet()
	else:
		_note.text = r.why
