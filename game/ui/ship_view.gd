class_name ShipView
extends Control
## The picture aboard, from outside (docs: ship views, NAV and SHIP). Ships
## point right and stars stream left. NAV is the closed hull, small, with
## the destination rising from the right edge as the voyage goes on; SHIP is
## the same hull, big. Tapping SHIP's picture lifts one deck at a time (Tim:
## seeing two decks at once is distracting): outside, then the bridge deck
## with its roof off, then the main deck. Who is where shows as 5x5 overhead
## figures (you gold, other hands cream, robots pewter) on their own deck. All hull art is Astra's, hand-drawn
## (tools/art_src/ships/<hull>/), exported 1x to res://art/ships/<hull>/.

const ART := "res://art/ships/%s/%s.png"

## Rooms on the plan (top view coordinates): where crew stand in each.
## From tools/art_src/ships/foundry_tug/rooms_layout.json.
const SPOTS := {
	"engine": [Vector2i(44, 20), Vector2i(44, 32)],
	"electrical": [Vector2i(62, 14)],
	"cargo": [Vector2i(60, 38), Vector2i(66, 36)],
	"bunks": [Vector2i(84, 15)],
	"galley": [Vector2i(84, 36)],
	"helm": [Vector2i(-1, -1)],          # on the bridge deck
}
## Where the bridge deck sits on the top view (its cabin), and the helm seat on it.
const BRIDGE_AT := Vector2i(79, 12)
const HELM_SEAT := Vector2i(22, 14)
## SHIP's layers, top down, and what the corner label calls them.
const LAYERS := ["top", "bridge", "main"]
## Rooms on the main deck plan (x0, y0, x1, y1), for tapping into DECK.
const ROOM_RECTS := {
	"engine": Rect2i(14, 10, 37, 32), "workshop": Rect2i(51, 5, 23, 20), "cargo": Rect2i(51, 26, 23, 20),
	"bunks": Rect2i(74, 5, 17, 20), "galley": Rect2i(74, 26, 17, 20), "hall": Rect2i(91, 5, 18, 41),
	"forepeak": Rect2i(109, 10, 23, 31),
}

## A room tapped on a lifted deck: open it in DECK.
signal room_picked(id: String)
const LAYER_NAMES := {"top": "OUTSIDE  tap to look in", "bridge": "BRIDGE DECK  tap a room", "main": "MAIN DECK  tap a room"}

const HAND := [".hhh.", ".hsh.", "aOOOa", "aOoOa", "s...s"]
const ROBOT := ["#####", "#ccc#", "#####", "x###x", "x...x"]

var mode := "nav":
	set(v):
		mode = v
		queue_redraw()
var hull := "foundry_tug"
var progress := 0.0
var docked := false
var crew: Array = []          # from Game.crew_for
## Which layer SHIP shows; kept while the game runs.
static var layer := 0
var _tex := {}
var _t := 0.0
var _stars: Array = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 90:
		_stars.append([rng.randf() * 400.0, rng.randf(), rng.randi_range(0, 3)])

func _art(n: String) -> Texture2D:
	var k := hull + "/" + n
	if not _tex.has(k):
		var p := ART % [hull, n]
		_tex[k] = load(p) if ResourceLoader.exists(p) else null
	return _tex[k]

func _gui_input(e: InputEvent) -> void:
	if mode != "ship":
		return
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) \
			or (e is InputEventScreenTouch and e.pressed):
		accept_event()
		var r := _room_at(Vector2i(e.position))
		if r != "":
			room_picked.emit(r)
			return
		layer = (layer + 1) % LAYERS.size()
		queue_redraw()

## The room under a tap on the deck you're looking at, or "" (the tap then
## lifts the next deck).
func _room_at(at: Vector2i) -> String:
	var lay: String = LAYERS[layer]
	var base := _art("plan" if lay == "main" else "top")
	if base == null or lay == "top":
		return ""
	var o := _origin_for(base)
	if lay == "bridge":
		var b := _art("plan_bridge")
		if b and Rect2i(o + BRIDGE_AT, b.get_size()).has_point(at):
			return "helm"
		return ""
	for id in ROOM_RECTS:
		var r: Rect2i = ROOM_RECTS[id]
		if Rect2i(o + r.position, r.size).has_point(at):
			return id
	return ""

func _origin_for(base: Texture2D) -> Vector2i:
	return Vector2i(int((size.x - base.get_width()) / 2.0), int((size.y - base.get_height()) / 2.0))

