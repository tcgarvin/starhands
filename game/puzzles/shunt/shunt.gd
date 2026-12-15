class_name Shunt
extends RefCounted
## Shunt: the Electrical station's puzzle. A port of Tim's Shunt engine
## (version 3, knowledge/claude/shunt-engine.js) to GDScript. Pure rules, no
## nodes, seeded and deterministic, so shifts can be replayed and checked.
##
## The board is always full. You hold one tile. Push it into any row or column
## from either end: the line moves one step and the tile that falls out of the
## far end is your next tile. Four or more of a colour touching pop. What is
## above falls, and that can pop again (a chain). New tiles only arrive after
## the chain is over, and never arrive as a pop. Pops light the dark cells under
## them; light every dark cell and the panel is restored. Each push costs one
## charge, and so does dawdling (the clock takes one every `think` seconds).
##
## Differences from the JS engine, all deliberate:
## - A shift is one panel: clearing it ends the shift (`cleared`), no next deal.
## - Difficulty comes from `grade` (ShuntCurve), a much longer, gentler curve
##   than the old per-level ramp (Tim, 13 Dec 2026).
## - The same RNG (mulberry32) as the JS engine, so seeds mean the same thing.

## Lit share from which a pop also lights the dark sockets edge to edge with
## it (1.0 = never). A static var so the sims can compare settings.
static var arc_from := 0.75

const STONE := -1
const SPECIAL := -2
const MASK := 0xffffffff

const CFG := {
	"w": 6, "h": 6,
	"need": 4,
	"max_pushes": 30,
	"chain_push": 1,
	"chain_mult": 2,
	"surge_from": 3,
	"spill_points": 100,
	"big_pop": 7,
	"wave_points": 10,
	"lit_points": 20,
	"level_points": 300,
	"spare_points": 40,
	"weight": {"star": 3, "bolt": 2, "cell": 2},
	"max_specials": 2,
	"spawn_chance": 0.12,
	"anchor_chance": 0.07,
	"fire_wave": 1,
	"star_lights": true,   # a star popping in place lights the cells it sweeps
	"cell_charge": 3,
	"anchor_points": 400,
	"anchor_charge": 2,
}

# --- state -------------------------------------------------------------------
var w := 6
var h := 6
var rs := 1               # RNG state, u32
var ids := 0
var grade := 1
var p := {}               # this panel's parameters (ShuntCurve.params)
var g: Array = []         # w*h tiles: null or {id, c, k?, sc?}
var dark: Array = []      # w*h bools
var left := 0             # dark cells remaining
var hand := {}
var pushes := 0           # charge
var start_pushes := 0
var score := 0
var turn := 0
var over := false
var cleared := false
var why := ""
var best_chain := 0
var popped := 0
var fired := {"star": 0, "bolt": 0, "cell": 0}
var landed := 0
var anchored := 0
var due = null            # queued special kind, or null
var anchor_due := false
var last := {}

static func create(seed: int, grade_: int) -> Shunt:
	var s := Shunt.new()
	s.rs = (seed & MASK) if seed != 0 else 1
	s.grade = maxi(1, grade_)
	s._deal()
	return s

# --- rng (mulberry32, bit-exact with the JS engine) ----------------------------
static func _imul(a: int, b: int) -> int:
	a &= MASK
	b &= MASK
	return ((a & 0xffff) * b + ((((a >> 16) * b) & 0xffff) << 16)) & MASK

func rnd() -> float:
	rs = (rs + 0x6D2B79F5) & MASK
	var t := _imul(rs ^ (rs >> 15), 1 | rs)
	t = ((t + _imul(t ^ (t >> 7), 61 | t)) & MASK) ^ t
	return float((t ^ (t >> 14)) & MASK) / 4294967296.0

func _rint(n: int) -> int:
	return int(floor(rnd() * n))

# --- board helpers -------------------------------------------------------------
static func is_power(t) -> bool:
	return t != null and t.get("k", "") in ["star", "bolt", "cell"]

