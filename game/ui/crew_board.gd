class_name CrewBoard
extends CounterBoard
## DECK's counter: the nitty-gritty (Tim, 14 Dec: "where we see the systems
## and their statuses and who's manning what"). Her speed against robots
## alone and a full crew, then one row per seat (a barge has two cargo
## seats, a liner two electrical): the system's icon and name, who holds the
## seat (you, a hand by name, or a robot by its tag; everyone, for Cargo), its output as a bar,
## the speed that output adds and the room it's worked from. A row IS the
## duty seat: tap it to open that station. Systems this hull isn't fitted
## with are listed dim, so a missing Helm is explained, not hidden.

signal picked(station: String)

const HEAD := 22
const ROW := 18

## Station -> the room it's worked from, for this hull's plan.
var rooms := {}
var _seats: Array = []
var _r := {}

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func refresh() -> void:
	if ship == "":
		return
	_r = StatusStrip.read(ship, voyage)
	_seats = seats(ship, voyage)
	custom_minimum_size = Vector2(0, HEAD + _seats.size() * ROW + 12)
	queue_redraw()

## One entry per seat in the status strip's system order:
## {station, seat, who: "you"|"hand"|"robot", name, level, adds, counts}.
## Cargo has no seat (who "all"): in port everyone aboard can work it.
static func seats(id: String, voy: int) -> Array:
	var sh: Dictionary = World.SHIPS[id]
	var t := Game.now()
	var vt := World.voyage_times(id, voy)
	var lv := ShipStats.seats_at(World.events_for(id, voy), int(vt.depart), t)
	var w := ShipStats.weights(sh, "speed")
	var wsum := 0.0
	for k in w:
		wsum += float(w[k])
	var crew := Game.crew_for(id, voy)
	var out := []
	for st in StatusStrip.ORDER:
		if World.STATIONS[st].get("everyone", false) and World.has_work(id, st):
			out.append({"station": st, "seat": -1, "who": "all", "name": "Everyone", "level": 0.0, "adds": 0.0, "counts": false})
			continue
		if not st in sh.slots:
			# a system this hull isn't fitted with: listed, so it's clear why
			out.append({"station": st, "seat": -1, "who": "none", "name": "Not fitted", "level": 0.0, "adds": 0.0, "counts": false})
			continue
		for c in crew:
			if c.station != st:
				continue
			var l := float(lv.get("%s:%d" % [st, int(c.seat)], 0.0))
			var who := "you" if c.you else ("robot" if c.robot else "hand")
			var name: String = "You" if c.you else (ShipInfo.robot_tag(id, int(c.seat)) if c.robot else String(c.who))
			out.append({"station": st, "seat": int(c.seat), "who": who, "name": name, "level": l,
				"adds": ShipStats.CFG.range * float(w.get(st, 0.0)) / maxf(0.001, wsum) * l,
				"counts": w.has(st)})
	return out

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var i := int((e.position.y - HEAD) / ROW)
		if e.position.y >= HEAD and i < _seats.size():
			accept_event()
			picked.emit(_seats[i].station)

