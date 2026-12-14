class_name ShipView
extends Control
## The picture aboard, from outside (docs: ship views, NAV and SHIP). Ships
## point right and stars stream left. NAV is the closed hull, small, with
## the destination rising from the right edge as the voyage goes on; SHIP is
## the same hull with the roof lifted: rooms from above, the bridge deck as
## a raised inset, and who is where as 5x5 overhead figures (you gold, other
## hands cream, robots pewter). All hull art is Astra's, hand-drawn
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
	"helm": [Vector2i(-1, -1)],          # on the bridge inset
}
## Where the bridge inset sits over the plan, and the helm seat on it.
const BRIDGE_AT := Vector2i(76, -18)
const HELM_SEAT := Vector2i(22, 14)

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
var _tex := {}
var _t := 0.0
var _stars: Array = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	var p := _art("plan")
	if p == null:
		return
	var o := Vector2i(int((w - p.get_width()) / 2.0), int((h - p.get_height()) / 2.0) + 8)
	draw_texture(p, Vector2(o))
	var b := _art("plan_bridge")
	var bo := o + BRIDGE_AT
	if b:
		draw_rect(Rect2(bo.x + 1, bo.y + 2, b.get_width(), b.get_height()), Pal.VOID)   # its shadow on the deck
		draw_texture(b, Vector2(bo))
	# who is where
	var used := {}
	for c in crew:
		var st: String = c.station
		var at: Vector2i
		if st == "helm":
			at = bo + HELM_SEAT
		else:
			var spots: Array = SPOTS.get(st, [Vector2i(100, 26)])
			var k: int = used.get(st, 0)
			used[st] = k + 1
			at = o + spots[k % spots.size()] + Vector2i(0, 6 * (k / spots.size()))
		_figure(at, "you" if c.you else ("robot" if c.robot else "hand"))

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
