class_name PurseSheet
extends Sheet
## Her purse (Tim, 16 Dec): what's in it, money between your pocket and it
## (her purse never goes below zero; her owner adds funds as well as takes,
## in fixed amounts or the lot), her register of every move of her purse,
## newest first and scrollable, and her P/L since the register was last
## reset (trading margin less running costs; your own money in and out is
## in the register but no part of profit: Tim, 17 Dec), so a captain can see how she makes money. RESET starts both again.
## `quick` (Tim: a shortcut to add funds from TRADE AND SUPPLIES) is the
## money part alone, as a panel over the sheet you came from.

const STEPS := [10, 100, 1000]

## The ship this sheet is about (docs/fleet: every order names its ship);
## "" for the one you're aboard, else your first.
var ship := ""
var adding := true
var quick := false
var pl := false            # showing the P/L, not the register
var board: RowsBoard
var list: RowsBoard
var _btn: Array[PixelButton] = []
var _tabs: Array[PixelButton] = []
var _reset: PixelButton
var _arm := 0.0            # seconds left to tap RESET again

func _init(add := true, quick_ := false, ship_ := "") -> void:
	ship = ship_
	adding = add
	quick = quick_
	panel = quick
	panel_h = 116
	title = "HER PURSE"
	close_text = "DONE"

func build_body(a: Rect2) -> void:
	board = RowsBoard.new()
	board.position = a.position
	board.size = Vector2(a.size.x, 30)
	add_child(board)
	var y := a.position.y + 33
	var w := floorf((a.size.x - 6) / 4.0)
	# the way you came in for is lit and on top
	for add in ([true, false] if adding else [false, true]):
		text("Add to her purse" if add else "Take for yourself", Vector2(a.position.x + 2, y), a.size.x, Pal.MIST)
		y += 11
		for i in 4:
			var n: int = STEPS[i] if i < 3 else 1 << 40
			var b := PixelButton.new(Fmt.cr(n).trim_suffix(" CR") if i < 3 else "ALL", "primary" if add == adding else "plain")
			b.position = Vector2(a.position.x + i * (w + 2), y)
			b.size = Vector2(w, 17)
			b.set_meta("add", add)
			b.set_meta("n", n if i < 3 else 1)
			b.pressed.connect(func():
				if add:
					Game.fund_purse(n, ship)
				else:
					Game.take_purse(n, ship)
				tick())
			add_child(b)
			_btn.append(b)
		y += 21
	if quick:
		tick()
		return
	var w2 := floorf((a.size.x - 2) / 2.0)
	for i in 2:
		var b := PixelButton.new(["REGISTER", "PROFIT AND LOSS"][i], "plain")
		b.position = Vector2(a.position.x + i * (w2 + 2), y)
		b.size = Vector2(w2, 17)
		b.pressed.connect(func():
			pl = i == 1
			list.scroll_to(0.0)
			tick())
		add_child(b)
		_tabs.append(b)
	y += 20
	var bottom := a.position.y + a.size.y
	list = RowsBoard.new()
	list.scrolls = true
	list.position = Vector2(a.position.x, y)
	list.size = Vector2(a.size.x, bottom - 20 - y)
	add_child(list)
	_reset = PixelButton.new("RESET REGISTER", "plain")
	_reset.position = Vector2(a.position.x, bottom - 17)
	_reset.size = Vector2(a.size.x, 17)
	_reset.pressed.connect(func():
		if _arm > 0.0:
			Game.reset_register(ship)
			_arm = 0.0
			list.scroll_to(0.0)
		else:
			_arm = 3.0
		tick())
	add_child(_reset)
	tick()

func _process(d: float) -> void:
	super(d)
	if _arm > 0.0:
		_arm -= d
		if _arm <= 0.0:
			tick()

func tick() -> void:
	var id := String(Game.command(ship).get("id", ""))
	if id == "" or board == null:
		return
	var purse := int(Game.books(id).purse)
	board.set_rows([{"title": World.SHIPS[id].name, "right": Fmt.cr(purse), "right_colour": Pal.GOLD if purse > 0 else Pal.RED},
		{"title": "You", "right": Fmt.cr(Game.credits())}])
	for b in _btn:
		b.disabled = (Game.credits() if b.get_meta("add") else purse) < int(b.get_meta("n"))
	if quick:
		return
	for i in 2:
		_tabs[i].variant = "primary" if (i == 1) == pl else "plain"
	_reset.text = "TAP AGAIN TO RESET" if _arm > 0.0 else "RESET REGISTER"
	_reset.variant = "primary" if _arm > 0.0 else "plain"
	list.title = "PROFIT AND LOSS" if pl else "REGISTER, NEWEST FIRST"
	list.set_rows(_statement(id) if pl else _lines(id))

