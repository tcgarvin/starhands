class_name Burn
extends RefCounted
## Burn: the Engine station's puzzle. A port of Tim's Scurry engine (version
## 2, knowledge/claude/scurry-engine.js) to GDScript, reframed for the drive.
## Pure rules, no nodes, seeded and deterministic in fixed steps, so a shift
## can be replayed from its action log and checked.
##
## The drive's conduit is a grid of pipe sections: straights, bends and
## crosses. A pulse of plasma (the burn) follows the conduit and never stops.
## Tap a section to turn it a quarter turn. A section locks as the burn enters
## it, so its trail is a wall; a cross can be run both ways (a crossing). Only
## the last stretch of trail stays locked: behind it the conduit is relaid,
## except crosses and double bends, which stay as dealt. If the conduit ahead
## doesn't join up the burn hits a dead end: a flame-out, and the shift ends.
## Every section run feeds the drive gauge; fuel cells and crossings feed
## more. Filling the gauge opens the exhaust port (a cell on the rim, dealt
## away from the start); the shift is cleared when the burn reaches it (Tim,
## 13 Dec: it has a start, it needs an end). Until then the port is shut and
## running into it is a dead end like the hull. Boost
## (Scurry's dash) runs the burn fast along conduit already joined, and pays
## more the longer it runs. From grade 9 a swap token lies on the floor: run
## the burn through it and you hold one swap of any two cold sections (Tim,
## 17 Dec 2026), for when the layout itself won't let you out.
##
## Differences from the JS engine, all deliberate:
## - A shift is one floor. A flame-out ends the shift with partial credit
##   (gauge share), not a fresh floor.
## - Difficulty comes from `grade` (BurnCurve): a long, gentle curve.
## - Time moves only in whole fixed steps (STEP), so the authority replays
##   exactly what the client played. The log is [["s", n], ["r", cell],
##   ["d", 1|0], ["w", a, b], ...].
## - The same RNG (mulberry32) as the JS engine.
##
## Sides: 0 north, 1 east, 2 south, 3 west. Cells are numbered row by row.

const MASK := 0xffffffff
const STEP := 1.0 / 60.0
const DX := [0, 1, 0, -1]
const DY := [-1, 0, 1, 0]

const CFG := {
	"w": 7, "h": 7,   # 7x7 at 23 px (Tim, 14 Dec 2026)
	"dash_x": 4.5, "dash_lo": 3.0, "dash_hi": 6.0,
	"dash_step": 4, "mult_max": 5, "dash_need": 3, "dash_keep": 1,
	"crumbs": 3, "crumb_v": 5, "cross_v": 5,
	"w_i": 0.26, "w_l": 0.50, "w_x": 0.24, "w_d": 0.12,
	"rim_i": 0.3,   # most straights on the rim (not corners); BurnCurve ramps it in
	"swap_gap": 10,   # sections run after a swap is used before the next token is dealt
}

# --- state -------------------------------------------------------------------
var w := 7
var h := 8
var rs := 1
var grade := 1
var p := {}                # this floor's parameters (BurnCurve.params)
var cells: Array = []      # {k, r, bolt, used, crumb, swap?}; k in I L X D S # E
var run := {}              # {c, from, to, p}
var trail: Array = []      # [{c, from, to, ci}]
var trail_max := 18
var state := "wait"        # wait, play, hold (a breaker tripped), won, lost
var breakers := 1          # dead ends forgiven this shift (Codex, 13 Dec)
var tripped := 0
var lead := 4.0
var dash := false
var dash_n := 0
var hang := 0.0
var credit := 0
var goal := 40
var score := 0
var t := 0.0               # seconds of play (after the wait)
var steps := 0             # fixed steps taken, wait included
var why := ""              # how it ended: "" | "won" | wall | stone | trail | turned | port
var port := -1             # the exhaust port's cell
var no_crumbs := false
var no_fresh := false
var swaps := 0             # swaps held (at most one)
var swap_due := -1         # sections until the next swap token is dealt; -1 none due
var stats := {"tiles": 0, "crumbs": 0, "crossings": 0, "best_dash": 0, "dashes": 0, "taps": 0, "mult": 1, "swaps": 0}