static func is_star(t) -> bool:
	return t != null and t.get("k", "") == "star"

static func is_anchor(t) -> bool:
	return t != null and t.c == SPECIAL and t.k == "anchor"

## Size of the same-colour group containing cell i. Fills `out` if given.
func group(i: int, out = null) -> int:
	var col: int = g[i].c if g[i] != null else -9
	if col < 0:
		return 0
	var mark := PackedByteArray()
	mark.resize(w * h)
	mark[i] = 1
	var stack := [i]
	var n := 0
	while not stack.is_empty():
		var j: int = stack.pop_back()
		n += 1
		if out != null:
			out.append(j)
		var x := j % w
		var y := j / w
		for k in [j - 1 if x > 0 else -1, j + 1 if x < w - 1 else -1, j - w if y > 0 else -1, j + w if y < h - 1 else -1]:
			if k >= 0 and not mark[k] and g[k] != null and g[k].c == col:
				mark[k] = 1
				stack.append(k)
	return n

func _count(test: Callable) -> int:
	var n := 0
	for t in g:
		if test.call(t):
			n += 1
	return n

func _pick_kind(kinds: Array) -> String:
	var tot := 0
	for k in kinds:
		tot += CFG.weight[k]
	var r := rnd() * tot
	for k in kinds:
		r -= CFG.weight[k]
		if r < 0:
			return k
	return kinds[0]

func _make_special(kind: String, colours := 0) -> Dictionary:
	ids += 1
	var t := {"id": ids, "c": SPECIAL, "k": kind}
	if kind == "star":
		t.sc = _rint(colours)
		t.c = t.sc       # a star is a part of its colour too, and matches like one
	return t

## Give the star at cell i a colour that does not complete a pop where it sits
## (stars match now, so a fresh one must not arrive as a pop).
func _settle_star(i: int, colours: int) -> void:
	var start := _rint(colours)
	for k in colours:
		var col := (start + k) % colours
		g[i].c = col
		g[i].sc = col
		if group(i) < CFG.need:
			return

## Fill every empty cell, bottom row first, with a colour that does not
## complete a pop. Queued specials take an inland cell; a queued anchor the top row.
func _refill(colours: int, born = null) -> void:
	var need: int = CFG.need
	if due != null or anchor_due:
		var empty := []
		for i in w * h:
			if g[i] == null:
				empty.append(i)
		if anchor_due:
			var top := empty.filter(func(i): return i < w and i % w > 0 and i % w < w - 1)
			if top.is_empty():
				top = empty.filter(func(i): return i < w)
			if not top.is_empty():
				var i: int = top[_rint(top.size())]
				g[i] = _make_special("anchor")
				anchor_due = false
				anchored += 1
				if born != null:
					born.append(i)
		if due != null:
			var inland := empty.filter(func(i): return g[i] == null and i % w > 0 and i % w < w - 1 and i >= w and i < w * (h - 1))
			if not inland.is_empty():
				var i: int = inland[_rint(inland.size())]
				g[i] = _make_special(due, colours)
				if is_star(g[i]):
					_settle_star(i, colours)
				due = null
				if born != null:
					born.append(i)
	for r in range(h - 1, -1, -1):
		for c in w:
			var i := r * w + c
			if g[i] != null:
				continue
			var order := range(colours)
			for k in range(colours - 1, 0, -1):
				var j := _rint(k + 1)
				var tmp = order[k]
				order[k] = order[j]
				order[j] = tmp
			var best: int = order[0]
			var best_n := 1000000000
			for k in order:
				g[i] = {"id": 0, "c": k}
				var n := group(i)
				if n < need:
					best = k
					best_n = n
					break
				if n < best_n:
					best_n = n
					best = k
			ids += 1
			g[i] = {"id": ids, "c": best}
			if born != null:
				born.append(i)

