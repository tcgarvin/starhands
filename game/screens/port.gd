extends Screen
## A port: where your hand is standing, the ships at the dock, the job board,
## and your savings against the price of a tug.

var board: VBoxContainer
var savings: PixelBar
var savings_label: Label
var rested_label: Label
var arrivals: Label
var _port := ""
var _refresh_t := 0.0

func build() -> void:
	_port = Game.location().get("port", "brassmoor")
	var info: Dictionary = World.PORTS[_port]
	var v := column(7, 4)

	var head := PixelPanel.new("", true)
	var top := HBoxContainer.new()
	var nm := label(info.name, Pal.GOLD)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.autowrap_mode = TextServer.AUTOWRAP_OFF
	top.add_child(nm)
	var cr := label(Fmt.cr(Game.credits()), Pal.CREAM)
	cr.autowrap_mode = TextServer.AUTOWRAP_OFF
	top.add_child(cr)
	head.add_child(top)
	head.add_child(label(info.blurb, Pal.MIST))
	v.add_child(head)

	v.add_child(_concourse())

	var goal := PixelPanel.new("YOUR OWN TUG")
	savings_label = label("", Pal.PALE)
	goal.add_child(savings_label)
	savings = PixelBar.new(Pal.BRASS, Pal.GOLD)
	goal.add_child(savings)
	rested_label = label("", Pal.HAZE)
	goal.add_child(rested_label)
	v.add_child(goal)

	var jobs := PixelPanel.new("JOB BOARD")
	board = VBoxContainer.new()
	board.add_theme_constant_override("separation", 2)
	jobs.add_child(board)
	arrivals = label("", Pal.HAZE)
	jobs.add_child(arrivals)
	v.add_child(jobs)
	v.add_child(spacer())
	Game.state_changed.connect(_refresh)
	_refresh()

## A strip of the concourse: a window on space, the deck, your hand and a
## couple of other spacers passing through.
func _concourse() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 34)
	c.draw.connect(func():
		var w := int(c.size.x)
		c.draw_rect(Rect2(0, 0, w, 34), Pal.NIGHT)
		# window with the planet
		c.draw_rect(Rect2(6, 4, w - 12, 18), Pal.SLATE)
		c.draw_rect(Rect2(7, 5, w - 14, 16), Pal.VOID)
		for i in 9:
			c.draw_rect(Rect2(12 + i * 17 % (w - 20), 7 + (i * 7) % 12, 1, 1), Pal.MIST if i % 3 == 0 else Pal.STEEL)
		var px := w - 40
		for y in 12:
			var half := int(sqrt(maxf(0.0, 36.0 - pow(y - 11.0, 2.0) / 4.0)) * 2.4)
			c.draw_rect(Rect2(px - half, 9 + y, half * 2, 1), Pal.ORBIT if y > 2 else Pal.BLUE)
		c.draw_rect(Rect2(7, 20, w - 14, 1), Pal.SLATE)
		# deck
		c.draw_rect(Rect2(0, 30, w, 4), Pal.DUSK)
		c.draw_rect(Rect2(0, 30, w, 1), Pal.STEEL)
		for x in range(4, w, 16):
			c.draw_rect(Rect2(x, 32, 2, 1), Pal.SLATE))
	var me := SpriteView.new(Game.profile().get("look", {}), 1)
	me.position = Vector2(30, 18)
	me.size = Vector2(Microsprite.W, Microsprite.H)
	c.add_child(me)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(_port)
	for x in [70, 112, 150]:
		var npc := SpriteView.new(Microsprite.random_look(rng), 1)
		npc.position = Vector2(x, 18)
		npc.size = Vector2(Microsprite.W, Microsprite.H)
		c.add_child(npc)
	return c

func _process(d: float) -> void:
	_refresh_t += d
	if _refresh_t > 1.0:
		_refresh_t = 0.0
		if Game.location().kind != "port" or Game.location().port != _port:
			Router.go_home()
			return
		_refresh()

func _refresh() -> void:
	if not is_inside_tree():
		return
	var c := Game.credits()
	savings_label.text = "Savings: %s of %s" % [Fmt.cr(c), Fmt.cr(World.TUG_PRICE)]
	savings.value = float(c) / World.TUG_PRICE
	rested_label.text = "You're %s." % Fmt.rested_word(Game.rested())
	for ch in board.get_children():
		ch.queue_free()
	var t := Game.now()
	var posts := Game.postings(_port)
	if posts.is_empty():
		board.add_child(label("No ships at the dock right now.", Pal.HAZE))
	for p in posts:
		var sh: Dictionary = World.SHIPS[p.ship]
		var card: Card
		if p.kind == "berth":
			var open := 0
			for cr in p.crew:
				if cr.who == "":
					open += 1
			card = Card.new(sh.name, [
				"Berth to %s" % World.port_name(p.to),
				"%s trip, sails in %s" % [Fmt.dur(p.leg), Fmt.dur(p.depart - t)],
				"%s, %d of %d open" % [World.STATIONS[p.station].name, open, p.crew.size()]],
				"%d CR" % p.pay, Pal.BONE)
			card.pressed.connect(_sign.bind(p))
		else:
			card = Card.new(sh.name, [
				"Dockside shift, Electrical",
				"Sails in %s" % Fmt.dur(p.depart - t)], "%d CR" % p.pay, Pal.PALE)
			card.pressed.connect(_dockside.bind(p))
		board.add_child(card)
	var due := []
	for id in World.SHIPS:
		var w := World.ship_at(id, t)
		if w.state == "transit" and w.to == _port:
			due.append([w.arrive - t, World.SHIPS[id].name])
	due.sort()
	arrivals.text = "" if due.is_empty() else "Next in: %s, %s" % [due[0][1], Fmt.dur(due[0][0])]

func _sign(p: Dictionary) -> void:
	var r := Game.sign_berth(p.ship, int(p.voyage))
	if r.ok:
		Router.go("aboard")
	else:
		arrivals.text = r.why

func _dockside(p: Dictionary) -> void:
	Router.go("electrical", {"context": {"kind": "dockside", "ship": p.ship}})