static func opp(d: int) -> int:
	return (d + 2) & 3

static func create(seed: int, grade_: int) -> Burn:
	var s := Burn.new()
	s.rs = (seed & MASK) if seed != 0 else 1
	s.grade = maxi(1, grade_)
	s.p = BurnCurve.params(s.grade)
	s.w = CFG.w
	s.h = CFG.h
	s.goal = int(s.p.goal)
	s.lead = float(s.p.lead)
	s.trail_max = int(s.p.trail)
	s.breakers = int(s.p.breakers)
	# a fair opening: redeal (from the same seed's stream) a floor whose start
	# can't run a few sections whatever you do
	for i in 6:
		s._deal()
		var pl := BurnBots.plan(s, {"depth": 5, "crumb_w": 0.0, "alive_w": 0.0})
		if not pl.is_empty() and not pl.dead:
			break
	return s

## A floor laid out by hand, for tests and the how-to. rows: strings of
## tiles separated by spaces: I0 I1 L0..L3 X D0 D1 S0..S3 #, with * for a
## fuel cell, b for a bolt and w for a swap token.
static func custom(rows: Array, speed := 0.7, goal_ := 1000000, lead_ := 1.0) -> Burn:
	var s := Burn.new()
	s.p = BurnCurve.params(1)
	s.p.speed = speed
	s.h = rows.size()
	var first: PackedStringArray = String(rows[0]).strip_edges().split(" ", false)
	s.w = first.size()
	s.goal = goal_
	s.lead = lead_
	s.trail_max = 999
	s.no_crumbs = true
	s.no_fresh = true
	for y in s.h:
		var parts: PackedStringArray = String(rows[y]).strip_edges().split(" ", false)
		for x in s.w:
			var tok: String = parts[x]
			var k := tok[0]
			var r := int(tok[1]) if tok.length() > 1 and tok[1].is_valid_int() else 0
			var tile := {"k": k, "r": r, "bolt": 1 if tok.find("b") > 0 else 0, "used": 0, "crumb": 1 if tok.find("*") > 0 else 0,
				"swap": 1 if tok.find("w") > 0 else 0}
			if k == "E":
				s.port = y * s.w + x
			if k == "S":
				tile.used = 1
				s.run = {"c": y * s.w + x, "from": -1, "to": r, "p": 0.5}
				s.trail.append({"c": y * s.w + x, "from": -1, "to": r, "ci": 0})
			s.cells.append(tile)
	return s

# --- rng -----------------------------------------------------------------------
func rnd() -> float:
	rs = (rs + 0x6D2B79F5) & MASK
	var a := _imul(rs ^ (rs >> 15), 1 | rs)
	a = ((a + _imul(a ^ (a >> 7), 61 | a)) & MASK) ^ a
	return float((a ^ (a >> 14)) & MASK) / 4294967296.0

static func _imul(a: int, b: int) -> int:
	return ((a & MASK) * (b & MASK)) & MASK

func _ri(n: int) -> int:
	return int(floor(rnd() * n))

# --- tiles -----------------------------------------------------------------------
## The channels of a tile: pairs of sides.
static func chans(k: String, r: int) -> Array:
	r &= 3
	match k:
		"I": return [[1, 3]] if r & 1 else [[0, 2]]
		"L": return [[r, (r + 1) & 3]]
		"X": return [[0, 2], [1, 3]]
		"D": return [[1, 2], [3, 0]] if r & 1 else [[0, 1], [2, 3]]
	return []

## How many different ways a tile can sit; 0 if turning it changes nothing.
static func turns(k: String) -> int:
	return 4 if k == "L" else (2 if k == "I" or k == "D" else 0)