func _draw() -> void:
	if _r.is_empty():
		return
	var w := size.x
	draw_rect(Rect2(0, 0, w, size.y), Pal.VOID)
	draw_rect(Rect2(0, 0, w, 1), Pal.DUSK)
	# speed: what she makes now, against robots alone and a full crew
	_stamp(StatusStrip.ICONS.speed, 3, 3, Pal.GOLD)
	var ex := _text("SPEED", 12, 3, Pal.GOLD)
	ex = _text(Fmt.speed(_r.speed), ex + 5, 3, Pal.CREAM)
	if absf(_r.trend) > 0.01:
		_stamp([".#.", "###"] if _r.trend > 0 else ["###", ".#."], int(ex) + 2, 6, Pal.GREEN if _r.trend > 0 else Pal.ORANGE)
		_text("rising" if _r.trend > 0 else "falling", ex + 7, 3, Pal.GREEN if _r.trend > 0 else Pal.ORANGE)
	_text_r("SYSTEMS", w - 4, 3, Pal.SLATE)
	_text("robots alone x1   full crew x%d" % roundi(1.0 + ShipStats.CFG.range), 12, 12, Pal.SLATE)
	var y := float(HEAD)
	for i in _seats.size():
		var s: Dictionary = _seats[i]
		if i % 2 == 0:
			draw_rect(Rect2(1, y, w - 2, ROW), Pal.NIGHT)
		var who: String = s.who
		if who == "none":
			_stamp(StatusStrip.ICONS[s.station], 3, int(y) + 2, Pal.GUNMETAL)
			_text(World.STATIONS[s.station].name, 12, y + 1, Pal.SLATE)
			_text_r("Not fitted", w - 4, y + 1, Pal.SLATE)
			_text("This hull has no %s seat" % World.STATIONS[s.station].name, 12, y + 9, Pal.GUNMETAL)
			y += ROW
			continue
		var ic := Pal.CREAM if who == "you" else (Pal.GOLD if who == "hand" else Pal.STEEL)
		var on := Pal.GOLD if who != "robot" else Pal.TEAL
		# line one: the system, and who's on it
		_stamp(StatusStrip.ICONS[s.station], 3, int(y) + 2, ic)
		_text(World.STATIONS[s.station].name, 12, y + 1, Pal.HAZE)
		var wc: Color = {"you": Pal.GOLD, "hand": Pal.CREAM, "robot": Pal.MIST, "all": Pal.MIST}[who]
		var label: String = s.name if who != "robot" else "Robot " + s.name
		var lx := w - 4 - _text_w(label)
		_stamp(StatusStrip.MARK["robot" if who == "robot" else "hand"], int(lx) - 5, int(y) + 2, wc)
		_text(label, lx, y + 1, wc)
		# line two: its output, the speed it adds, the room it's worked from
		if World.STATIONS[s.station].get("field_only", false):
			# Mining fills her hold out on the field: scoops, not speed
			var mn := World.mining(ship, voyage, Game.now())
			var tot := maxi(1, int(mn.total))
			_bar(12, y + 11, 8, 1.0 - float(mn.left) / tot, on)
			var word := "%d scoops to go" % int(mn.left) if String(mn.phase) == "mining" else "works the field"
			_text(word, 46, y + 9, Pal.CREAM if String(mn.phase) == "mining" else Pal.SLATE)
		elif World.STATIONS[s.station].get("docked_only", false):
			# Cargo works the turnaround's manifest, not her speed
			var ta := World.turnaround(ship, voyage, Game.now())
			var tot := maxi(1, int(ta.total))
			_bar(12, y + 11, 8, 1.0 - float(ta.left) / tot, on)
			var word := "%d crates to go" % int(ta.left) if String(ta.phase) in ["unload", "load"] else "next port"
			_text(word, 46, y + 9, Pal.CREAM if String(ta.phase) in ["unload", "load"] else Pal.SLATE)
		else:
			_bar(12, y + 11, 8, float(s.level), on)
			if s.counts:
				_text("+" + Fmt.speed(s.adds), 46, y + 9, Pal.CREAM if s.adds >= 0.05 else Pal.SLATE)
			else:
				_text("no puzzle yet", 46, y + 9, Pal.SLATE)
		_text_r(rooms.get(s.station, ""), w - 4, y + 9, Pal.SLATE)
		y += ROW
	# why the bars move: boosts hold at the dock and fade in flight
	var docked := Game.now() < int(World.voyage_times(ship, voyage).depart)
	var mins := roundi(ShipStats.CFG.half_life / 60.0)
	_text("Docked: boosts hold till she sails" if docked else "Work fades by half every %dm" % mins, 3, y + 2, Pal.SLATE)