func _process(d: float) -> void:
	_t += d
	if is_visible_in_tree():
		queue_redraw()

func _draw() -> void:
	var w := int(size.x)
	var h := int(size.y)
	draw_rect(Rect2(0, 0, w, h), Pal.VOID)
	_draw_stars(w, h)
	if mode == "nav":
		_draw_nav(w, h)
	else:
		_draw_ship(w, h)

func _draw_stars(w: int, h: int) -> void:
	var cols := [Pal.SLATE, Pal.STEEL, Pal.HAZE, Pal.MIST]
	var spd := 0.0 if docked else (6.0 if mode == "nav" else 3.0)
	for s in _stars:
		var depth: int = s[2]
		var x := fposmod(float(s[0]) - _t * spd * (1 + depth), 400.0) * w / 400.0
		var y := float(s[1]) * h
		var c: Color = cols[depth]
		draw_rect(Rect2(int(x), int(y), 1, 1), c)
		if depth == 3 and not docked:
			draw_rect(Rect2(int(x) + 1, int(y), 2, 1), Pal.SLATE)

func _draw_nav(w: int, h: int) -> void:
	# the destination rises from the right edge as she closes on it
	var r := 10.0 + 70.0 * progress
	var c := Vector2(w + r * 0.55 - 12, h * 0.42)
	draw_circle(c, r + 2, Pal.ABYSS)
	draw_circle(c, r, Pal.COBALT)
	draw_circle(c + Vector2(-r * 0.2, -r * 0.2), r * 0.72, Pal.ORBIT)
	var t := _art("nav")
	if t:
		var bob := int(round(sin(_t * 1.3))) if not docked else 0
		draw_texture(t, Vector2(int(w * 0.36 - t.get_width() / 2.0), int(h / 2.0 - t.get_height() / 2.0) + bob))

func _draw_ship(w: int, h: int) -> void:
	var lay: String = LAYERS[layer]
	var base := _art("plan" if lay == "main" else "top")
	if base == null:
		return
	var o := _origin_for(base)
	draw_texture(base, Vector2(o))
	if lay == "bridge":
		var b := _art("plan_bridge")
		if b:
			draw_texture(b, Vector2(o + BRIDGE_AT))
	# who is where, on the deck you're looking at
	if lay != "top":
		var used := {}
		for c in crew:
			var st: String = c.station
			if (st == "helm") != (lay == "bridge"):
				continue
			var at: Vector2i
			if st == "helm":
				at = o + BRIDGE_AT + HELM_SEAT
			else:
				var spots: Array = SPOTS.get(st, [Vector2i(100, 26)])
				var k: int = used.get(st, 0)
				used[st] = k + 1
				at = o + spots[k % spots.size()] + Vector2i(0, 6 * (k / spots.size()))
			_figure(at, "you" if c.you else ("robot" if c.robot else "hand"))
	var f := PixelFont.get_font()
	draw_string(f, Vector2(4, h - 4), LAYER_NAMES[lay], HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.STEEL)


func _figure(at: Vector2i, who: String) -> void:
	var x := at.x - 2
	var y := at.y - 2
	# a dark halo so 5 px people read on any floor
	var shape: Array = ROBOT if who == "robot" else HAND
	for j in shape.size():
		for i in shape[j].length():
			if shape[j][i] != ".":
				draw_rect(Rect2(x + i - 1, y + j - 1, 3, 3), Pal.VOID)
	if who == "robot":
		for j in ROBOT.size():
			var row: String = ROBOT[j]
			for i in row.length():
				var ch := row[i]
				var col: Color
				match ch:
					"#": col = Pal.ASH if j == 0 else Pal.PEWTER
					"c": col = Pal.CYAN
					"x": col = Pal.IRON
					_: continue
				draw_rect(Rect2(x + i, y + j, 1, 1), col)
		return
	var hair := Pal.CHESTNUT
	var skin := Pal.PEACH
	var cloth := Pal.ORANGE if who == "you" else Pal.BONE
	var lit := Pal.CREAM if who == "you" else Pal.PALE
	for j in HAND.size():
		var row: String = HAND[j]
		for i in row.length():
			var col: Color
			match row[i]:
				"h": col = hair
				"s": col = skin
				"O", "a": col = cloth
				"o": col = lit
				_: continue
			draw_rect(Rect2(x + i, y + j, 1, 1), col)
	if who == "you":
		draw_rect(Rect2(x + 1, y - 3, 3, 1), Pal.GOLD)
		draw_rect(Rect2(x + 2, y - 2, 1, 1), Pal.GOLD)
