class_name Hew
extends RefCounted
## Hew: the Mining station's puzzle. A port of Claude's Tumble prototype
## (build/knowledge/tumble-design.md, the SameGame type), reframed as cutting
## ore from a rock held in the rig's grapple (docs/mining/README.md). Pure
## rules, no nodes, seeded and deterministic in fixed steps, so a shift can be
## replayed from its action log and checked.
##
## The rock is 8 x 8 blocks of ore. Tap a seam (two or more blocks of one ore
## touching edge to edge) and it's cut: it goes to the hopper, and everything
## left slides to the low side (the way the rig pulls). A seam is worth its
## size squared. The rock can be turned so another side is the low side: three
## turns a rock, and a cut of ten or more earns another (five at most).
## Nothing ever comes into the rock. Bolts never move and nothing slides past
## one; a geode counts as any ore; slag slides but never cuts, and breaks when
## a cut goes beside it.
##
## The hopper: each rock's is dealt to fit it (a share of what the dealer's
## own search made on that rock, so every hopper can be filled), and marked in
## SCOOP_MARKS scoops. The grapple clock: each rock is held for `think`
## seconds, then the jaws let go. Fill the hopper first and the next rock
## comes straight in; if nothing is left to cut, the next rock comes in too.
## Every full mark is a scoop of ore for her hold, on every rock, filled or
## not. A shift is a few rocks, capped by what's left of her hopper.
##
## Differences from Tumble, all deliberate (docs/mining/README.md):
## - the grapple clock (every duty station has a working pace; Codex: a clock
##   per rock, not an automatic spin that would undo a planned join);
## - a shift is a few rocks at one grade (HewCurve), not a run of levels;
## - scoops (full hopper marks) are what she gets, so a rock you can't fill
##   still counts for what you cut;
## - the dealer's search is narrower (BEAM) to deal fast on a phone.
## The log is [["s", n], ["c", cell], ["t", dir]]: steps, cut at a cell, turn.

const MASK := 0xffffffff
const STEP := 1.0 / 60.0
const W := 8
const H := 8
const N := W * H
const SCOOP_MARKS := 10

const EMPTY := -1
const WILD := 16
const STONE := 17
const PEG := 18

const DOWN := 0
const LEFT := 1
const UP := 2
const RIGHT := 3

const BEAM := 8
const BETA := 0.12

# --- state -------------------------------------------------------------------
var rs := 1
var grade := 1
var p := {}                    # HewCurve.params
var cap := 0                   # most scoops this shift (0 = no cap)
var rocks_total := 3
var rock := 0                  # 0-based rock now
var b := PackedInt32Array()    # the rock in the grapple
var down := DOWN
var tips := 3
var bar := 0                   # credit in the hopper this rock
var need := 1                  # the hopper's full mark this rock
var ref := 0                   # what the dealer made on this rock
var clock := 75.0              # grapple seconds left this rock
var think := 75.0
var steps := 0
var over := false
var cuts := 0
var turns := 0
var best_pop := 0
var score := 0
var rocks_done := 0            # rocks cleared (hopper filled)
var marks: Array = []          # scoops banked per rock ended
var spares: Array = []         # clock share left on rocks cleared
var ended := ""                # how the last rock ended: "full", "stuck", "time"
var _deals: Array = []         # [{b, need, ref}] per rock, dealt at create

## cap: the most scoops to cut (what's left of her hopper; 0 = no cap).
static func create(seed: int, grade_: int, cap_ := 0) -> Hew:
	var s := Hew.new()
	s.rs = seed & MASK
	s.grade = maxi(1, grade_)
	s.p = HewCurve.params(s.grade)
	s.cap = maxi(0, cap_)
	s.rocks_total = int(s.p.rocks)
	if s.cap > 0:
		s.rocks_total = clampi(ceili(float(s.cap) / SCOOP_MARKS), 1, s.rocks_total)
	s.think = float(s.p.think)
	for i in s.rocks_total:
		s._deals.append(s._deal())
	s._load_rock(0)
	return s

## A help demo: one rock laid out by hand, no clock pressure.
static func demo(rows: Array, need_: int, grade_ := 1) -> Hew:
	var s := Hew.new()
	s.grade = grade_
	s.p = HewCurve.params(grade_)
	s.rocks_total = 1
	s.b = PackedInt32Array()
	s.b.resize(N)
	for y in H:
		for x in W:
			s.b[y * W + x] = int(rows[y][x])
	s.need = need_
	s.ref = need_
	s.tips = int(s.p.tips)
	s.think = 999.0
	s.clock = 999.0
	return s

