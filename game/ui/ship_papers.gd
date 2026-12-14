class_name ShipPapers
extends CounterBoard
## SHIP's counter (Tim, 14 Dec: "whose ship it is, whose flag it's flying,
## supplies, bonuses"): her name plate with the hull class and flag, her
## papers (owner, flag, captain, home port, seats), what's in her stores,
## and the perks of her class. Lists are as long as the ship's: a barge has
## more stores than a skiff. Data: ShipInfo.

const PLATE := 28

func refresh() -> void:
	if ship != "":
		custom_minimum_size = Vector2(0, _height())
	queue_redraw()

func _height() -> int:
	var n_st: int = ShipInfo.hull(ship).stores.size()
	var n_pk: int = ShipInfo.bonuses(ship).size()
	return PLATE + 2 + (TITLE + 2 + LINE * 4 + 3) + 2 + (TITLE + 2 + LINE * n_st + 3) + 2 + (TITLE + 2 + LINE * n_pk + 3)

func _flag(x: float, y: float, cols: Array) -> void:
	draw_rect(Rect2(x, y, 1, 9), Pal.PEWTER)   # the staff
	draw_rect(Rect2(x + 1, y, 8, 3), cols[0])
	draw_rect(Rect2(x + 1, y + 3, 8, 3), cols[1])
	draw_rect(Rect2(x + 1, y + 6, 8, 1), Pal.VOID)

func _draw() -> void:
	if ship == "":
		return
	var w := size.x
	var sh: Dictionary = World.SHIPS[ship]
	var hl := ShipInfo.hull(ship)
	var own := ShipInfo.owner(ship)
	var fl := ShipInfo.flag(ship)
	# name plate: brass edge, the name, her class and registry, her flag
	draw_rect(Rect2(0, 0, w, PLATE), Pal.VOID)
	draw_rect(Rect2(1, 1, w - 2, PLATE - 2), Pal.BRASS)
	draw_rect(Rect2(1, 1, w - 2, 1), Pal.CREAM)
	draw_rect(Rect2(1, PLATE - 2, w - 2, 1), Pal.RUST)
	draw_rect(Rect2(3, 3, w - 6, PLATE - 6), Pal.SOOT)
	draw_string(HeadingFont.get_font(), Vector2(6, 5 + HeadingFont.ASCENT), String(sh.name).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.GOLD)
	_flag(w - 16, 5, fl.colours)
	_text_r(ShipInfo.registry(ship), w - 20, 6, Pal.HAZE)
	_text("%s %s · %s family" % [ShipInfo.SIZE_NAMES[hl.size].capitalize(), hl.name.to_lower(), hl.family], 6, 17, Pal.MIST)
	var y := float(PLATE + 2)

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
		["Flag", fl.name, Pal.CREAM],
		["Captain", "%s, robot" % ShipInfo.captain(ship), Pal.MIST],
		["Seats", "%d: %d hand%s, %d robot%s" % [crew.size(), hands, "" if hands == 1 else "s", crew.size() - hands, "" if crew.size() - hands == 1 else "s"], Pal.MIST],
	]
	for r in rows:
		_text(r[0], 5, y, Pal.HAZE)
		var x := 44.0
		if r[0] == "Flag":
			draw_rect(Rect2(x, y + 1, 5, 2), fl.colours[0])
			draw_rect(Rect2(x, y + 3, 5, 2), fl.colours[1])
			x += 8
		_text(r[1], x, y, r[2], w - x - 4)
		y += LINE
	y = top + h + 2

	# stores: stocked at port, fuel and rations run down in flight
	var prog := World.progress_at(ship, voyage, Game.now())
	var ta := World.turnaround(ship, voyage, Game.now())
	var sup := ShipInfo.supplies(ship, voyage, prog, ta)
	top = y
	h = TITLE + 2 + LINE * sup.size() + 3
	var sub := "home %s" % ShipInfo.home(ship)
	if String(ta.phase) in ["unload", "load"]:
		sub = "%s · %d crates to go" % ["unloading" if ta.phase == "unload" else "loading", int(ta.left)]
	y = _well(top, h, "STORES", sub)
	for s in sup:
		var lv := float(s.have) / maxf(1.0, float(s.cap))
		var col := Pal.TEAL if lv > 0.3 else (Pal.MUSTARD if lv > 0.12 else Pal.RED)
		if ShipInfo.STORES[s.key].burn <= 0.0:
			col = Pal.STEEL
		_text(s.name, 5, y, Pal.MIST)
		_bar(62, y + 2, 10, lv, col)
		_text_r("%d/%d%s" % [s.have, s.cap, s.unit] if s.key != "tow" else ("1 hull" if s.have > 0 else "none"), w - 5, y, Pal.CREAM)
		y += LINE
	y = top + h + 2

	# perks of her class; the pay rate is the one that works today
	var pk := ShipInfo.bonuses(ship)
	top = y
	h = TITLE + 2 + LINE * pk.size() + 3
	y = _well(top, h, "BONUSES")
	for p in pk:
		var c := Pal.RED if p.bad else (Pal.GOLD if p.live else Pal.HAZE)
		_stamp([".#.", "###", ".#."], 5, int(y) + 2, c)
		_text(p.text, 11, y, Pal.CREAM if p.live else Pal.MIST, w - 14)
		y += LINE