## The way through tile `tile` for a burn coming in at `side`, given which
## channels are taken (mask), or {} if none.
static func way_in(tile: Dictionary, side: int, mask: int, r := -1) -> Dictionary:
	var ch := chans(tile.k, tile.r if r < 0 else r)
	for i in ch.size():
		if (mask >> i) & 1:
			continue
		if ch[i][0] == side:
			return {"ci": i, "out": ch[i][1]}
		if ch[i][1] == side:
			return {"ci": i, "out": ch[i][0]}
	return {}

func nb(c: int, d: int) -> int:
	var x: int = c % w + DX[d]
	var y: int = c / w + DY[d]
	return -1 if x < 0 or y < 0 or x >= w or y >= h else y * w + x

static func can_turn(tile: Dictionary) -> bool:
	return not tile.used and not tile.bolt and turns(tile.k) > 0

static func taps_to(tile: Dictionary, r: int) -> int:
	var n := turns(tile.k)
	return ((r - tile.r) % n + n) % n if n else 0

# --- the deal ---------------------------------------------------------------------
func _deal_tile(c: int, plain := false) -> Dictionary:
	var x := c % w
	var y := c / w
	var side_x := x == 0 or x == w - 1
	var side_y := y == 0 or y == h - 1
	var k := "L"
	if side_x and side_y:
		pass   # corners are bends, so the wall can always be turned away from
	elif side_x or side_y:
		# the rim is mostly bends, with some straights so the burn can run
		# along the hull (Tim, 14 Dec 2026). A rim straight is dealt lying
		# along the hull; it's a wall to a burn coming at it from inside.
		if rnd() < float(p.get("rim_i", CFG.rim_i)):
			return {"k": "I", "r": 0 if side_x else 1, "bolt": 0, "used": 0, "crumb": 0}
	else:
		var wx: float = 0.0 if plain else CFG.w_x
		var wd: float = 0.0 if plain else float(p.w_d)
		var u: float = rnd() * (CFG.w_i + CFG.w_l + wx + wd)
		k = "I" if u < CFG.w_i else ("L" if u < CFG.w_i + CFG.w_l else ("X" if u < CFG.w_i + CFG.w_l + wx else "D"))
	return {"k": k, "r": _ri(4), "bolt": 0, "used": 0, "crumb": 0}

func _deal() -> void:
	cells = []
	for c in w * h:
		cells.append(_deal_tile(c))
	# the start: away from the edge, with three tiles in front of it
	var sc := -1
	var sd := 0
	var tries := 0
	while tries < 400:
		tries += 1
		var x := 1 + _ri(w - 2)
		var y := 2 + _ri(h - 4)
		sd = _ri(4)
		var x3: int = x + 3 * DX[sd]
		var y3: int = y + 3 * DY[sd]
		if x3 < 0 or y3 < 0 or x3 >= w or y3 >= h:
			continue
		sc = y * w + x
		break
	if sc < 0:
		sc = (h / 2) * w + 1
		sd = 1
	cells[sc] = {"k": "S", "r": sd, "bolt": 0, "used": 1, "crumb": 0}
	var a1 := nb(sc, sd)
	var a2 := nb(a1, sd)
	_place_port(sc, a1, a2)
	# a gentle start (low grades): the first section in front already joins
	if int(p.get("joined", 0)) > 0 and a1 >= 0:
		var t1: Dictionary = cells[a1]
		if t1.k == "L" or t1.k == "I":
			for r in 4:
				if not way_in(t1, opp(sd), 0, r).is_empty():
					t1.r = r
					break
	# bolts: away from the rim, never on the two in front of the start, never two together
	var made := 0
	tries = 0
	while made < int(p.bolts) and tries < 300:
		tries += 1
		var c := _ri(w * h)
		var x := c % w
		var y := c / w
		if x == 0 or y == 0 or x == w - 1 or y == h - 1 or c == a1 or c == a2:
			continue
		var bt: Dictionary = cells[c]
		var ok: bool = bt.k != "S" and bt.k != "X" and bt.k != "E" and not bt.bolt
		for d in 4:
			var n := nb(c, d)
			if ok and n >= 0 and cells[n].bolt:
				ok = false
		if not ok:
			continue
		bt.bolt = 1
		made += 1
	# stones: never beside the start or in front of it, never in a corner, never two together
	made = 0
	tries = 0
	while made < int(p.stones) and tries < 300:
		tries += 1
		var c := _ri(w * h)
		var x := c % w
		var y := c / w
		if (x == 0 or x == w - 1) and (y == 0 or y == h - 1):
			continue
		if cells[c].k == "S" or cells[c].k == "#" or cells[c].k == "E" or c == a1 or c == a2:
			continue
		var ok: bool = absi(x - sc % w) + absi(y - sc / w) > 1
		for d in 4:
			var n := nb(c, d)
			if ok and n >= 0 and cells[n].k == "#":
				ok = false
		if not ok:
			continue
		cells[c] = {"k": "#", "r": 0, "bolt": 0, "used": 0, "crumb": 0}
		made += 1
	run = {"c": sc, "from": -1, "to": sd, "p": 0.5}
	trail = [{"c": sc, "from": -1, "to": sd, "ci": 0}]
	for i in CFG.crumbs:
		_place_crumb(null)
	if int(p.get("swaps", 0)) > 0:
		_place_swap(null)