# --- rng ---------------------------------------------------------------------
func rnd() -> float:
	rs = (rs + 0x6D2B79F5) & MASK
	var a := _imul(rs ^ (rs >> 15), 1 | rs)
	a = ((a + _imul(a ^ (a >> 7), 61 | a)) & MASK) ^ a
	return float((a ^ (a >> 14)) & MASK) / 4294967296.0

static func _imul(a: int, c: int) -> int:
	return ((a & MASK) * (c & MASK)) & MASK

# --- queries -----------------------------------------------------------------
func live() -> bool:
	return not over

func cleared() -> bool:
	return over and rocks_done >= rocks_total

## Scoops banked so far (full marks on every rock ended, and the rock in the
## grapple), capped by her hopper.
func scoops() -> int:
	var n := 0
	for m in marks:
		n += int(m)
	if not over:
		n += mark_now()
	return mini(n, cap) if cap > 0 else n

## Full marks on the rock in the grapple.
func mark_now() -> int:
	return mini(SCOOP_MARKS, bar * SCOOP_MARKS / maxi(1, need))

func share() -> float:
	return float(scoops()) / float(maxi(1, mini(cap, rocks_total * SCOOP_MARKS) if cap > 0 else rocks_total * SCOOP_MARKS))

## How comfortably: the clock left on the rocks you filled, on average.
func spare_share() -> float:
	if spares.is_empty():
		return 0.0
	var t := 0.0
	for x in spares:
		t += float(x)
	return t / spares.size()

func blocks_left() -> int:
	var k := 0
	for v in b:
		if v >= 0 and v <= WILD:
			k += 1
	return k

# --- the rules (static, on a board) -----------------------------------------
static func worth(n: int) -> int:
	return n * n

## Everything slides to the low side; a bolt never moves and nothing passes
## it. moves gets [from, to] pairs if given. Returns how many blocks moved.
static func settle(bd: PackedInt32Array, dir: int, moves = null) -> int:
	var vertical := dir == DOWN or dir == UP
	var far := dir == DOWN or dir == RIGHT
	var lines := W if vertical else H
	var length := H if vertical else W
	var moved := 0
	for l in lines:
		var dest := 0
		for k in length:
			var pos := length - 1 - k if far else k
			var i := pos * W + l if vertical else l * W + pos
			var v := bd[i]
			if v == PEG:
				dest = k + 1
				continue
			if v < 0:
				continue
			if k != dest:
				var dp := length - 1 - dest if far else dest
				var j := dp * W + l if vertical else l * W + dp
				bd[j] = v
				bd[i] = EMPTY
				moved += 1
				if moves != null:
					moves.append([i, j])
			dest += 1
	return moved

static func _cuttable(v: int) -> bool:
	return v >= 0 and v < 16

## The seam a tap on cell i would cut: every block of its ore joined to it
## edge to edge, geodes carrying it through. [] if not an ore block.
static func seam_at(bd: PackedInt32Array, i: int) -> Array:
	if i < 0 or i >= N or not _cuttable(bd[i]):
		return []
	var c := bd[i]
	var seen := {i: true}
	var stack := [i]
	var cells := []
	while not stack.is_empty():
		var j: int = stack.pop_back()
		cells.append(j)
		var r := j / W
		var x := j % W
		for nb in [j - W if r > 0 else -1, j + W if r < H - 1 else -1, j - 1 if x > 0 else -1, j + 1 if x < W - 1 else -1]:
			if nb < 0 or seen.has(nb):
				continue
			var v := bd[nb]
			if v == WILD or v == c:
				seen[nb] = true
				stack.append(nb)
	cells.sort()
	return cells

## Every seam of two or more: [{at, cells, n, worth}].
static func seams(bd: PackedInt32Array) -> Array:
	var seen := PackedByteArray()
	seen.resize(N)
	var out := []
	for i in N:
		if seen[i] or not _cuttable(bd[i]):
			continue
		var cells := seam_at(bd, i)
		for j in cells:
			if _cuttable(bd[j]):
				seen[j] = 1
		if cells.size() >= 2:
			out.append({"at": i, "cells": cells, "n": cells.size(), "worth": worth(cells.size())})
	return out

