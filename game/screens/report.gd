extends Screen
## The shift report (art direction v2): back in the workshop, lights on, and
## the shift chit printed out on a strip of paper. It leads with what your
## shift did for the ship (Tim, 13 Dec): how much sooner she'll dock, the
## station's output and her speed before and after. Then wages, the rested
## bonus and your grade. A stamp says how it went.

func build() -> void:
	var r: Dictionary = params.get("result", {})
	Game.mark_seen()   # the chit shows what you earned: no dispatch for it later
	var vp := get_viewport_rect().size
	var room := RoomView.new()
	room.size = Vector2(vp.x, vp.y)
	room.stack = ["upper_deck", "hull_top"]
	add_child(room)
	room.setup("workshop", Vector2i(131, 91), Game.profile().get("look", {}))
	room.power = 1.0
	# the room at the top of the screen; below it, the chit and the buttons
	var deck := int(vp.y) - RoomView.SCENE_H
	room.size = Vector2(vp.x, RoomView.SCENE_H)
	var floor_bg := ColorRect.new()
	floor_bg.color = Pal.SOOT
	floor_bg.position = Vector2(0, vp.y - deck)
	floor_bg.size = Vector2(vp.x, deck)
	add_child(floor_bg)

	var chit := Chit.new()
	chit.result = r
	chit.position = Vector2(14, RoomView.SCENE_H + 3)
	chit.size = Vector2(vp.x - 28, 150)
	add_child(chit)

	var v := VBoxContainer.new()
	v.position = Vector2(10, mini(int(vp.y) - 42 - maxi(4, Safe.insets(self).bottom), RoomView.SCENE_H + 3 + 120 + Chit.extra_h(r) + 10))
	v.size = Vector2(vp.x - 20, 50)
	v.add_theme_constant_override("separation", 4)
	add_child(v)
	# one tap either way (Tim, 14 Dec): straight back to work, or off duty
	var ctx: Dictionary = r.get("context", {})
	if r.get("ok", false) and _still_possible(ctx):
		var again := PixelButton.new("NEXT SHIFT", "primary")
		again.custom_minimum_size = Vector2(0, 17)
		again.pressed.connect(func(): Router.go_station(str(ctx.get("station", "electrical")), ctx))
		v.add_child(again)
	var back := PixelButton.new("LEAVE POST")
	back.custom_minimum_size = Vector2(0, 17)
	back.pressed.connect(func(): Router.go_home())
	v.add_child(back)

func _still_possible(ctx: Dictionary) -> bool:
	var loc := Game.location()
	if ctx.get("kind") == "aboard":
		if World.STATIONS.get(str(ctx.get("station", "")), {}).get("docked_only", false) \
				and (loc.kind != "ship" or Game.cargo_left(loc.ship, int(loc.voyage)) <= 0):
			return false   # her manifest is done: no restowing aboard
		return loc.kind == "ship" and loc.ship == ctx.ship
	if ctx.get("kind") == "warehouse":
		return loc.kind == "port" and loc.port == ctx.get("port", "")
	if ctx.get("kind") == "face":
		return true
	var w := World.ship_at(ctx.get("ship", ""), Game.now())
	return loc.kind == "port" and w.state == "docked" and w.at == loc.port