## The exhaust port: a rim cell (not a corner), well away from the start.
## It faces into the floor; the burn can come in from any side.
func _place_port(sc: int, a1: int, a2: int) -> void:
	var opts := []
	var far := 0
	for c in w * h:
		var x := c % w
		var y := c / w
		var rim := x == 0 or y == 0 or x == w - 1 or y == h - 1
		var corner := (x == 0 or x == w - 1) and (y == 0 or y == h - 1)
		if not rim or corner or c == a1 or c == a2:
			continue
		var d: int = absi(x - sc % w) + absi(y - sc / w)
		far = maxi(far, d)
		opts.append([c, d])
	var need := mini(int(p.get("port_far", 5)), far)
	var ok := opts.filter(func(o): return o[1] >= need)
	var c: int = ok[_ri(ok.size())][0]
	var x := c % w
	var y := c / w
	var face := 2 if y == 0 else (0 if y == h - 1 else (1 if x == 0 else 3))
	cells[c] = {"k": "E", "r": face, "bolt": 0, "used": 0, "crumb": 0}
	port = c

## The port is open once the gauge is full.
func port_open() -> bool:
	return credit >= goal

func _place_crumb(ev) -> void:
	if no_crumbs:
		return
	var opts := []
	var rx: int = run.c % w
	var ry: int = run.c / w
	for c in cells.size():
		var tile: Dictionary = cells[c]
		if tile.k == "S" or tile.k == "#" or tile.k == "E" or tile.used or tile.crumb:
			continue
		if absi(c % w - rx) + absi(c / w - ry) < 3:
			continue
		opts.append(c)
	if opts.is_empty():
		return
	var pick: int = opts[_ri(opts.size())]
	cells[pick].crumb = 1
	if ev != null:
		ev.append({"t": "crumb_new", "c": pick})

## The swap token: one at a time, on a cold section that can be run, away
## from the burn and off the fuel cells.
func _place_swap(ev) -> void:
	var opts := []
	var rx: int = run.c % w
	var ry: int = run.c / w
	for c in cells.size():
		var tile: Dictionary = cells[c]
		if tile.k == "S" or tile.k == "#" or tile.k == "E" or tile.used or tile.crumb or tile.get("swap", 0):
			continue
		if absi(c % w - rx) + absi(c / w - ry) < 3:
			continue
		opts.append(c)
	if opts.is_empty():
		return
	var pick: int = opts[_ri(opts.size())]
	cells[pick].swap = 1
	if ev != null:
		ev.append({"t": "swap_new", "c": pick})

