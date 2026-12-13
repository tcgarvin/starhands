extends Screen
## The shift report: what you did, wages and the rested bonus, and your grade.

func build() -> void:
	var r: Dictionary = params.get("result", {})
	var v := column(8, 5)
	v.add_child(spacer())
	var p := PixelPanel.new("SHIFT REPORT", true)
	if not r.get("ok", false):
		p.add_child(label(r.get("why", "SOMETHING WENT WRONG."), Pal.RED))
	else:
		var head := "PANEL RESTORED!" if r.cleared else "PANEL %d%% LIT." % roundi(100 * r.lit)
		p.add_child(label(head, Pal.CREAM if r.cleared else Pal.PALE))
		if r.chain >= 2:
			p.add_child(label("BEST CHAIN: %d IN A ROW." % r.chain, Pal.CYAN))
		p.add_child(_line("WAGES", "%d CR" % r.base, Pal.BONE))
		if r.bonus > 0:
			p.add_child(_line("RESTED BONUS", "%d CR" % r.bonus, Pal.GOLD))
		else:
			p.add_child(_line("RESTED BONUS", "REST A WHILE", Pal.STEEL))
		p.add_child(_line("TOTAL", "%d CR" % (r.base + r.bonus), Pal.CREAM))
		var g := "ELECTRICAL GRADE %d" % r.grade_after
		if r.grade_after > r.grade_before:
			g += ". UP FROM %d!" % r.grade_before
		elif r.grade_after < r.grade_before:
			g += ". EASING BACK FROM %d." % r.grade_before
		p.add_child(label(g, Pal.MIST))
	v.add_child(p)
	var again := PixelButton.new("ANOTHER SHIFT", "primary")
	again.custom_minimum_size = Vector2(0, 15)
	var ctx: Dictionary = r.get("context", {})
	again.pressed.connect(func(): Router.go("electrical", {"context": ctx}))
	again.visible = r.get("ok", false) and _still_possible(ctx)
	v.add_child(again)
	var back := PixelButton.new("BACK")
	back.custom_minimum_size = Vector2(0, 15)
	back.pressed.connect(func(): Router.go_home())
	v.add_child(back)
	v.add_child(spacer())

func _line(a: String, b: String, col: Color) -> Control:
	var row := HBoxContainer.new()
	var l := label(a, Pal.MIST)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var rl := label(b, col)
	rl.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(rl)
	return row

func _still_possible(ctx: Dictionary) -> bool:
	var loc := Game.location()
	if ctx.get("kind") == "aboard":
		return loc.kind == "ship" and loc.ship == ctx.ship
	var w := World.ship_at(ctx.get("ship", ""), Game.now())
	return loc.kind == "port" and w.state == "docked" and w.at == loc.port