func _deal() -> void:
	p = ShuntCurve.params(grade, self)
	g = []
	g.resize(w * h)
	_refill(p.colours)
	var st := 0
	var guard := 0
	while st < p.stones and guard < 400:
		guard += 1
		var i := w + _rint(w * (h - 1))
		if g[i].c >= 0:
			g[i].c = STONE
			st += 1
	due = null
	anchor_due = false
	var n := 0
	guard = 0
	while n < p.dealt and guard < 400:
		guard += 1
		var i := (1 + _rint(h - 2)) * w + 1 + _rint(w - 2)
		if g[i].c < 0:
			continue
		var kind: String = p.fresh if (n == 0 and p.fresh != "" and p.fresh != "anchor") else _pick_kind(p.kinds)
		g[i] = _make_special(kind, p.colours)
		if is_star(g[i]):
			_settle_star(i, p.colours)
		n += 1
	if p.fresh == "anchor":
		g[1 + _rint(w - 2)] = _make_special("anchor")
		anchored += 1
	dark = ShuntCurve.dark_cells(p.pattern, w, h)
	left = dark.count(true)
	ids += 1
	hand = {"id": ids, "c": _rint(p.colours)}
	pushes = mini(CFG.max_pushes, p.charge)
	start_pushes = pushes

# --- moves -----------------------------------------------------------------------
## A move is {axis: "r"|"c", i, dir}. dir +1 pushes right/down (your tile goes in
## at the left/top), -1 pushes left/up.
func all_moves() -> Array:
	var out := []
	for i in h:
		out.append({"axis": "r", "i": i, "dir": 1})
		out.append({"axis": "r", "i": i, "dir": -1})
	for i in w:
		out.append({"axis": "c", "i": i, "dir": 1})
		out.append({"axis": "c", "i": i, "dir": -1})
	return out.filter(func(m): return not locked(m))

func locked(m: Dictionary) -> bool:
	var n := w if m.axis == "r" else h
	for k in n:
		if is_anchor(g[m.i * w + k if m.axis == "r" else k * w + m.i]):
			return true
	return false

func line_cells(m: Dictionary) -> Array:
	var n := w if m.axis == "r" else h
	var out := []
	for k in n:
		out.append(m.i * w + k if m.axis == "r" else k * w + m.i)
	if m.dir < 0:
		out.reverse()
	return out

func _shove(m: Dictionary) -> Array:
	var cells := line_cells(m)
	var out = g[cells[-1]]
	for k in range(cells.size() - 1, 0, -1):
		g[cells[k]] = g[cells[k - 1]]
	g[cells[0]] = hand
	hand = out
	return cells

func _popping():
	var mark := PackedByteArray()
	mark.resize(w * h)
	var cells := []
	for i in w * h:
		if mark[i] or g[i] == null or g[i].c < 0:
			continue
		var grp := []
		group(i, grp)
		for j in grp:
			mark[j] = 1
		if grp.size() >= CFG.need:
			cells.append_array(grp)
	if cells.is_empty():
		return null
	var is_pop := PackedByteArray()
	is_pop.resize(w * h)
	for j in cells:
		is_pop[j] = 1
	var stones := []
	for j in cells:
		var x: int = j % w
		var y: int = j / w
		for k in [j - 1 if x > 0 else -1, j + 1 if x < w - 1 else -1, j - w if y > 0 else -1, j + w if y < h - 1 else -1]:
			if k >= 0 and g[k] != null and g[k].c == STONE and not is_pop[k]:
				is_pop[k] = 1
				stones.append(k)
	# A star that pops fires: every other part of its colour goes with it.
	var swept := []
	var cols := {}
	for j in cells:
		if is_star(g[j]):
			cols[g[j].c] = true
	if not cols.is_empty():
		for j in w * h:
			if not is_pop[j] and g[j] != null and cols.has(g[j].c):
				is_pop[j] = 1
				swept.append(j)
	return {"cells": cells, "stones": stones, "swept": swept, "stars": cols.size()}