## A section a swap can move: a cold pipe (bolted or not). Not the start, a
## socket, the port, slag, or anything the burn is in.
static func can_swap(tile: Dictionary) -> bool:
	return not tile.used and (tile.k == "I" or tile.k == "L" or tile.k == "X" or tile.k == "D")

# --- reading the conduit -------------------------------------------------------------
## Where the burn will go as the conduit lies now: the tiles ahead in order,
## and what stops it.
func route(max_n := 99) -> Dictionary:
	var out := []
	var over := {}
	var c: int = run.c
	var to: int = run.to
	var end := {}
	while out.size() < max_n:
		var n := nb(c, to)
		if n < 0:
			end = {"why": "wall", "c": -1, "from": c, "dir": to}
			break
		var tile: Dictionary = cells[n]
		if tile.k == "E":
			# every section feeds at least 1, so it'll be open if enough lie between
			var opens := credit + out.size() >= goal
			end = {"why": "port" if opens else "shut", "c": n, "from": c, "dir": to}
			break
		var mask: int = int(tile.used) | int(over.get(n, 0))
		var wv := way_in(tile, opp(to), mask)
		if wv.is_empty():
			var y := "stone" if tile.k == "#" else ("trail" if (mask or tile.k == "S") else "turned")
			end = {"why": y, "c": n, "from": c, "dir": to}
			break
		out.append({"c": n, "from": opp(to), "to": wv.out, "ci": wv.ci})
		over[n] = int(over.get(n, 0)) | (1 << wv.ci)
		c = n
		to = wv.out
	return {"tiles": out, "end": end}

## What the burn is heading for and the last tile that can still change it.
## slack: how many joined tiles ahead it can enter before that tile must be
## set. kind: open, mend (stops at a tile that only needs turning), steer (runs
## into a wall, stone or trail; c is the last bend to turn off at), doomed.
func fate(r := {}) -> Dictionary:
	if r.is_empty():
		r = route()
	var tiles: Array = r.tiles
	var n := tiles.size()
	var e: Dictionary = r.end
	if e.is_empty():
		return {"slack": n, "c": -1, "kind": "open", "len": n}
	if e.why == "port":
		return {"slack": n + 99, "c": e.c, "kind": "home", "len": n + 1}
	if e.why == "turned" and can_turn(cells[e.c]):
		return {"slack": n, "c": e.c, "kind": "mend", "len": n}
	for j in range(n - 1, -1, -1):
		var tile: Dictionary = cells[tiles[j].c]
		if not can_turn(tile) or tile.k == "I":
			continue
		var i := 0
		while i < j and tiles[i].c != tiles[j].c:
			i += 1
		return {"slack": i, "c": tiles[j].c, "kind": "steer", "len": n}
	return {"slack": 0, "c": -1, "kind": "doomed", "len": n}

# --- actions ---------------------------------------------------------------------------
## Turn a tile a quarter turn clockwise. {ok, why}.
func rotate(c: int) -> Dictionary:
	if c < 0 or c >= cells.size() or not live():
		return {"ok": false, "why": ""}
	var tile: Dictionary = cells[c]
	if tile.k == "#":
		return {"ok": false, "why": "Slag"}
	if tile.k == "E":
		return {"ok": false, "why": "Exhaust port" if port_open() else "Port opens when the drive is full"}
	if tile.k == "S":
		if c != int(run.c) or (state != "wait" and state != "hold"):
			return {"ok": false, "why": "Lit"}
		var d := _aim(int(tile.r), 1)
		if d < 0:
			return {"ok": false, "why": ""}
		tile.r = d
		run.to = d
		trail[trail.size() - 1].to = d
		stats.taps += 1
		return {"ok": true}
	if tile.used:
		return {"ok": false, "why": "Running hot"}
	if tile.bolt:
		return {"ok": false, "why": "Bolted"}
	if tile.k == "X":
		return {"ok": false, "why": "A cross goes both ways"}
	tile.r = (int(tile.r) + 1) & 3
	stats.taps += 1
	return {"ok": true}