## The printed shift chit: off-white paper, ruled lines, a torn bottom edge,
## typed figures and a rubber stamp.
class Chit extends Control:
	var result := {}

	## Room for the Helm's multiplier on a mining chit (two more lines).
	static func extra_h(r: Dictionary) -> int:
		var m: Dictionary = r.get("ship", {})
		return 22 if m.get("mining", false) and m.get("applied", false) and float(m.get("mult", 1.0)) > 1.04 else 0

	func _draw() -> void:
		var r := result
		var w := int(size.x)
		var h := 120 + extra_h(r)
		var f := PixelFont.get_font()
		# shadow, paper, torn edge
		draw_rect(Rect2(2, 2, w, h), Pal.VOID)
		draw_rect(Rect2(0, 0, w, h), Pal.BONE)
		draw_rect(Rect2(0, 0, w, 1), Pal.PALE)
		for x in range(0, w, 4):
			draw_rect(Rect2(x, h, 2, 2), Pal.BONE)
			draw_rect(Rect2(x + 2, h - 1, 2, 1), Pal.SOOT)
		# punched holes along the top
		for x in range(6, w - 4, 12):
			draw_rect(Rect2(x, 3, 2, 2), Pal.PALE)
		var y := 10
		var ink := Pal.SOOT
		var faint := Pal.STEEL
		var station := str(r.get("station", r.get("context", {}).get("station", "electrical")))
		_text(f, "SHIFT CHIT: %s" % World.STATIONS.get(station, {"name": "Electrical"}).name.to_upper(), 7, y, Pal.RUST)
		y += 12
		draw_rect(Rect2(6, y - 3, w - 12, 1), Pal.PALE)
		if not r.get("ok", false):
			_text(f, r.get("why", "Something went wrong."), 7, y, Pal.WINE)
			return
		var head := ""
		if station == "cargo":
			var n := int(r.get("crates", 0))
			var verb := "Restowed" if r.get("restow", false) else "Moved"
			head = ("All %d stowed!" % n) if r.cleared else "%s %d of %d gold crates." % [verb, n, int(r.get("keys", 0))]
			if r.chain >= 2:
				head += " Chain of %d." % r.chain
		elif station == "mining":
			var n := int(r.get("scoops", 0))
			head = ("All %d rocks filled! %d scoops." % [int(r.get("rocks", 0)), n]) if r.cleared else "Cut %d scoop%s of ore." % [n, "" if n == 1 else "s"]
			if r.chain >= 10:
				head += " Seam of %d." % r.chain
		elif station == "helm" and r.get("ship", {}).get("grip", false):
			head = "Rich ore found! %d of %d." % [int(r.get("found", 0)), int(r.get("contacts", 0))] if r.cleared else "Found %d of %d seams of ore." % [int(r.get("found", 0)), int(r.get("contacts", 0))]
		elif station == "helm":
			head = "Course plotted! %d of %d found." % [int(r.get("found", 0)), int(r.get("contacts", 0))] if r.cleared else "Found %d of %d. She'll weave." % [int(r.get("found", 0)), int(r.get("contacts", 0))]
		elif station == "engine":
			head = "Drive lit!" if r.cleared else "Flame-out, drive %d%% lit." % roundi(100 * r.lit)
			if int(r.get("best_boost", 0)) >= 6:
				head += " Boost of %d." % int(r.best_boost)
		else:
			head = "Panel restored!" if r.cleared else "Panel %d%% lit." % roundi(100 * r.lit)
			if r.chain >= 2:
				head += " Chain of %d." % r.chain
		_text(f, head, 7, y, ink)
		y += 11
		y = _ship_block(f, r.get("ship", {}), y, w)
		y += 2
		if r.get("ship", {}).get("mine", false):
			# your own ship: no wage, the saving stays in her purse
			y = _row(f, "Wages", "she's yours", y, w, ink)
			y = _row(f, "Parts you saved her", "%d CR" % int(r.ship.worth), y, w, ink)
			_text(f, "And she trades again sooner." if int(r.ship.get("saved", 0)) > 0 else "What she earns is yours.", 7, y + 1, faint)
			y += 12
		else:
			y = _row(f, "Wages", "%d CR" % r.base, y, w, ink)
			if r.bonus > 0:
				y = _row(f, "Rested bonus", "%d CR" % r.bonus, y, w, ink)
			else:
				y = _row(f, "Rested bonus", "rest a while", y, w, faint)
			draw_rect(Rect2(w - 50, y - 2, 43, 1), ink)
			y = _row(f, "Total", "%d CR" % (r.base + r.bonus), y + 1, w, ink)
		y += 1
		var g := "Grade %d" % r.grade_after
		if r.grade_after > r.grade_before:
			g += ", up from %d" % r.grade_before
		elif r.grade_after < r.grade_before:
			g += ", easing from %d" % r.grade_before
		_text(f, g, 7, y, faint)
		# rubber stamp, slightly off-square in spirit (drawn square: no rotation)
		var stamp: String = ({"engine": "LIT", "helm": "ASSAYED" if r.get("ship", {}).get("grip", false) else "PLOTTED", "cargo": "STOWED", "mining": "HEWN"}.get(station, "RESTORED")) if r.cleared else "LOGGED"
		var col := Pal.RED if r.cleared else Pal.STEEL
		var sw := int(f.get_string_size(stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x) + 8
		var sx := w - sw - 8
		var sy := h - 17
		draw_rect(Rect2(sx, sy, sw, 13), col)
		draw_rect(Rect2(sx + 1, sy + 1, sw - 2, 11), Pal.BONE)
		draw_rect(Rect2(sx + 2, sy + 2, sw - 4, 9), col)
		draw_string(f, Vector2(sx + 4, sy + 3 + PixelFont.ASCENT), stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.BONE)
		# knock a few pixels out of the stamp so it reads as ink
		for p in [Vector2(sx + 3, sy + 5), Vector2(sx + sw - 6, sy + 8), Vector2(sx + sw / 2, sy + 2), Vector2(sx + 7, sy + 10)]:
			draw_rect(Rect2(p, Vector2(1, 1)), Pal.BONE)

	## What the shift did for the ship: a headline and two before/after rows.
	func _ship_block(f: Font, m: Dictionary, y: int, w: int) -> int:
		if m.get("cargo", false):
			return _cargo_block(f, m, y, w)
		if m.get("mining", false):
			return _mining_block(f, m, y, w)
		if m.get("grip", false):
			return _grip_block(f, m, y, w)
		if not m.get("applied", false):
			_text(f, m.get("why", "Nothing for the ship this time."), 7, y, Pal.STEEL)
			return y + 33
		var saved := int(m.saved)
		var head := ""
		if m.docked:
			head = "CHARGED HER FOR CASTING OFF"
		elif saved >= 1:
			head = "BROUGHT HER IN ~%s SOONER" % Fmt.dur(saved).to_upper()
		else:
			head = "KEPT HER HUMMING"
		_text(f, head, 7, y, Pal.RUST)
		y += 11
		var st: String = World.STATIONS[m.station].name
		var lv := "%s > %s" % [Fmt.pct(m.level_before), Fmt.pct(m.level_after)]
		if m.capped:
			lv = "%s, FULL" % Fmt.pct(m.level_after)
		y = _row(f, st, lv, y, w, Pal.SOOT)
		var sp := "%s > %s" % [Fmt.speed(m.speed_before), Fmt.speed(m.speed_after)]
		y = _row(f, "Speed at cast-off" if m.docked else "Speed", sp, y, w, Pal.SOOT)
		return y

	## Cargo: crates off her manifest and how much sooner she casts off
	## (Codex: lead with "12 CRATES MOVED · CASTING OFF 4 MIN SOONER").
	func _cargo_block(f: Font, m: Dictionary, y: int, w: int) -> int:
		if m.get("restow", false):
			# no manifest: the stacks are tidier, and that's all it changes
			_text(f, "HOLD RESTOWED", 7, y, Pal.RUST)
			y += 11
			_text(f, "No manifest to move: nominal pay.", 7, y, Pal.STEEL)
			return y + 22
		if not m.get("applied", false):
			_text(f, m.get("why", "The robots had it all in hand."), 7, y, Pal.STEEL)
			return y + 33
		var saved := int(m.saved)
		var head := "%d CRATE%s MOVED" % [int(m.crates), "" if int(m.crates) == 1 else "S"]
		# the crates are real goods (docs/economy: "9 FUEL CELLS LOADED")
		var goods: Dictionary = m.get("goods", {})
		var top := ""
		for g in goods:
			if top == "" or int(goods[g]) > int(goods[top]):
				top = g
		if top != "" and top != "mail" and top != "stores":
			var n := int(goods[top])
			head = "%d %s %s" % [n, crate_word(top, n), "LOADED" if m.get("phase", "load") == "load" else "UNLOADED"]
		if saved >= 30:
			head += " · %s SOONER" % Fmt.dur(saved).to_upper()
		_text(f, head, 7, y, Pal.RUST)
		y += 11
		if goods.size() > 1 or (top != "" and int(goods[top]) < int(m.crates)):
			var bits := []
			for g in goods:
				bits.append("%d %s" % [int(goods[g]), g])
			y = _row(f, "In the crates", ", ".join(bits), y, w, Pal.SOOT)
		y = _row(f, "Still to move", "%d of %d" % [int(m.left), int(m.total)], y, w, Pal.SOOT)
		var dep := "now!" if int(m.depart_in) <= 5 else "in %s" % Fmt.dur(int(m.depart_in))
		if int(m.depart_in) < 0:
			dep = "on your order"
		y = _row(f, "She casts off", dep, y, w, Pal.SOOT)
		return y

	## Mining: scoops into her hopper and how much sooner she heads home
	## (Codex: "25 SCOOPS CUT · 10M 48S SOONER", then her hold in crates).
	func _mining_block(f: Font, m: Dictionary, y: int, w: int) -> int:
		if m.get("face", false):
			_text(f, "SAMPLE ROCK CUT AT THE FACE", 7, y, Pal.RUST)
			y += 11
			_text(f, "No miner to fill: nominal pay.", 7, y, Pal.STEEL)
			return y + 22
		if not m.get("applied", false):
			_text(f, m.get("why", "The robots had her hopper full."), 7, y, Pal.STEEL)
			return y + 33
		var saved := int(m.saved)
		var mult := float(m.get("mult", 1.0))
		var head := "%d SCOOP%s %s" % [int(m.scoops), "" if int(m.scoops) == 1 else "S", "IN HER HOLD" if mult > 1.04 else "CUT"]
		if saved >= 30:
			head += " · %s SOONER" % Fmt.dur(saved).to_upper()
		_text(f, head, 7, y, Pal.RUST)
		y += 11
		if mult > 1.04:
			# Tim: make it plain the extra is someone else's work, at her Helm
			var cut := int(m.get("cut", m.scoops))
			y = _row(f, "You cut", "%d" % cut, y, w, Pal.SOOT)
			var who: Array = m.get("helm_by", [])
			var by := "Her Helm" if who.is_empty() else "%s at the Helm" % ", ".join(who)
			y = _row(f, "%s x%.1f" % [by, mult], "+%d" % maxi(0, int(m.scoops) - cut), y, w, Pal.STEEL)
		var per := World.SCOOPS_PER_CRATE
		var have := float(int(m.total) - int(m.left)) / per
		y = _row(f, "Her hold", "%s of %d crates" % [str(snappedf(have, 0.5)).trim_suffix(".0"), int(m.total) / per], y, w, Pal.SOOT)
		var dep := "now!" if int(m.depart_in) <= 5 else "in %s" % Fmt.dur(int(m.depart_in))
		y = _row(f, "She heads home", dep, y, w, Pal.SOOT)
		return y

	## The Helm on a mining field: her mining multiplier (Tim, 15 Dec 2026).
	func _grip_block(f: Font, m: Dictionary, y: int, w: int) -> int:
		var saved := int(m.saved)
		var head := "HOLDING HER OVER RICH ORE"
		if saved >= 30:
			head = "RICHER ORE · HOME %s SOONER" % Fmt.dur(saved).to_upper()
		_text(f, head, 7, y, Pal.RUST)
		y += 11
		var mm := "x%.1f > x%.1f" % [float(m.mult_before), float(m.mult_after)]
		if m.capped:
			mm = "x%.1f, FULL" % float(m.mult_after)
		y = _row(f, "Her mining", mm, y, w, Pal.SOOT)
		var dep := "now!" if int(m.depart_in) <= 5 else "in %s" % Fmt.dur(int(m.depart_in))
		y = _row(f, "She heads home", dep, y, w, Pal.SOOT)
		return y

	## FUEL CELLS, ORE, RATIONS...
	static func crate_word(good: String, n: int) -> String:
		if good == "fuel":
			return "FUEL CELL" if n == 1 else "FUEL CELLS"
		return good.to_upper()

	func _text(f: Font, t: String, x: int, y: int, c: Color) -> void:
		draw_string(f, Vector2(x, y + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 6, PixelFont.SIZE, c)

	func _row(f: Font, a: String, b: String, y: int, w: int, c: Color) -> int:
		_text(f, a, 7, y, c)
		var bw := int(f.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
		draw_string(f, Vector2(w - 7 - bw, y + PixelFont.ASCENT), b, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, c)
		for x in range(7, w - 7, 2):
			draw_rect(Rect2(x, y + 8, 1, 1), Pal.PALE)
		return y + 11
