class_name TradeSheet
extends Sheet
## Your ship's market (Tim, 16 Dec: buy supplies, and cargo for arbitrage,
## from the ship). Tap a good, then buy or sell by the crate; fuel and parts
## for her own lockers are below. At sea it shows the port she's bound for,
## to plan by; with a robot captain, the prices only.

## The ship this sheet is about (docs/fleet: every order names its ship);
## "" for the one you're aboard, else your first.
var ship := ""
var pick := ""
var market: RowsBoard
var stores: RowsBoard
var _btn: Array[PixelButton] = []
var _sup: Array[PixelButton] = []
var _note: Label
var _add: PixelButton

func _init() -> void:
	title = "TRADE AND SUPPLIES"
	close_text = "BACK"

func build_body(a: Rect2) -> void:
	if Game.command(ship).is_empty():
		return
	var y := a.position.y
	market = RowsBoard.new("MARKET")
	market.position = Vector2(a.position.x, y)
	market.size = Vector2(a.size.x, 29 + Economy.goods().size() * 11)
	market.row_tapped.connect(func(id):
		pick = id
		_note.text = ""
		_note.add_theme_color_override("font_color", Pal.MIST)
		tick())
	add_child(market)
	y += market.size.y + 3
	var w4 := floorf((a.size.x - 6) / 4.0)
	for i in 4:
		var b := PixelButton.new(["BUY 1", "BUY MAX", "SELL 1", "SELL ALL"][i], "primary" if i < 2 else "plain")
		b.position = Vector2(a.position.x + i * (w4 + 2), y)
		b.size = Vector2(w4, 17)
		b.pressed.connect(_deal.bind(i))
		add_child(b)
		_btn.append(b)
	y += 20
	_note = text("", Vector2(a.position.x + 2, y), a.size.x - 4, Pal.CREAM)
	y += 31
	stores = RowsBoard.new("SUPPLIES, FROM HER PURSE")
	stores.position = Vector2(a.position.x, y)
	stores.size = Vector2(a.size.x, 42)
	add_child(stores)
	y += 45
	var w2 := floorf((a.size.x - 2) / 2.0)
	for i in 2:
		var b := PixelButton.new(["BUY FUEL", "BUY PARTS"][i], "plain")
		b.position = Vector2(a.position.x + i * (w2 + 2), y)
		b.size = Vector2(w2, 17)
		b.pressed.connect(_supply.bind(["fuel", "parts"][i]))
		add_child(b)
		_sup.append(b)
	y += 20
	_add = PixelButton.new("ADD FUNDS TO HER PURSE", "plain")
	_add.position = Vector2(a.position.x, y)
	_add.size = Vector2(a.size.x, 17)
	_add.pressed.connect(func():
		Sheet.open_on(self, PurseSheet.new(true, true, ship)).closed.connect(func():
			_note.text = ""
			tick()))
	add_child(_add)
	tick()

func tick() -> void:
	if market == null:
		return
	var c := Game.command(ship)
	var field := World.is_field(c.at)
	var open: bool = c.state == "port" and not c.route and not (field and c.state != "sea")
	market.title = ("%s MARKET" if c.state != "sea" else "AHEAD: %s") % World.port_name(c.at).to_upper()
	if field:
		market.title = "%s PRICES" % World.port_name(World.field_port(c.at)).to_upper()
	var rows := [{"text": "Hold %d/%d · buy/sell" % [int(c.hold) - int(c.room), int(c.hold)], "colour": Pal.HAZE}]
	var price := {}
	for m in Game.market(ship):
		price[m.good] = m
		# one row a good: what's aboard in the middle; tap it for what each port pays
		var mid := ""
		if int(m.qty) > 0:
			mid = "%d aboard @%d" % [int(m.qty), roundi(float(m.paid) / int(m.qty))]
		rows.append({"title": m.name, "right": "%d/%d" % [int(m.buy), int(m.sell)], "mid": mid, "lamp": true, "id": m.good,
			"colour": Pal.GOLD if m.good == pick else Pal.BONE,
			"right_colour": Pal.GREEN if int(m.best) > int(m.buy) else Pal.MIST})
	market.set_rows(rows)
	var has: int = int(price[pick].qty) if pick != "" else 0
	for i in 4:
		_btn[i].disabled = not open or pick == "" or (i < 2 and int(price[pick].buy) > int(c.purse)) or (int(c.room) <= 0 if i < 2 else has <= 0)
	stores.set_rows([
		{"title": "Her purse", "right": Fmt.cr(int(c.purse)), "right_colour": Pal.GOLD if int(c.purse) > 0 else Pal.RED},
		{"title": "Lockers", "right": "%.1f fuel, %.1f parts of %d" % [c.fuel, c.parts, int(c.locker)], "right_colour": Pal.MIST}])
	for i in 2:
		var g: String = ["fuel", "parts"][i]
		_sup[i].text = "+1 %s · %d CR" % [g.to_upper(), int(price[g].buy)]
		_sup[i].disabled = not open or float(c[g]) > float(c.locker) - 1.0 or int(price[g].buy) > int(c.purse)
	_add.disabled = Game.credits() <= 0
	if _note.text == "" or not open:
		if field and c.state != "sea":
			_note.text = "No market out on a field. Prices are %s's." % World.port_name(World.field_port(c.at))
		elif c.state == "sea":
			_note.text = "You can trade when she docks."
		elif c.route:
			_note.text = "Her robot captain's trading. Take command on the CONN first."
		elif c.state == "loading":
			_note.text = "She's casting off. Stay in port on the CONN to trade."
		elif pick != "":
			_note.text = "Her purse can't buy a crate of that. Add funds below." if open and int(price[pick].buy) > int(c.purse) and has == 0 else "Pays today: " + ", ".join(price[pick].ports.map(func(p): return "%s %d" % [World.port_name(p[0]), int(p[1])]))
		else:
			_note.text = ""

func _deal(i: int) -> void:
	var r := Game.buy_cargo(pick, 1 if i == 0 else 999, ship) if i < 2 else Game.sell_cargo(pick, 1 if i == 2 else 999, ship)
	if not r.ok:
		_note.text = r.why
	elif i < 2:
		_note.text = "Bought %d %s for %s." % [int(r.qty), Economy.good_name(pick).to_lower(), Fmt.cr(int(r.total))]
	else:
		_note.text = "Sold %d %s for %s, %s%s on what they cost." % [int(r.qty), Economy.good_name(pick).to_lower(), Fmt.cr(int(r.total)), "+" if int(r.made) >= 0 else "", Fmt.cr(int(r.made))]
	tick()

func _supply(g: String) -> void:
	var r := Game.buy_supplies(g, ship)
	_note.text = "One %s stowed, %s." % [g.trim_suffix("s"), Fmt.cr(int(r.total))] if r.ok else String(r.why)
	tick()
