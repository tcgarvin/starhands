class_name IdleSheet
extends Sheet
## Idle mode (Tim, 16 Dec: setting it up and its taking effect are two
## things, and the captain should say what he sees). On top, what her robot
## captain has decided, or would; then every lane as he sees it, tap one for
## the sums; then how long you may be away before he takes over, and a button
## to hand her over (or take her back) now.
##
## A ship that can mine (Tim, 17 Dec 2026: mining in idle play): her mining
## runs come first, one a field with the port he'd sell the ore at, and he
## goes mining while one pays; on a field, the ports he could take it to.

const AFTER := [0, 3600, 4 * 3600, 12 * 3600, 86400]
const WORDS := ["OFF", "1 H", "4 H", "12 H", "1 DAY"]

## The ship this sheet is about (docs/fleet: every order names its ship);
## "" for the one you're aboard, else your first.
var ship := ""
var to := ""
var board: RowsBoard
var _say: Label
var _note: Label
var _when: Label
var _go: PixelButton
var _add: PixelButton
var _btn: Array[PixelButton] = []
var _work: Array[PixelButton] = []   # MINE, TRADE (a ship that can mine)
var _seen := 0

func _init() -> void:
	title = "STANDING ORDERS"
	close_text = "BACK"

static func span(secs: int) -> String:
	if secs >= 86400:
		return "a day"
	return "an hour" if secs == 3600 else "%d hours" % (secs / 3600)

func build_body(a: Rect2) -> void:
	var p := Game.idle_plan(ship)
	if p.is_empty():
		return
	var y := a.position.y
	var x := a.position.x
	if p.get("miner", false):
		# what he's to do (Tim, 19 Dec: "you're a miner, go mine")
		var ww := floorf((a.size.x - 2) / 2.0)
		for i in 2:
			var kind: String = ["mine", "trade"][i]
			var b := PixelButton.new(["MINE", "TRADE"][i], "plain")
			b.position = Vector2(x + i * (ww + 2), y)
			b.size = Vector2(ww, 15)
			b.pressed.connect(func():
				Game.set_work(kind, ship)
				to = ""
				_show())
			add_child(b)
			_work.append(b)
		y += 18
	_say = text("", Vector2(x + 2, y), a.size.x - 4, Pal.CREAM)
	y += 45
	board = RowsBoard.new("LANES FROM %s" % World.port_name(p.at).to_upper())
	board.position = Vector2(x, y)
	var most := 4 if p.get("miner", false) else 5
	board.size = Vector2(a.size.x, 19 + most * 20)
	board.scrolls = true
	board.clip_contents = true
	board.row_tapped.connect(func(id):
		to = "" if to == id else id
		_show())
	add_child(board)
	y += board.size.y + 3
	_note = text("", Vector2(x + 2, y), a.size.x - 4, Pal.HAZE)
	y += 45
	text("Takes over once you've been away", Vector2(x + 2, y), a.size.x - 4, Pal.MIST)
	y += 12
	var w := floorf((a.size.x - 8) / AFTER.size())
	for i in AFTER.size():
		var b := PixelButton.new(WORDS[i], "plain")
		b.position = Vector2(x + i * (w + 2), y)
		b.size = Vector2(w, 17)
		b.pressed.connect(func():
			Game.set_idle_after(AFTER[i], ship)
			_show())
		add_child(b)
		_btn.append(b)
	y += 20
	_when = text("", Vector2(x + 2, y), a.size.x - 4, Pal.HAZE)
	y += 24
	_go = PixelButton.new("", "primary")
	_go.position = Vector2(x, y)
	_go.size = Vector2(a.size.x, 17)
	_go.pressed.connect(func():
		if Game.command(ship).route:
			Game.take_command(ship)
		else:
			Game.start_route("", ship)
		_show())
	add_child(_go)
	y += 20
	_add = PixelButton.new("ADD FUNDS TO HER PURSE", "plain")
	_add.position = Vector2(x, y)
	_add.size = Vector2(a.size.x, 17)
	_add.pressed.connect(func(): Sheet.open_on(self, PurseSheet.new(true, true, ship)).closed.connect(_show))
	add_child(_add)
	_show()

## Once a second is plenty: he weighs up every lane each time.
func tick() -> void:
	if Time.get_ticks_msec() - _seen > 1000:
		_show()

static func _signed(n: float) -> String:
	return ("+" if roundi(n) >= 0 else "") + Fmt.cr(roundi(n))

## "ore, parts", or "nothing".
static func _goods(load: Dictionary) -> String:
	var l := load.keys().map(func(g): return Economy.good_name(g).to_lower())
	return "nothing" if l.is_empty() else " and ".join(l)

static func _cargo(l: Dictionary) -> String:
	if l.out.is_empty() and l.back.is_empty():
		return "No cargo worth buying"
	var s := "%s out, %s back" % [_goods(l.out), _goods(l.back)]
	return s.left(1).to_upper() + s.substr(1)

