class_name ShipPapers
extends CounterBoard
## SHIP's counter (Tim, 14 Dec): her name plate with her model, her papers
## (owner, captain, home port, seats), what's in her hold this voyage and
## her bonuses. All of it real (Tim: nothing mocked here, no flags for
## now): the hold is the voyage's freight (Economy), the bonuses change pay
## (ShipInfo.pay_rate). Data: ShipInfo. Your own ship shows her purse and
## her last crossings instead of her papers and bonuses, ADD and TAKE move
## money between your pocket and her purse (PurseSheet), and her hold has what you've bought for her, her
## fuel and parts, and the way to the market (TradeSheet).

signal trade
signal money(adding: bool)

const PLATE := 28
const RUNS := 4

var _take: PixelButton
var _add: PixelButton
var _trade: PixelButton

func _init() -> void:
	_take = PixelButton.new("TAKE", "primary")
	_take.visible = false
	_take.pressed.connect(func(): money.emit(false))
	add_child(_take)
	_add = PixelButton.new("ADD", "plain")
	_add.visible = false
	_add.pressed.connect(func(): money.emit(true))
	add_child(_add)
	_trade = PixelButton.new("TRADE AND SUPPLIES", "primary")
	_trade.visible = false
	_trade.pressed.connect(func(): trade.emit())
	add_child(_trade)

func refresh() -> void:
	if ship != "":
		custom_minimum_size = Vector2(0, _height())
		_take.visible = Game.is_mine(ship)
		if _take.visible:
			_take.disabled = int(Game.books(ship).purse) <= 0
			_take.position = Vector2(size.x - 40, PLATE + 5)
			_take.size = Vector2(36, 15)
			_add.position = Vector2(size.x - 78, PLATE + 5)
			_add.size = Vector2(36, 15)
			_add.disabled = Game.credits() <= 0
			_trade.position = Vector2(0, _height() - 17)
			_trade.size = Vector2(size.x, 17)
		_trade.visible = _take.visible
		_add.visible = _take.visible
	queue_redraw()

## What's in her hold: the voyage's freight, or while she's unloading, what
## the last voyage brought in.
func _freight() -> Array:
	if Game.is_mine(ship) and World.held(ship):
		var c: Dictionary = Game.command().cargo
		if not c.is_empty() or Game.command().state == "port":    # else what a robot captain last loaded
			return c.keys().map(func(g): return {"good": g, "qty": int(c[g].qty)})
	var v := voyage
	if String(World.turnaround(ship, voyage, Game.now()).phase) == "unload":
		v -= 1
	var by := {}
	var order := []
	for c in Game.cargo(ship, v):
		if not by.has(c.good):
			by[c.good] = 0
			order.append(c.good)
		by[c.good] += int(c.qty)
	var out := []
	for g in order:
		out.append({"good": g, "qty": by[g]})
	return out

func _hold_rows() -> int:
	return 1 + maxi(1, _freight().size()) + (2 if Game.is_mine(ship) else 0)

func _height() -> int:
	if Game.is_mine(ship):
		return PLATE + 2 + _purse_h() + 2 + (TITLE + 2 + LINE * _hold_rows() + 3) + 2 + 17
	var n_pk: int = ShipInfo.bonuses(ship).size()
	return PLATE + 2 + (TITLE + 2 + LINE * 4 + 3) + 2 + (TITLE + 2 + LINE * _hold_rows() + 3) + 2 + (TITLE + 2 + LINE * n_pk + 3)

func _draw() -> void:
	if ship == "":
		return
	var w := size.x
	var sh: Dictionary = World.SHIPS[ship]
	var md := ShipInfo.model(ship)
	var own := ShipInfo.owner(ship)
	# name plate: brass edge, the name, her model
	draw_rect(Rect2(0, 0, w, PLATE), Pal.VOID)
	draw_rect(Rect2(1, 1, w - 2, PLATE - 2), Pal.BRASS)
	draw_rect(Rect2(1, 1, w - 2, 1), Pal.CREAM)
	draw_rect(Rect2(1, PLATE - 2, w - 2, 1), Pal.RUST)
	draw_rect(Rect2(3, 3, w - 6, PLATE - 6), Pal.SOOT)
	draw_string(HeadingFont.get_font(), Vector2(6, 5 + HeadingFont.ASCENT), String(sh.name).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.GOLD)
	_text("%s · %s" % [ShipInfo.model_name(ship), md.role], 6, 17, Pal.MIST)
	var y := float(PLATE + 2)

	if Game.is_mine(ship):
		_purse(y)
		_hold(y + _purse_h() + 2)
		return

	# her papers
	var top := y
	var h := TITLE + 2 + LINE * 4 + 3
	y = _well(top, h, "PAPERS")
	var crew := Game.crew_for(ship, voyage)
	var hands := 0
	for c in crew:
		if not c.robot:
			hands += 1
	var rows := [
		["Owner", own.name, Pal.CREAM],
		["Captain", "%s, robot" % ShipInfo.captain(ship), Pal.MIST],
		["Home", ShipInfo.home(ship), Pal.MIST],
		["Seats", "%d: %d hand%s, %d robot%s" % [crew.size(), hands, "" if hands == 1 else "s", crew.size() - hands, "" if crew.size() - hands == 1 else "s"], Pal.MIST],
	]
	for r in rows:
		_text(r[0], 5, y, Pal.HAZE)
		_text(r[1], 44, y, r[2], w - 48)
		y += LINE
	y = _hold(top + h + 2)

	# bonuses: her owner's pay rate and her model's, both live
	var pk := ShipInfo.bonuses(ship)
	top = y
	h = TITLE + 2 + LINE * pk.size() + 3
	y = _well(top, h, "BONUSES")
	for p in pk:
		var c := Pal.RED if p.bad else Pal.GOLD
		_stamp([".#.", "###", ".#."], 5, int(y) + 2, c)
		_text(p.text, 11, y, Pal.CREAM, w - 14)
		y += LINE