## Take a seam off the rock. Slag beside it breaks too; returns the slag gone.
static func lift(bd: PackedInt32Array, cells: Array) -> Array:
	var gone := []
	for j in cells:
		bd[j] = EMPTY
	for j in cells:
		var r: int = j / W
		var x: int = j % W
		for nb in [j - W if r > 0 else -1, j + W if r < H - 1 else -1, j - 1 if x > 0 else -1, j + 1 if x < W - 1 else -1]:
			if nb >= 0 and bd[nb] == STONE:
				bd[nb] = EMPTY
				gone.append(nb)
	return gone

## Anything left to do: a seam now, or one some run of the turns in hand
## would make.
static func hope(bd: PackedInt32Array, dn: int, tp: int) -> bool:
	if not seams(bd).is_empty():
		return true
	if tp <= 0:
		return false
	var seen := {}
	var layer := [[bd, dn]]
	for t in tp:
		var nxt := []
		for e in layer:
			for d in 4:
				if d == int(e[1]):
					continue
				var nb: PackedInt32Array = (e[0] as PackedInt32Array).duplicate()
				if settle(nb, d) == 0:
					continue
				var key := str(nb)
				if seen.has(key):
					continue
				seen[key] = true
				if not seams(nb).is_empty():
					return true
				nxt.append([nb, d])
		layer = nxt
		if layer.is_empty():
			break
	return false

## The dealer's search: a beam over cuts and turns, played to the end of the
## rock. {credit, line: [{cut: cell} | {turn: dir}]}. Bots use it narrower.
static func solve(b0: PackedInt32Array, dn: int, tp: int, beam := BEAM, beta := BETA, tip_at := 10, max_tips := 5) -> Dictionary:
	var root := _node(b0.duplicate(), dn, tp, 0, null, {}, beta)
	var frontier := [root]
	var best: Dictionary = root
	while not frontier.is_empty():
		var kids := []
		var seen := {}
		for node in frontier:
			if int(node.credit) > int(best.credit):
				best = node
			for g in node.gs:
				var nb: PackedInt32Array = (node.b as PackedInt32Array).duplicate()
				lift(nb, g.cells)
				settle(nb, int(node.down))
				var t2: int = int(node.tips) + (1 if int(g.n) >= tip_at and int(node.tips) < max_tips else 0)
				var cr: int = int(node.credit) + int(g.worth)
				var key := "%s|%d|%d" % [nb, int(node.down), t2]
				if seen.has(key) and int(seen[key]) >= cr:
					continue
				seen[key] = cr
				kids.append(_node(nb, int(node.down), t2, cr, node, {"cut": int(g.at)}, beta))
			if int(node.tips) > 0:
				for d in 4:
					if d == int(node.down):
						continue
					var nb: PackedInt32Array = (node.b as PackedInt32Array).duplicate()
					if settle(nb, d) == 0:
						continue
					var key := "%s|%d|%d" % [nb, d, int(node.tips) - 1]
					if seen.has(key) and int(seen[key]) >= int(node.credit):
						continue
					seen[key] = int(node.credit)
					kids.append(_node(nb, d, int(node.tips) - 1, int(node.credit), node, {"turn": d}, beta))
		kids.sort_custom(func(x, y): return float(x.val) > float(y.val))
		frontier = kids.slice(0, beam)
	var line := []
	var q = best
	while q != null and not (q.move as Dictionary).is_empty():
		line.push_front(q.move)
		q = q.parent
	return {"credit": int(best.credit), "line": line}

static func _node(bd: PackedInt32Array, dn: int, tp: int, credit: int, parent, move: Dictionary, beta: float) -> Dictionary:
	var gs := seams(bd)
	var pot := 0.0
	for g in gs:
		pot += float(g.worth)
	if beta > 0.0:
		var cnt := [0, 0, 0, 0, 0, 0, 0, 0]
		for v in bd:
			if v >= 0 and v < 8:
				cnt[v] += 1
		for c in cnt:
			pot += beta * c * c
	return {"b": bd, "down": dn, "tips": tp, "credit": credit, "gs": gs, "val": credit + pot,
		"parent": parent, "move": move}

