class_name StatusStrip
extends Control
## The ship's status at a glance, 16 px tall (docs: ship views, "the status
## console"): a speed plate (x1 = her robots alone, an arrow for which way
## it's going), a hull plate, then one 22 px cell per system in a fixed
## order: its icon, who's on it (gold you, cream another hand, slate a
## robot) and its output as five segments. Output and health are kept
## apart: a robot-worked system at low output is drawn calm, in teal, not
## as a fault. Damage isn't in the game yet, so the hull plate stays hidden
## (show_hull) until it is.

const H := 16
const CELL := 22
const ORDER := ["electrical", "engine", "helm", "cargo", "mining"]

const ICONS := {
	"speed": [".......", "#..#...", ".#..#..", "..#..#.", ".#..#..", "#..#...", "......."],
	"hull": ["#######", "#.....#", "#.....#", "#.....#", ".#...#.", "..#.#..", "...#..."],
	"electrical": ["...##..", "..##...", ".##....", "#####..", "...##..", "..##...", ".##...."],
	"engine": [".####..", "#....#.", "#.##.##", "#.##.#.", "#.##.##", "#....#.", ".####.."],
	"helm": ["...#...", ".#.#.#.", "..###..", "####.##", "..###..", ".#.#.#.", "...#..."],
	"cargo": [".#####.", "#.#.#.#", "#######", "#.#.#.#", "#######", "#.#.#.#", ".#####."],
	"mining": [".###...", "#..##..", "....##.", "..#..#.", ".###...", "#####..", ".###..."],
}
const MARK := {
	"hand": [".#.", "###", ".#.", "#.#"],
	"robot": ["###", "#.#", "###", "#.#"],
}

var ship := ""
var voyage := 0
var speed := 1.0
var trend := 0.0
var hull := 1.0
var show_hull := false
## Just the speed plate (NAV's quiet counter).
var compact := false
## [{station, level 0..1, who: "you"|"hand"|"robot"}] in ORDER.
var systems: Array = []
var _t := 1.0

func _init() -> void:
	custom_minimum_size = Vector2(0, H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(d: float) -> void:
	_t += d
	if _t >= 1.0 and ship != "":
		_t = 0.0
		refresh()

## Read the ship's state from the world (pure functions, as the server does).
func refresh() -> void:
	var r := read(ship, voyage)
	speed = r.speed
	trend = r.trend
	systems = r.systems
	queue_redraw()

## {speed, trend (change over the last 30 s), systems: [{station, level,
## who, adds (speed it adds, in x)}]} for a ship on a voyage, right now.
static func read(id: String, voy: int) -> Dictionary:
	var sh: Dictionary = World.SHIPS[id]
	var t := Game.now()
	var vt := World.voyage_times(id, voy)
	var ev := World.events_for(id, voy)
	var sp := ShipStats.speed(sh, ev, int(vt.depart), t)
	var w := ShipStats.weights(sh, "speed")
	var wsum := 0.0
	for k in w:
		wsum += float(w[k])
	var crew := Game.crew_for(id, voy)
	var out := []
	for st in ORDER:
		if not World.has_work(id, st):
			continue
		var who := "robot"
		for c in crew:
			if c.station == st and c.you:
				who = "you"
			elif c.station == st and not c.robot and who == "robot":
				who = "hand"
		var lv := ShipStats.station_level(sh, ev, int(vt.depart), t, st)
		var adds := ShipStats.CFG.range * float(w.get(st, 0.0)) / maxf(0.001, wsum) * lv
		out.append({"station": st, "level": lv, "who": who, "adds": adds, "counts": w.has(st)})
	return {"speed": sp, "trend": sp - ShipStats.speed(sh, ev, int(vt.depart), t - 30), "systems": out}

func _stamp(rows: Array, x: int, y: int, c: Color) -> void:
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			if r[i] == "#":
				draw_rect(Rect2(x + i, y + j, 1, 1), c)

func _seg(x: int, y: int, n: int, level: float, on: Color, off: Color, w := 3) -> void:
	var lit := roundi(clampf(level, 0.0, 1.0) * n)
	for i in n:
		draw_rect(Rect2(x + i * (w + 1), y, w, 2), on if i < lit else off)

func _draw() -> void:
	var w := int(size.x)
	var f := PixelFont.get_font()
	draw_rect(Rect2(0, 0, w, H), Pal.NIGHT)
	draw_rect(Rect2(0, 0, w, 1), Pal.DUSK)
	draw_rect(Rect2(0, H - 1, w, 1), Pal.VOID)
	# speed plate
	draw_rect(Rect2(1, 2, 33, 12), Pal.VOID)
	_stamp(ICONS.speed, 2, 4, Pal.GOLD)
	var txt := Fmt.speed(speed)
	draw_string(f, Vector2(10, 4 + PixelFont.ASCENT), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.CREAM)
	var ex := 10 + int(f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x) + 1
	if absf(trend) > 0.01:
		_stamp([".#.", "###"] if trend > 0 else ["###", ".#."], mini(ex, 30), 7, Pal.GREEN if trend > 0 else Pal.ORANGE)
	if compact:
		return
	var cx := 37
	if show_hull:
		_hull_plate(37)
		cx += 30
	draw_rect(Rect2(cx - 3, 2, 1, 12), Pal.DUSK)
	_cells(cx, w)

func _hull_plate(hx: int) -> void:
	var f := PixelFont.get_font()
	var hc := Pal.GREEN if hull > 0.6 else (Pal.MUSTARD if hull > 0.3 else Pal.RED)
	_stamp(ICONS.hull, hx, 2, hc)
	_seg(hx, 11, 4, hull, hc, Pal.DUSK, 3)
	draw_string(f, Vector2(hx + 9, 4 + PixelFont.ASCENT), "%d" % roundi(hull * 100), HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, hc)

## System cells from x=cx, fixed order.
func _cells(cx: int, w: int) -> void:
	var f := PixelFont.get_font()
	# system cells, fixed order; "+N" if the phone runs out of room
	var room := (w - cx) / CELL
	var shown := systems
	var more := 0
	if systems.size() > room:
		shown = systems.slice(0, room - 1)
		more = systems.size() - shown.size()
	for s in shown:
		var you: bool = s.who == "you"
		var ic := Pal.CREAM if you else (Pal.GOLD if s.who == "hand" else Pal.STEEL)
		var on := Pal.GOLD if s.who != "robot" else Pal.TEAL
		_stamp(ICONS[s.station], cx + 1, 2, ic)
		var mc: Color = {"you": Pal.GOLD, "hand": Pal.CREAM, "robot": Pal.SLATE}[s.who]
		_stamp(MARK["robot" if s.who == "robot" else "hand"], cx + 10, 3, mc)
		if you:
			draw_rect(Rect2(cx + 10, 1, 3, 1), Pal.GOLD)
		_seg(cx + 1, 11, 5, float(s.level), on, Pal.DUSK)
		cx += CELL
	if more > 0:
		draw_rect(Rect2(cx, 2, CELL - 3, 12), Pal.VOID)
		draw_string(f, Vector2(cx + 2, 4 + PixelFont.ASCENT), "+%d" % more, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.HAZE)