## Spend the swap held: sections a and b trade places, each keeping its turn,
## its bolt and anything lying on it. {ok, why}.
func swap(a: int, b: int) -> Dictionary:
	if not live() or a < 0 or b < 0 or a >= cells.size() or b >= cells.size() or a == b:
		return {"ok": false, "why": ""}
	if swaps <= 0:
		return {"ok": false, "why": "No swap held"}
	for c in [a, b]:
		if not can_swap(cells[c]):
			return {"ok": false, "why": no_swap_why(cells[c])}
	var ta: Dictionary = cells[a]
	cells[a] = cells[b]
	cells[b] = ta
	swaps -= 1
	stats.swaps += 1
	swap_due = int(CFG.swap_gap)
	return {"ok": true}

func no_swap_why(tile: Dictionary) -> String:
	if tile.k == "#":
		return "Slag won't move"
	if tile.k == "E":
		return "The port won't move"
	if tile.k == "S":
		return "Lit"
	return "Running hot"

## Start a boost (or, while the burn is still waiting, light it now). Off
## ends a boost early. Returns go, on, off, short or "".
func boost(on: bool) -> String:
	if state == "wait" or state == "hold":
		if on:
			lead = 0.0
		return "go" if on else ""
	if state != "play":
		return ""
	if not on:
		if dash:
			dash = false
			return "off"
		return ""
	if dash:
		return "on"
	if int(fate().slack) < CFG.dash_need:
		return "short"
	dash = true
	dash_n = 0
	stats.dashes += 1
	return "on"

func mult() -> int:
	return mini(CFG.mult_max, 1 + dash_n / CFG.dash_step) if dash else 1

func dash_speed() -> float:
	return clampf(float(p.speed) * CFG.dash_x, CFG.dash_lo, CFG.dash_hi)

## Advance n fixed steps. Returns the events.
func advance(n: int) -> Array:
	var ev := []
	for i in n:
		if not live():
			break
		_step(ev)
	return ev

## Still running: waiting to light, burning, or held by a tripped breaker.
func live() -> bool:
	return state == "wait" or state == "play" or state == "hold"

func over() -> bool:
	return state == "won" or state == "lost"

func cleared() -> bool:
	return state == "won"

## How much of the job got done: 1 if the burn made the port; a full gauge
## that never got there counts 90%.
func share() -> float:
	if state == "won":
		return 1.0
	return 0.9 * clampf(float(credit) / maxf(1.0, goal), 0.0, 1.0)

## The gauge alone, 0..1 (for the instrument).
func gauge() -> float:
	return clampf(float(credit) / maxf(1.0, goal), 0.0, 1.0)

## How far ahead of a walking pace the drive was lit, 0..1. Used like
## Shunt's spare charge (rating and the ship's spare bonus).
func spare_share() -> float:
	if state != "won":
		return 0.0
	var par := float(goal + int(p.get("port_far", 4))) / float(p.speed)   # plus the run to the port
	# walking the whole floor with a little boosting is a tight clear (0);
	# boosting most of it is clearly beating the grade (>= 0.5 moves the
	# rating a whole grade, StationSkill)
	var v := clampf((1.0 - t / par - 0.4) / 0.6, 0.0, 1.0)
	# a breaker saved you: that's a pass, not cruising
	return minf(v, 0.2) if tripped > 0 else v