func _purse_h() -> int:
	return TITLE + 2 + LINE * (2 + RUNS) + 5

## Her purse, and what her last crossings made.
func _purse(top: float) -> void:
	var w := size.x
	var b := Game.books(ship)
	var y := _well(top, _purse_h(), "PURSE")
	_text(Fmt.cr(int(b.purse)), 5, y, Pal.GOLD if int(b.purse) > 0 else Pal.RED)
	y += LINE
	if Game.command().broke:
		_text("Too little to sail on", 5, y, Pal.RED, w - 86)
	else:
		_text("%d crossing%s so far" % [int(b.trips), "" if int(b.trips) == 1 else "s"], 5, y, Pal.HAZE, w - 86)
	y += LINE + 2
	var log: Array = b.log.slice(-RUNS)
	log.reverse()
	for e in log:
		_text(("%d %s at %s" % [int(e.qty), String(e.sale), World.port_name(e.to)]) if e.has("sale") \
			else "%s to %s" % [World.port_name(e.from), World.port_name(e.to)], 5, y, Pal.MIST, w - 50)
		_text_r(("+" if int(e.net) >= 0 else "") + Fmt.cr(int(e.net)), w - 5, y, Pal.GREEN if int(e.net) >= 0 else Pal.RED)
		y += LINE
	if log.is_empty():
		_text("Nothing sold yet.", 5, y, Pal.HAZE, w - 10)

## Her hold: this voyage's freight (Economy contracts). Returns the next y.
func _hold(top: float) -> float:
	var w := size.x
	var y := top
	var ta := World.turnaround(ship, voyage, Game.now())
	var fr := _freight()
	var cap := Economy.hold(ship)
	var used := 0
	for f in fr:
		used += int(f.qty)
	var h := TITLE + 2 + LINE * _hold_rows() + 3
	var vt := World.voyage_times(ship, voyage)
	var sub := "bound for %s" % World.port_name(vt.to)
	var mine := Game.is_mine(ship)
	if mine and World.held(ship) and World.waiting(ship, voyage, Game.now()):
		sub = "%d crates to move" % int(ta.left) if int(ta.left) > 0 else "in port"
	elif String(ta.phase) in ["unload", "load"]:
		sub = "%s · %d crates to go" % ["unloading" if ta.phase == "unload" else "loading", int(ta.left)]
	y = _well(top, h, "HOLD", sub)
	if World.is_miner(ship):
		# her hold is ore she cuts herself (docs/mining/README.md)
		var mn := World.mining(ship, voyage, Game.now())
		var ore := 0.0
		var line := "Empty: bound for %s" % World.port_name(vt.to)
		if String(mn.phase) == "mining":
			ore = float(int(mn.total) - int(mn.left)) / World.SCOOPS_PER_CRATE
			line = "Mining at %s" % World.port_name(vt.from)
		elif String(mn.phase) == "away":
			ore = float(World.SHIPS[ship].hold)
			line = "Bound home with ore"
		elif String(ta.phase) == "unload":
			line = "Landing her ore"
		_text("Ore", 5, y, Pal.MIST)
		_bar(62, y + 2, 10, ore / maxf(1.0, float(World.SHIPS[ship].hold)), Pal.STEEL)
		_text_r("%.1f/%d crates" % [ore, int(World.SHIPS[ship].hold)], w - 5, y, Pal.CREAM)
		y += LINE
		_text(line, 11, y, Pal.HAZE, w - 14)
		y = top + h + 2
	else:
		y = _freight_rows(y, fr, used, cap)
		if mine:
			var c := Game.command()
			for g in ["fuel", "parts"]:
				_text("%s locker" % Economy.good_name(g), 5, y, Pal.MIST)
				_bar(66, y + 2, 9, float(c[g]) / float(c.locker), Pal.STEEL)
				_text_r("%.1f/%d" % [float(c[g]), int(c.locker)], w - 5, y, Pal.CREAM if float(c[g]) >= 1.0 else Pal.RED)
				y += LINE
	return top + h + 2

func _freight_rows(y: float, fr: Array, used: int, cap: int) -> float:
	var w := size.x
	_text("Freight", 5, y, Pal.MIST)
	_bar(62, y + 2, 10, float(used) / maxf(1.0, float(cap)), Pal.STEEL)
	_text_r("%d/%d crates" % [used, cap], w - 5, y, Pal.CREAM)
	y += LINE
	if fr.is_empty():
		_text("Empty" if Game.is_mine(ship) else "Nothing booked this voyage", 11, y, Pal.HAZE, w - 14)
		y += LINE
	for f in fr:
		_text(Economy.good_name(f.good), 11, y, Pal.MIST)
		_text_r("%d" % int(f.qty), w - 5, y, Pal.CREAM)
		y += LINE
	return y