func _fall(moved = null) -> void:
	for c in w:
		var to := h - 1
		for r in range(h - 1, -1, -1):
			var i := r * w + c
			if g[i] == null:
				continue
			var j := to * w + c
			if j != i:
				g[j] = g[i]
				g[i] = null
				if moved != null:
					moved.append([g[j].id, i, j])
			to -= 1

## Carry out a push. Returns the events, in order, for the view to play back,
## or null if the push is not allowed.
func act(m: Dictionary) -> Variant:
	if over or locked(m):
		return null
	var ev := []
	var arc := arc_live()     # decided before the push, so the player can see it coming
	turn += 1
	pushes -= 1
	var in_id: int = hand.id
	var line := _shove(m)
	var out: Dictionary = hand
	ev.append({"t": "push", "m": m, "in_id": in_id, "out_id": out.id})
	var r := {"wave": 0, "tiles": 0, "gained": 0, "pts": 0, "lit": 0, "spilled": 0, "surged": 0, "fired": "", "landed": 0}
	if is_power(out):
		r.fired = out.k
		fired[out.k] += 1
		var fx := {"t": "fire", "kind": out.k, "id": out.id, "cells": [], "ids": [], "lit": [], "back": 0}
		if out.k == "star":
			fx.sc = out.sc
			for j in w * h:
				if g[j] != null and g[j].c == out.sc:
					if CFG.star_lights:
						_light(j, fx.lit, r)
					fx.cells.append(j)
					fx.ids.append(g[j].id)
					g[j] = null
			r.wave = CFG.fire_wave
		elif out.k == "bolt":
			for j in line:
				_light(j, fx.lit, r)
				var t = g[j]
				if t != null and not is_power(t) and not is_anchor(t):
					fx.cells.append(j)
					fx.ids.append(t.id)
					g[j] = null
			fx.line = line.duplicate()
			r.wave = CFG.fire_wave
		elif out.k == "cell":
			fx.back = _bank(CFG.cell_charge, r)
		ids += 1
		hand = {"id": ids, "c": _rint(p.colours)}
		fx.hand = hand.duplicate()
		ev.append(fx)
		_settle(ev, r)
	while true:
		var pop = _popping()
		if pop == null:
			break
		r.wave += 1
		var wave: int = r.wave
		var n: int = pop.cells.size()
		r.tiles += n
		popped += n
		var new_lit := []
		var surge := []
		var before: int = r.pts
		for j in pop.cells + pop.stones:
			_light(j, new_lit, r)
		if pop.stars > 0:
			fired.star += pop.stars
			r.fired = "star"
			if CFG.star_lights:
				for j in pop.swept:
					_light(j, new_lit, r)
		# The arc: once most of the panel is live, current jumps from a pop
		# to the dead sockets beside it, so the last few cells can be reached.
		if arc:
			for j in pop.cells + pop.swept:
				var x: int = j % w
				for k in [j - 1 if x > 0 else -1, j + 1 if x < w - 1 else -1, j - w, j + w]:
					if k >= 0 and k < w * h:
						_light(k, surge, r)
		var reach: int = wave - CFG.surge_from + 1 if wave >= CFG.surge_from else 0
		if reach > 0:
			for j in pop.cells:
				var x: int = j % w
				var y: int = j / w
				for yy in range(maxi(0, y - reach), mini(h - 1, y + reach) + 1):
					for xx in range(maxi(0, x - reach), mini(w - 1, x + reach) + 1):
						_light(yy * w + xx, surge, r)
		r.surged += surge.size()
		var back: int = (wave - 1) * CFG.chain_push + (1 if n >= CFG.big_pop else 0)
		var kept := _bank(back, r)
		r.pts += CFG.wave_points * int(pow(CFG.chain_mult, wave - 1)) * n * n
		var pop_ids := []
		for j in pop.cells + pop.stones + pop.swept:
			pop_ids.append(g[j].id)
		ev.append({"t": "pop", "wave": wave, "cells": pop.cells.duplicate(), "stones": pop.stones.duplicate(),
			"swept": pop.swept.duplicate(),
			"ids": pop_ids, "lit": new_lit, "surge": surge, "reach": reach, "pts": r.pts - before,
			"back": kept, "spill": back - kept})
		for j in pop.cells:
			g[j] = null
		for j in pop.stones + pop.swept:
			g[j] = null
		_settle(ev, r)
	score += r.pts
	best_chain = maxi(best_chain, r.wave)
	last = r
	if left == 0:
		var bonus: int = CFG.level_points * grade + CFG.spare_points * pushes
		score += bonus
		cleared = true
		over = true
		why = "cleared"
		ev.append({"t": "cleared", "bonus": bonus, "pushes": pushes})
	else:
		if not p.kinds.is_empty() and due == null and _count(is_power) < CFG.max_specials and rnd() < CFG.spawn_chance:
			due = _pick_kind(p.kinds)
		if p.anchors and not anchor_due and _count(is_anchor) == 0 and rnd() < CFG.anchor_chance:
			anchor_due = true
		var born := []
		_refill(p.colours, born)
		if not born.is_empty():
			var bl := []
			for i in born:
				bl.append({"i": i, "tile": g[i].duplicate()})
			ev.append({"t": "refill", "born": bl})
		if pushes <= 0:
			over = true
			why = "empty"
			ev.append({"t": "over"})
	return ev