func _step(ev: Array) -> void:
	steps += 1
	if state == "wait" or state == "hold":
		lead -= STEP
		if lead <= 0.0:
			lead = 0.0
			state = "play"
			ev.append({"t": "go"})
		return
	t += STEP
	run.p = float(run.p) + (dash_speed() if dash else float(p.speed)) * STEP
	while float(run.p) >= 1.0 and state == "play":
		var n := nb(run.c, run.to)
		var tile = cells[n] if n >= 0 else null
		if tile != null and tile.k == "E" and port_open():
			# out through the exhaust: the drive is lit
			run.p = 1.0
			run.from = opp(run.to)
			run.c = n
			stats.tiles += 1
			state = "won"
			why = "won"
			dash = false
			ev.append({"t": "enter", "c": n, "from": run.from, "to": run.from, "gain": 0, "mult": 1,
				"crumb": false, "crossing": false, "dash_n": 0})
			ev.append({"t": "win"})
			return
		var wv := way_in(tile, opp(run.to), int(tile.used)) if tile != null else {}
		if wv.is_empty():
			hang += STEP
			run.p = 1.0
			if dash:
				dash = false
				ev.append({"t": "dash_end", "n": dash_n})
			if hang >= float(p.grace):
				var y := "wall" if n < 0 else ("stone" if tile.k == "#" else ("port" if tile.k == "E" else ("trail" if (tile.used or tile.k == "S") else "turned")))
				if breakers > 0 and _trip():
					ev.append({"t": "trip", "c": run.c, "why": y, "dir": run.to, "block": n})
					return
				state = "lost"
				why = y
				ev.append({"t": "crash", "c": run.c, "dir": run.to, "block": n, "why": why})
			return
		hang = 0.0
		var m := mult()
		var crossing: bool = int(tile.used) != 0
		var crumb: bool = int(tile.crumb) == 1
		tile.used = int(tile.used) | (1 << int(wv.ci))
		var gain: int = m + (CFG.crumb_v if crumb else 0) + (CFG.cross_v if crossing else 0)
		if dash:
			dash_n += 1
			stats.best_dash = maxi(stats.best_dash, dash_n)
			stats.mult = maxi(stats.mult, m)
		credit += gain
		score += gain * 10
		stats.tiles += 1
		if crossing:
			stats.crossings += 1
		run.p = float(run.p) - 1.0
		run.from = opp(run.to)
		run.c = n
		run.to = wv.out
		trail.append({"c": n, "from": run.from, "to": run.to, "ci": wv.ci})
		while trail.size() > trail_max:   # the oldest trail lets go; its floor is relaid
			var old: Dictionary = trail.pop_front()
			var ot: Dictionary = cells[old.c]
			ot.used = int(ot.used) & ~(1 << int(old.ci))
			if ot.used:
				continue
			if ot.k == "X" or ot.k == "D":
				ev.append({"t": "free", "c": old.c})
				continue
			if not no_fresh:
				cells[old.c] = _deal_tile(old.c, true)
			elif ot.k == "S":
				ot.used = 1
			ev.append({"t": "fresh", "c": old.c})
		ev.append({"t": "enter", "c": n, "from": run.from, "to": run.to, "gain": gain, "mult": m,
			"crumb": crumb, "crossing": crossing, "dash_n": dash_n if dash else 0})
		if crumb:
			cells[n].crumb = 0
			stats.crumbs += 1
			_place_crumb(ev)
		if cells[n].get("swap", 0):
			cells[n].swap = 0
			swaps = mini(1, swaps + 1)
			ev.append({"t": "swap_got", "c": n})
		if swap_due > 0:
			swap_due -= 1
			if swap_due == 0:
				swap_due = -1
				_place_swap(ev)
		if credit >= goal and credit - gain < goal:
			ev.append({"t": "full"})
	# a boost ends by itself short of the last tile that can still be turned
	if dash and int(fate().slack) <= CFG.dash_keep:
		dash = false
		ev.append({"t": "dash_end", "n": dash_n})