func _verdict(p: Dictionary) -> String:
	var plan := ""
	var run := {}
	for l in p.lanes:
		if l.to == p.pick and l.get("dig", false):
			run = l
	if not run.is_empty():
		plan = "take her ore to %s" % World.port_name(run.sell) if p.get("field", false) \
			else "mine at %s and sell at %s" % [World.port_name(run.field), World.port_name(run.sell)]
	elif p.pick != "":
		plan = "make for %s" % World.port_name(p.pick)
		for l in p.lanes:
			if l.to == p.pick and l.net < 0.0:
				plan = "No run pays from %s" % World.port_name(p.at)
				if not p.move.is_empty():
					plan += ", so on to %s, where one clears %s" % [World.port_name(p.move.at), _signed(p.move.net)]
				plan += "."
	var why := "Her purse can't cover the fuel and parts for any lane." if p.broke else "No lane pays its fuel and parts today."
	if String(p.get("work", "")) == "mine":
		why = "Her purse can't cover a mining run." if p.broke else "No mining run pays today."
	if not p.more.is_empty():
		why = "No lane pays on what's in her purse. With %s there, %s would clear %s." % [Fmt.cr(p.more.purse), World.port_name(p.more.to), _signed(p.more.net)]
	var moving := plan.begins_with("No run")
	if p.on:
		match p.state:
			"loading":
				return "Her robot captain is loading for %s. %s" % [World.port_name(p.pick), plan if moving else "It's a run that pays."]
			"port":
				if p.get("field", false):
					return "Her robot captain has her mining at %s. Then he'll %s." % [World.port_name(p.at), plan if plan != "" else "bring her in"]
			"sea":
				return "Her robot captain has her, bound for %s. %s" % [World.port_name(p.at),
					plan if moving else "From there he'd %s." % plan if plan != "" else "He'd wait there. " + why]
		return "He's waiting. %s He looks again in %s." % [why, Fmt.dur(maxi(0, int(p.looks)))]
	return "You have command. %s" % (plan if moving else "From %s he'd %s." % [World.port_name(p.at), plan] if plan != "" else "He'd wait here. " + why)

func _show() -> void:
	_seen = Time.get_ticks_msec()
	var p := Game.idle_plan(ship)
	if p.is_empty() or board == null:
		return
	var digs: bool = p.lanes.any(func(l): return l.get("dig", false))
	board.title = ("RUNS FROM %s" if digs else "LANES FROM %s") % World.port_name(p.at).to_upper()
	_say.text = _verdict(p)
	var rows := []
	var pick := {}
	for l in p.lanes:
		if l.to == to:
			pick = l
		if l.get("dig", false):
			rows.append({"title": ("Sell at " if p.get("field", false) else "Mine ") + World.port_name(l.to), "id": l.to, "lamp": true,
				"colour": Pal.GOLD if l.to == p.pick else Pal.BONE,
				"right": _signed(l.lnet) if l.can else "can't sail", "right_colour": Pal.GREEN if l.can and l.lnet >= 0.0 else Pal.RED,
				"line": ("%d ore, about %s an hour" % [int(l.crates), _signed(l.rate)] if p.get("field", false)
					else "%d ore to %s, %s an hour" % [int(l.crates), World.port_name(l.sell), _signed(l.rate)]) if l.can
					else "Needs %s to set out" % Fmt.cr(ceili(l.keep))})
			continue
		rows.append({"title": World.port_name(l.to), "id": l.to, "lamp": true, "colour": Pal.GOLD if l.to == p.pick else Pal.BONE,
			"right": _signed(l.net) if l.can else "can't sail", "right_colour": Pal.GREEN if l.can and l.net >= 0.0 else Pal.RED,
			"line": _cargo(l) if l.can else "Needs %s to set out" % Fmt.cr(ceili(l.keep))})
	board.set_rows(rows)
	if pick.is_empty():
		_note.text = "Round trips at today's prices, with %s in her purse." % Fmt.cr(p.purse)
	elif pick.get("dig", false):
		_note.text = "%s%s, %s: %d ore sells for %s there, fuel and parts %s. After that, each run clears %s, about %s an hour." % [
			"" if p.get("field", false) else "Mine %s, then " % World.port_name(pick.field), World.port_name(pick.sell), Fmt.dur(roundi(pick.secs)),
			int(pick.crates), Fmt.cr(roundi(pick.sale)), Fmt.cr(roundi(pick.cost)), _signed(pick.lnet), _signed(pick.rate)]
	elif not pick.can:
		_note.text = "%s: fuel and parts for the crossing come to %s, with a little kept spare." % [World.port_name(to), Fmt.cr(ceili(pick.keep))]
	else:
		_note.text = "%s and back, %s: sells for %s, cargo costs %s, fuel and parts %s." % [World.port_name(to), Fmt.dur(roundi(pick.secs)),
			Fmt.cr(roundi(pick.sale)), Fmt.cr(roundi(pick.goods)), Fmt.cr(roundi(pick.cost))]
	for i in _btn.size():
		_btn[i].variant = "primary" if AFTER[i] == int(p.after) else "plain"
	for i in _work.size():
		_work[i].variant = "primary" if ["mine", "trade"][i] == String(p.get("work", "")) else "plain"
	var sells := " He sells what's in her hold first." if p.cargo and not p.on else ""
	if p.on:
		_when.text = "He has her until you take command."
	elif int(p.after) == 0:
		_when.text = "She stays yours however long you're away."
	else:
		_when.text = "He takes her %s after you leave.%s" % [span(p.after), sells]
	_add.disabled = Game.credits() <= 0
	_go.text = "TAKE COMMAND" if p.on else "START NOW"
	_go.variant = "plain" if p.on else "primary"