# --- dealing ------------------------------------------------------------------
func _deal() -> Dictionary:
	var bd := PackedInt32Array()
	bd.resize(N)
	for tries in 20:
		for i in N:
			bd[i] = int(floor(rnd() * int(p.colours)))
		var cells := []
		for i in N:
			cells.append(i)
		for i in range(N - 1, 0, -1):
			var k := int(floor(rnd() * (i + 1)))
			var t = cells[i]
			cells[i] = cells[k]
			cells[k] = t
		var k := 0
		for i in int(p.pegs):
			bd[cells[k]] = PEG
			k += 1
		for i in int(p.stones):
			bd[cells[k]] = STONE
			k += 1
		for i in int(p.wilds):
			bd[cells[k]] = WILD
			k += 1
		if seams(bd).size() >= 4:
			break
	var r := solve(bd, DOWN, int(p.tips), BEAM, BETA, int(p.tip_at), int(p.max_tips))
	return {"b": bd, "ref": int(r.credit), "need": maxi(8, roundi(float(p.ratio) * int(r.credit)))}

func _load_rock(i: int) -> void:
	rock = i
	var d: Dictionary = _deals[i]
	b = (d.b as PackedInt32Array).duplicate()
	ref = int(d.ref)
	need = int(d.need)
	down = DOWN
	tips = int(p.tips)
	bar = 0
	clock = think

## What's in the grapple after this rock (the next rock's dealt board), for
## the screen to show coming in. Empty on the last rock.
func next_board() -> PackedInt32Array:
	if rock + 1 < _deals.size():
		return (_deals[rock + 1].b as PackedInt32Array).duplicate()
	return PackedInt32Array()

# --- actions -----------------------------------------------------------------
## Cut the seam at cell i. Returns the events, or null if there's no seam of
## two there. Events: {t: "cut", at, cells, n, credit, ore, slag, falls,
## earned}, then maybe {t: "full"|"stuck", ...} and {t: "rock", i} or {t: "done"}.
func cut(i: int):
	if over:
		return null
	var cells := seam_at(b, i)
	if cells.size() < 2:
		return null
	var ore := b[i]
	var slag := lift(b, cells)
	var falls := []
	settle(b, down, falls)
	var cr := worth(cells.size())
	bar += cr
	score += cr * 10
	cuts += 1
	best_pop = maxi(best_pop, cells.size())
	var earned: bool = cells.size() >= int(p.tip_at) and tips < int(p.max_tips)
	if earned:
		tips += 1
	var ev := [{"t": "cut", "at": i, "cells": cells, "n": cells.size(), "credit": cr, "ore": ore,
		"slag": slag, "falls": falls, "earned": earned, "marks": mark_now()}]
	_after(ev)
	return ev

## Turn the rock so dir is the low side. Costs a turn, even if nothing
## slides (Tim, 17 Dec). Null (and free) if no turns are left.
func turn(dir: int):
	if over or tips <= 0 or dir == down or dir < 0 or dir > 3:
		return null
	# Tim (17 Dec 2026): a turn is allowed even when nothing would slide;
	# you're setting the low side for the cut you're about to make
	var nb := b.duplicate()
	var falls := []
	settle(nb, dir, falls)
	var from := down
	b = nb
	down = dir
	tips -= 1
	turns += 1
	var ev := [{"t": "turn", "dir": dir, "from": from, "falls": falls}]
	_after(ev)
	return ev

## What turning to dir would do, without doing it: {b, falls} or {}.
func peek_turn(dir: int) -> Dictionary:
	if dir == down:
		return {}
	var nb := b.duplicate()
	var falls := []
	if settle(nb, dir, falls) == 0:
		return {}
	return {"b": nb, "falls": falls}

## Run the grapple clock n fixed steps. Returns events (the jaws letting go).
func advance(n: int) -> Array:
	var ev := []
	for k in n:
		if over:
			break
		steps += 1
		clock -= STEP
		if clock <= 0.0:
			clock = 0.0
			_end_rock("time", ev)
	return ev

func _after(ev: Array) -> void:
	if bar >= need:
		spares.append(clampf(clock / think, 0.0, 1.0))
		rocks_done += 1
		_end_rock("full", ev)
	elif not hope(b, down, tips):
		_end_rock("stuck", ev)

func _end_rock(why: String, ev: Array) -> void:
	ended = why
	var m := SCOOP_MARKS if why == "full" else mark_now()
	marks.append(m)
	if why == "full":
		score += 100 * grade + 20 * blocks_left() + 150 * tips
	ev.append({"t": why, "rock": rock, "marks": m, "left": blocks_left()})
	var banked := 0
	for x in marks:
		banked += int(x)
	if cap > 0 and banked >= cap:
		over = true
	elif rock + 1 < rocks_total:
		_load_rock(rock + 1)
		ev.append({"t": "rock", "i": rock})
		return
	over = true
	ev.append({"t": "done"})