## A breaker trips at a dead end (Codex's rebuttal, 13 Dec 2026: one
## recovery a shift so a single misread doesn't throw it away). The burn
## pools in the section it's in, which becomes a socket like the start: it
## holds for a few seconds, the socket can be tapped to aim it, and it goes
## again (or at once with GO). Earned gauge is kept; a boost is lost. False
## if there's no way out of the socket at all.
func _trip() -> bool:
	var c: int = run.c
	var d := _aim(int(run.to), 0)
	if d < 0:
		return false
	breakers -= 1
	tripped += 1
	var tile: Dictionary = cells[c]
	# the socket keeps the channels the trail holds in this section (two, if
	# the burn had crossed here before), so they let go as the trail does
	cells[c] = {"k": "S", "r": d, "bolt": 0, "used": int(tile.used), "crumb": 0, "was": tile.k}
	run = {"c": c, "from": -1, "to": d, "p": 0.5}
	trail[trail.size() - 1].to = d
	state = "hold"
	lead = float(p.hold)
	hang = 0.0
	dash = false
	return true

## The next way a socket at the burn can face, turning clockwise from `from`
## (step 0 includes `from` itself): one with an open way in if there is one,
## else any side that isn't the rim or slag. -1 if none.
func _aim(from: int, first: int) -> int:
	var c: int = run.c
	var fallback := -1
	for i in range(first, first + 4):
		var d := (from + i) & 3
		var n := nb(c, d)
		if n < 0 or cells[n].k == "#":
			continue
		if first == 1:
			return d   # a tap: just the next side that has a cell
		if not way_in(cells[n], opp(d), int(cells[n].used)).is_empty() or Burn.can_turn(cells[n]):
			return d
		if fallback < 0:
			fallback = d
	return fallback

## Seconds left to turn the tile fate() names, at a walk.
func time_left(f := {}) -> float:
	if f.is_empty():
		f = fate()
	var base := (lead if state == "wait" or state == "hold" else 0.0) + maxf(0.0, (1.0 - float(run.p)) + float(f.slack)) / float(p.speed)
	return base + (float(p.grace) - hang if f.kind == "mend" else 0.0)

## Open tiles left (not run, not stone, not start).
func open_tiles() -> int:
	var n := 0
	for tile in cells:
		if not tile.used and tile.k != "#" and tile.k != "S" and tile.k != "E":
			n += 1
	return n

## Where the burn is inside a tile: p from 0 (way in) to 1 (way out), in
## the tile's own unit square. Returns Vector3(x, y, heading).
static func spot(from: int, to: int, q: float) -> Vector3:
	var bx: float = 0.5 + 0.5 * DX[to]
	var by: float = 0.5 + 0.5 * DY[to]
	if from < 0:
		var k := maxf(0.0, (q - 0.5) * 2.0)
		return Vector3(0.5 + (bx - 0.5) * k, 0.5 + (by - 0.5) * k, atan2(DY[to], DX[to]))
	var ax: float = 0.5 + 0.5 * DX[from]
	var ay: float = 0.5 + 0.5 * DY[from]
	if to == opp(from):
		return Vector3(ax + (bx - ax) * q, ay + (by - ay) * q, atan2(DY[to], DX[to]))
	var cx: float = 0.5 + 0.5 * (DX[from] + DX[to])
	var cy: float = 0.5 + 0.5 * (DY[from] + DY[to])
	var a0 := atan2(ay - cy, ax - cx)
	var a1 := atan2(by - cy, bx - cx)
	var da := a1 - a0
	if da > PI:
		da -= TAU
	if da < -PI:
		da += TAU
	var a := a0 + da * q
	return Vector3(cx + 0.5 * cos(a), cy + 0.5 * sin(a), a + (PI / 2 if da > 0 else -PI / 2))

func clone() -> Burn:
	var s := Burn.new()
	for k in ["w", "h", "rs", "grade", "trail_max", "state", "breakers", "tripped", "lead", "dash", "dash_n", "hang", "credit",
			"goal", "score", "t", "steps", "why", "no_crumbs", "no_fresh", "port", "swaps", "swap_due"]:
		s.set(k, get(k))
	s.p = p
	s.cells = []
	for c in cells:
		s.cells.append(c.duplicate())
	s.run = run.duplicate()
	s.trail = trail.duplicate(true)
	s.stats = stats.duplicate()
	return s
