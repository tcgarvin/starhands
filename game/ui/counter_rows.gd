class_name CounterRows
extends RefCounted
## Row data for the venue counters and sheets (RowsBoard rows), built from
## the game service and the world. Pure: call again to update in place.

## Open berths at the port, then ships due in, nearest first.
static func berths_and_arrivals(port: String, t: int) -> Array:
	var out := []
	for p in Game.postings(port):
		if p.kind != "berth" or not Game.ship_has_work(p.ship, int(p.voyage)):
			continue
		var open := 0
		for cr in p.crew:
			if cr.robot and World.STATIONS[cr.station].open:
				open += 1
		var terms := Game.pay_terms(p.ship)
		out.append({"title": World.SHIPS[p.ship].name, "right": Game.pay_words(p.ship, int(p.pay)) + (" flat" if terms.kind == "flat" else ""), "lamp": true,
			"id": "berth:%s:%d" % [p.ship, int(p.voyage)],
			"line": "To %s, %s, %s" % [World.port_name(p.to), Fmt.dur(p.depart - t), hold_words(p.ship, int(p.voyage))]})
	if out.is_empty():
		out.append({"text": "No berths open right now.", "colour": Pal.HAZE})
	var due := []
	for id in World.SHIPS:
		var w := World.ship_at(id, t)
		if w.state == "transit" and w.to == port:
			due.append([w.arrive - t, id, w.from])
	due.sort()
	for d in due:
		out.append({"title": World.SHIPS[d[1]].name, "colour": Pal.MIST,
			"right": "due %s" % Fmt.dur(d[0]), "right_colour": Pal.MIST})
	return out

## What's in her hold this voyage, short: "18 fuel, 6 rations" or "mail".
static func hold_words(ship: String, voyage: int) -> String:
	var bits := []
	for c in Game.cargo(ship, voyage):
		bits.append("%d %s" % [int(c.qty), c.good])
	if bits.is_empty():
		return "mail" if Economy.hold(ship) <= 0 else "light hold"
	return ", ".join(bits)

## The trade counter (docs/economy, "The Exchange screen"): the port's
## export, its worst shortage and its next contracted departure, then a row
## that opens every good.
static func exchange(port: String, t: int) -> Array:
	var ex := Game.exchange(port)
	var out := []
	var e: Dictionary = ex.export
	if not e.is_empty():
		out.append({"title": "We export %s" % e.name.to_lower(), "right": "%d CR" % e.buy,
			"line": "%s here; we buy at %d" % [e.word.capitalize(), e.sell], "right_colour": Pal.GREEN})
	var ore := next_ore(port, t)
	if not ore.is_empty():
		# Codex: so a hand can see a freighter about to miss its load
		out.append({"title": "Ore due: %s" % World.SHIPS[ore.ship].name, "right": Fmt.dur(int(ore.arrive) - t),
			"right_colour": Pal.HAZE, "line": "%d crates from %s" % [int(World.SHIPS[ore.ship].hold), World.port_name(ore.field)]})
	var s: Dictionary = ex.short
	if not s.is_empty():
		out.append({"title": "Short of %s" % s.name.to_lower(), "right": "%d CR" % s.sell,
			"line": "%s; from %s" % [s.word.capitalize(), World.port_name(s.from)],
			"right_colour": Pal.RED if s.word in ["scarce", "short"] else Pal.GOLD})
	var n: Dictionary = ex.next
	if not n.is_empty():
		var bits := []
		for g in n.goods:
			bits.append("%d %s" % [int(g[1]), g[0]])
		out.append({"title": "%s to %s" % [World.SHIPS[n.ship].name, World.port_name(n.to)],
			"right": Fmt.dur(int(n.depart) - t), "right_colour": Pal.HAZE, "line": ", ".join(bits) + " under contract"})
	else:
		out.append({"text": "No freight leaving just now.", "colour": Pal.HAZE})
	out.append({"title": "All five goods", "line": "Prices, stock, where they come from", "lamp": true, "id": "goods"})
	return out

## The next miner home to this port from her field: {ship, arrive, field}, or {}.
static func next_ore(port: String, t: int) -> Dictionary:
	var best := {}
	for id in World.SHIPS:
		if not World.is_miner(id) or World.SHIPS[id].route[0] != port:
			continue
		var v := World.voyage_at(id, t)
		for k in 2:
			var vt := World.voyage_times(id, v + k)
			if World.is_field(vt.from) and int(vt.arrive) > t:
				if best.is_empty() or int(vt.arrive) < int(best.arrive):
					best = {"ship": id, "arrive": int(vt.arrive), "field": vt.from}
				break
	return best

## Ships at the dock with an open berth: who's hiring.
static func crews_hiring(port: String, t: int) -> Array:
	var out := []
	for p in Game.postings(port):
		if p.kind == "berth" and Game.ship_has_work(p.ship, int(p.voyage)):
			var st := ""
			for cr in p.crew:
				if cr.robot and World.STATIONS[cr.station].open:
					st = World.STATIONS[cr.station].name
					break
			out.append({"title": "%s: %s" % [World.SHIPS[p.ship].name, st], "lamp": true,
				"id": "berth:%s:%d" % [p.ship, int(p.voyage)], "right": Fmt.dur(p.depart - t), "right_colour": Pal.HAZE})
	return out

## "You, Oda, Pip and 3 others": names in a venue, as short lines.
static func people_lines(names: Array, width: int) -> Array:
	var f := PixelFont.get_font()
	var lines := [""]
	for i in names.size():
		var n: String = names[i]
		var piece: String = n if i == 0 else ", " + n
		var cand: String = lines[-1] + piece
		if f.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x > width:
			if lines.size() >= 2:
				var rest := names.size() - i
				lines[-1] += " +%d" % rest
				break
			lines.append(n)
		else:
			lines[-1] = cand
	return lines