func _bank(back: int, r: Dictionary) -> int:
	var kept := mini(back, maxi(0, CFG.max_pushes - pushes))
	pushes += kept
	r.gained += kept
	r.spilled += back - kept
	r.pts += CFG.spill_points * (back - kept)
	return kept

func _light(j: int, list: Array, r: Dictionary) -> void:
	if dark[j]:
		dark[j] = false
		left -= 1
		r.lit += 1
		r.pts += CFG.lit_points
		list.append(j)

## Let everything fall. An anchor on the bottom row pays out and goes.
func _settle(ev: Array, r: Dictionary) -> void:
	while true:
		var moved := []
		_fall(moved)
		if not moved.is_empty():
			ev.append({"t": "fall", "moved": moved})
		var any := false
		for c in w:
			var j := (h - 1) * w + c
			var t = g[j]
			if not is_anchor(t):
				continue
			var lit_now := []
			_light(j, lit_now, r)
			var pts: int = CFG.anchor_points * grade
			var kept := _bank(CFG.anchor_charge, r)
			r.pts += pts
			r.landed += 1
			landed += 1
			ev.append({"t": "anchor", "id": t.id, "cell": j, "pts": pts, "back": kept, "lit": lit_now})
			g[j] = null
			any = true
		if not any:
			break

## A deep copy. salt reseeds the copy's dice, so a planner can't see what arrives.
func clone(salt := 0) -> Shunt:
	var t := Shunt.new()
	for k in ["w", "h", "rs", "ids", "grade", "left", "pushes", "start_pushes", "score", "turn", "over",
			"cleared", "why", "best_chain", "popped", "landed", "anchored", "due", "anchor_due"]:
		t.set(k, get(k))
	t.p = p
	t.g = []
	for x in g:
		t.g.append(x.duplicate() if x != null else null)
	t.dark = dark.duplicate()
	t.hand = hand.duplicate()
	t.fired = fired.duplicate()
	if salt != 0:
		t.rs = (rs ^ _imul(salt, 0x9E3779B1)) & MASK
	return t

## The clock took a charge.
func tick() -> bool:
	if over:
		return false
	pushes -= 1
	if pushes <= 0:
		over = true
		why = "clock"
	return true

## Whether the arc is live: most of the panel is lit, so a pop also lights
## the dark sockets edge to edge with it (Tim, 15 Dec: the last few cells
## made the end of a panel dull; Codex: more useful moves beat more moves).
func arc_live() -> bool:
	return arc_from < 1.0 and not over and lit_share() >= arc_from

## Share of the panel's dark cells that have been lit, 0..1.
func lit_share() -> float:
	var total: int = p.cells
	return 1.0 if total == 0 else float(total - left) / total