## How long ago, shortly: "now", "12m", "5h", "2d 3h".
static func ago(secs: int) -> String:
	return "now" if secs < 60 else span(secs) + " ago"

static func span(secs: int) -> String:
	if secs < 3600:
		return "%dm" % (secs / 60)
	if secs < 86400:
		return "%dh" % (secs / 3600)
	return "%dd %dh" % [secs / 86400, secs % 86400 / 3600]

static func signed(n: int) -> String:
	return ("+" if n > 0 else "") + Fmt.cr(n)

## A register line in words.
static func words(e: Dictionary) -> String:
	var at := ""    # the port goes on the line under
	var g := str(e.get("g", ""))
	var q := int(e.get("q", 0))
	match str(e.k):
		"sale":
			if g == "":
				return "Freight sold" + at
			if g == "ore" and q == 0:
				return "Ore landed" + at
			return "Sold %d %s%s" % [q, Economy.good_name(g), at]
		"cargo":
			return "Bought %d %s%s" % [q, Economy.good_name(g), at]
		"refund":
			return "Cargo money back"
		"fuel", "parts":
			if q > 0:
				return "%s locker, %d crate%s%s" % [Economy.good_name(str(e.k)), q, "" if q == 1 else "s", at]
			return ("Fuel for the crossing" if e.k == "fuel" else "Parts worn crossing") + at
		"wages":
			return "Hands' pay"
		"teleport":
			return "Teleport aboard"
		"away":
			return "While away (estimate)"
		"mission":
			return "Packet delivered"
		"fund":
			return "You added funds"
		"take":
			return "You took funds"
	return str(e.k)

func _lines(id: String) -> Array:
	var r := Game.register(id)
	var now := Game.now()
	var out := []
	var lines: Array = r.lines.duplicate()
	lines.reverse()
	for e in lines:
		var n := int(e.n)
		var owner := str(e.k) in ["fund", "take"]
		var where := (World.port_name(e.p) + " · ") if str(e.get("p", "")) != "" else ""
		out.append({"title": words(e), "line": "%s · %spurse %s" % [ago(now - int(e.t)), where, Fmt.cr(int(e.bal))],
			"right": signed(n), "right_colour": Pal.CREAM if owner else Pal.GREEN if n > 0 else Pal.RED})
	if lines.is_empty():
		out.append({"text": "Nothing in or out yet.", "colour": Pal.HAZE})
	out.append({"text": "Opened %s with %s" % [ago(now - int(r.since)), Fmt.cr(int(r.start))], "colour": Pal.HAZE})
	return out

func _statement(id: String) -> Array:
	var s := Game.statement(id)
	var row := func(t: String, n: int, always := false):
		return [{"title": t, "right": signed(n), "right_colour": Pal.GREEN if n > 0 else Pal.RED if n < 0 else Pal.HAZE}] \
			if n != 0 or always else []
	var out := [{"text": "Over the last %s" % span(Game.now() - int(s.since)), "colour": Pal.HAZE}]
	out.append({"head": "TRADING"})
	out += row.call("Cargo sales", int(s.sales), true)
	out += row.call("Cost of cargo sold", int(s.cogs), true)
	out += row.call("While away (estimate)", int(s.away))
	out += row.call("Trading margin", int(s.margin), true)
	out.append({"head": "RUNNING COSTS"})
	out += row.call("Fuel", int(s.fuel), true)
	out += row.call("Parts", int(s.parts), true)
	out += row.call("Crew wages", int(s.wages))
	out += row.call("Teleports", int(s.teleport))
	out += row.call("Running costs", int(s.running), true)
	if int(s.other) != 0:
		out.append({"head": "OTHER INCOME"})
		out += row.call("Missions", int(s.missions), true)
	var p := int(s.profit)
	out.append({"head": "RESULT"})
	out.append({"title": "PROFIT" if p >= 0 else "LOSS", "right": signed(p), "right_colour": Pal.GOLD if p > 0 else Pal.RED if p < 0 else Pal.HAZE})
	if float(s.days) >= 0.25:
		out.append({"text": "About %s a day" % signed(roundi(p / float(s.days))), "colour": Pal.MIST})
	return out
