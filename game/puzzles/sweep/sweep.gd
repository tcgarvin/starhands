class_name Sweep
extends RefCounted
## Sweep: the Helm station's puzzle. A port of Tim's Hunch (version 8,
## knowledge/claude/hunch-engine.js), reframed as the bridge's scanner
## (Codex's pick, 14 Dec 2026; docs/helm/README.md). Pure rules, no nodes,
## seeded and deterministic in fixed steps, so a shift can be replayed from
## its action log and checked.
##
## The tug is coming up on a patch of drift. The scanner knows how many
## contacts (debris) there are but not where. Each sweep shows readings: a
## number on a sector counts the contacts in the eight sectors round it, as
## in Minesweeper. A picked zero shows clear and opens one step (zeros next to
## it clear too); every other sector touching a clear one is fog: safe,
## reading not shown. Fog touching the picked zero is "1+".
##
## Every sweep you must mark at least one contact and LOCK. A locked mark
## can't move and nothing says if it's right until the end (Tim's two rules).
## Every mark locked beyond the first buys two more readings next sweep. The
## sweep clock is the working pace: when it runs out the marks on the scope
## lock as they stand; with none marked one contact is lost to the scan
## (Codex: the scanner shouldn't guess for you). On the last sweep every mark
## left in hand goes down. Then the reveal: the course is plotted through
## what you found.
##
## Differences from Hunch, all deliberate (docs/helm/README.md):
## - A shift is one scope. No lives, no streak, no hunch double, no items.
## - Difficulty comes from `grade` (SweepCurve): a long, gentle curve.
## - Time moves only in whole fixed steps (STEP). The log is
##   [["s", n], ["m", cell], ["l"], ...]: steps, mark/unmark, lock.
## - The same RNG (mulberry32) and the same exact solver as Hunch.

const MASK := 0xffffffff
const STEP := 1.0 / 60.0
const CFG := {
	"bonus": 2,          # extra readings next sweep per mark locked beyond the first
	"solve_budget": 150000,
	"gen_budget": 40000,
}

# --- state -------------------------------------------------------------------
var rs := 1
var grade := 1
var p := {}                     # SweepCurve.params
var w := 6
var h := 6
var n := 36
var mines := 5
var target := 4
var mine := PackedInt32Array()
var num := PackedInt32Array()
var order := PackedInt32Array()
var ptr := 0
var st := PackedInt32Array()    # 0 hidden, 1 known safe (number, clear or fog)
var clue := PackedInt32Array()  # 1 if its reading shows (a clear square is a reading of 0)
var src := PackedInt32Array()   # 1 if a picked zero
var flag := PackedInt32Array()  # 1 if a mark is locked there
var pending: Array = []         # marks placed this sweep, in the order placed
var locked: Array = []          # {i (-1 = lost to the clock), turn, worth}
var fresh: Array = []           # readings that arrived this sweep
var waves := 5
var turn := 1
var worth := 5
var per := 4
var think := 40.0               # seconds a sweep
var clock := 40.0               # seconds left this sweep
var steps := 0
var state := "play"             # play, done
var right := 0
var lost := 0                   # contacts lost to the clock
var rev := {}                   # cell -> 1 right, 2 wrong (after the reveal)
var missed: Array = []
var solve_turn := 0             # the sweep by which the readings alone pin it down

# --- rng ---------------------------------------------------------------------
func rnd() -> float:
	rs = (rs + 0x6D2B79F5) & MASK
	var a := _imul(rs ^ (rs >> 15), 1 | rs)
	a = ((a + _imul(a ^ (a >> 7), 61 | a)) & MASK) ^ a
	return float((a ^ (a >> 14)) & MASK) / 4294967296.0

static func _imul(a: int, b: int) -> int:
	return ((a & MASK) * (b & MASK)) & MASK

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := int(floor(rnd() * (i + 1)))
		var t = a[i]
		a[i] = a[j]
		a[j] = t

# --- geometry ----------------------------------------------------------------
static var _nb_cache := {}
static func nbrs(w_: int, h_: int) -> Array:
	var key := w_ * 100 + h_
	if _nb_cache.has(key):
		return _nb_cache[key]
	var out := []
	for y in h_:
		for x in w_:
			var l := PackedInt32Array()
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					if dx == 0 and dy == 0:
						continue
					var xx: int = x + dx
					var yy: int = y + dy
					if xx >= 0 and yy >= 0 and xx < w_ and yy < h_:
						l.append(yy * w_ + xx)
			out.append(l)
	_nb_cache[key] = out
	return out

static var _bin: Array = []
static func C(nn: int, k: int) -> float:
	if _bin.is_empty():
		for a in 91:
			var row := [1.0]
			for b in range(1, a + 1):
				row.append(1.0 if b == a else float(_bin[a - 1][b - 1]) + float(_bin[a - 1][b]))
			_bin.append(row)
	if k < 0 or nn < 0 or k > nn:
		return 0.0
	return float(_bin[nn][k])

# --- exact solver (Hunch's, ported line for line) -----------------------------
## hidden: cells whose content is unknown. cons: [{need, cells, ge}] (ge: at
## least `need`). left: contacts among hidden. Returns {total, p: {cell: odds}}
## or null when over budget. Cells with the same constraints count as one
## class, so sparse boards stay cheap.
static func solve(hidden: Array, cons: Array, left: int, budget: int) -> Variant:
	var memb := {}
	for c in hidden:
		memb[c] = []
	for ci in cons.size():
		var co: Dictionary = cons[ci]
		if co.need < 0 or co.need > co.cells.size():
			return {"total": 0.0, "p": {}}
		for c in co.cells:
			memb[c].append(ci)
	var classes := []
	var by_key := {}
	var outside := []
	for c in hidden:
		var m: Array = memb[c]
		if m.is_empty():
			outside.append(c)
			continue
		var key := ",".join(m.map(func(x): return str(x)))
		if not by_key.has(key):
			by_key[key] = classes.size()
			classes.append({"cons": m, "cells": []})
		classes[by_key[key]].cells.append(c)
	var par := []
	for ci in cons.size():
		par.append(ci)
	var find := func(a: int) -> int:
		while par[a] != a:
			par[a] = par[par[a]]
			a = par[a]
		return a
	for cl in classes:
		for j in range(1, cl.cons.size()):
			par[find.call(cl.cons[j])] = find.call(cl.cons[0])
	var comp_of := {}
	var comps := []
	for i in classes.size():
		var r: int = find.call(classes[i].cons[0])
		if not comp_of.has(r):
			comp_of[r] = comps.size()
			comps.append([])
		comps[comp_of[r]].append(i)
	for co in cons:
		if co.cells.is_empty() and co.need > 0:
			return {"total": 0.0, "p": {}}
	var ctx := {"nodes": 0, "over": false, "budget": budget, "left": left,
		"need": cons.map(func(co): return int(co.need)), "cap": cons.map(func(co): return co.cells.size()),
		"ge": cons.map(func(co): return co.get("ge", false))}
	var comp_res := []
	for cls in comps:
		if ctx.over:
			break
		var order_ := []
		var seen := {cls[0]: true}
		var queue := [cls[0]]
		var cons_to_cls := {}
		for ci in cls:
			for cc in classes[ci].cons:
				if not cons_to_cls.has(cc):
					cons_to_cls[cc] = []
				cons_to_cls[cc].append(ci)
		while not queue.is_empty():
			var q = queue.pop_front()
			order_.append(q)
			for cc in classes[q].cons:
				for x in cons_to_cls[cc]:
					if not seen.has(x):
						seen[x] = true
						queue.append(x)
		var K := order_.size()
		var tot := []
		tot.resize(left + 1)
		tot.fill(0.0)
		var perr := []
		for i in K:
			var row := []
			row.resize(left + 1)
			row.fill(0.0)
			perr.append(row)
		var pick := []
		pick.resize(K)
		pick.fill(0)
		_rec(ctx, classes, order_, tot, perr, pick, 0, 0, 1.0)
		comp_res.append({"order": order_, "tot": tot, "per": perr})
	if ctx.over:
		return null
	var unit := []
	unit.resize(left + 1)
	unit.fill(0.0)
	unit[0] = 1.0
	var nC := comp_res.size()
	var pre := [unit]
	for i in nC:
		pre.append(_conv(pre[i], comp_res[i].tot, left))
	var suf := []
	suf.resize(nC + 1)
	suf[nC] = unit
	for i in range(nC - 1, -1, -1):
		suf[i] = _conv(suf[i + 1], comp_res[i].tot, left)
	var all_: Array = pre[nC]
	var O := outside.size()
	var total := 0.0
	for k in left + 1:
		total += all_[k] * C(O, left - k)
	var pr := {}
	if total <= 0.0:
		return {"total": 0.0, "p": pr}
	for i in nC:
		var others := _conv(pre[i], suf[i + 1], left)
		for a in comp_res[i].order.size():
			var row: Array = comp_res[i].per[a]
			var sum := 0.0
			for k in left + 1:
				if row[k] != 0.0:
					for j in left + 1 - k:
						if others[j] != 0.0:
							sum += row[k] * others[j] * C(O, left - k - j)
			var cl2: Dictionary = classes[comp_res[i].order[a]]
			var val: float = sum / total / cl2.cells.size()
			for c in cl2.cells:
				pr[c] = val
	if O > 0:
		var so := 0.0
		for k in left + 1:
			so += all_[k] * C(O - 1, left - k - 1)
		var po := so / total
		for c in outside:
			pr[c] = po
	return {"total": total, "p": pr}

static func _rec(ctx: Dictionary, classes: Array, order_: Array, tot: Array, perr: Array, pick: Array, d: int, used: int, weight: float) -> void:
	if ctx.over:
		return
	ctx.nodes += 1
	if ctx.nodes > ctx.budget:
		ctx.over = true
		return
	var K := order_.size()
	if d == K:
		tot[used] += weight
		for a in K:
			if pick[a] != 0:
				perr[a][used] += weight * pick[a]
		return
	var cl: Dictionary = classes[order_[d]]
	var size: int = cl.cells.size()
	var cs: Array = cl.cons
	var need: Array = ctx.need
	var cap: Array = ctx.cap
	var hi := mini(size, ctx.left - used)
	var lo := 0
	for cid in cs:
		if not ctx.ge[cid] and need[cid] < hi:
			hi = need[cid]
		var rest: int = cap[cid] - size
		if need[cid] - rest > lo:
			lo = need[cid] - rest
	for cid in cs:
		cap[cid] -= size
	for nn in range(lo, hi + 1):
		for cid in cs:
			need[cid] -= nn
		pick[d] = nn
		_rec(ctx, classes, order_, tot, perr, pick, d + 1, used + nn, weight * C(size, nn))
		for cid in cs:
			need[cid] += nn
		if ctx.over:
			break
	pick[d] = 0
	for cid in cs:
		cap[cid] += size

static func _conv(a: Array, b: Array, left: int) -> Array:
	var o := []
	o.resize(left + 1)
	o.fill(0.0)
	for x in left + 1:
		if a[x] != 0.0:
			for y in left + 1 - x:
				if b[y] != 0.0:
					o[x + y] += a[x] * b[y]
	return o

# --- field helpers -------------------------------------------------------------
func hidden_nbrs(i: int) -> Array:
	var out := []
	for j in nbrs(w, h)[i]:
		if st[j] == 0:
			out.append(j)
	return out

func hand() -> int:
	return mines - locked.size()

func beside_src(i: int) -> bool:
	for j in nbrs(w, h)[i]:
		if src[j] == 1:
			return true
	return false

## Fog touching a picked zero: safe, and at least one contact touches it.
func at_least_one(i: int) -> bool:
	return st[i] == 1 and clue[i] == 0 and beside_src(i)

func is_fog(i: int) -> bool:
	return st[i] == 1 and clue[i] == 0

func constraints() -> Dictionary:
	var hid := []
	var cons := []
	for i in n:
		if st[i] == 0:
			hid.append(i)
		elif clue[i] == 1:
			var hn := hidden_nbrs(i)
			if not hn.is_empty():
				cons.append({"need": num[i], "cells": hn, "at": i, "ge": false})
		elif at_least_one(i):
			var hp := hidden_nbrs(i)
			if not hp.is_empty():
				cons.append({"need": 1, "cells": hp, "at": i, "ge": true})
	return {"hidden": hid, "cons": cons}

## The exact chance of a contact on every hidden sector, from the readings
## alone (your marks prove nothing). {} if over budget.
func probs(budget := -1) -> Dictionary:
	var k := constraints()
	var r = solve(k.hidden, k.cons, mines, CFG.solve_budget if budget < 0 else budget)
	if r == null or r.total <= 0.0:
		return {}
	return r.p

## Contacts a single reading gives away (it counts as many as it has hidden
## sectors round it).
func plain_sure() -> Array:
	var k := constraints()
	var out := []
	var seen := {}
	for co in k.cons:
		if not co.ge and co.need > 0 and co.need == co.cells.size():
			for c in co.cells:
				if not seen.has(c):
					seen[c] = true
					out.append({"cell": c, "from": co.at})
	return out

func _auto_clear() -> Array:
	var opened := []
	for i in n:
		if clue[i] == 1 and num[i] == 0:
			for j in hidden_nbrs(i):
				if flag[j] == 0:
					st[j] = 1
					opened.append(j)
	if not opened.is_empty():
		pending = pending.filter(func(c): return st[c] == 0)
	return opened

func _show(c: int, spread: Array) -> void:
	st[c] = 1
	clue[c] = 1
	if num[c] == 0:
		src[c] = 1
		for d in nbrs(w, h)[c]:
			if num[d] == 0 and mine[d] == 0 and clue[d] == 0 and flag[d] == 0:
				st[d] = 1
				clue[d] = 1
				spread.append(d)

func _reveal_readings(count: int) -> Dictionary:
	var out := []
	var spread := []
	while out.size() < count and ptr < order.size():
		var c: int = order[ptr]
		ptr += 1
		if clue[c] == 1 or flag[c] == 1:
			continue
		_show(c, spread)
		out.append(c)
	if not out.is_empty():
		pending = pending.filter(func(x): return st[x] == 0)
	return {"cells": out, "spread": spread}

# --- the deal --------------------------------------------------------------------
func _blank(mine_: PackedInt32Array, num_: PackedInt32Array, order_: PackedInt32Array, start: int) -> void:
	mine = mine_
	num = num_
	order = order_
	ptr = 0
	st = PackedInt32Array()
	st.resize(n)
	clue = PackedInt32Array()
	clue.resize(n)
	src = PackedInt32Array()
	src.resize(n)
	flag = PackedInt32Array()
	flag.resize(n)
	pending = []
	locked = []
	turn = 1
	worth = waves
	var r := _reveal_readings(start)
	fresh = r.cells + r.spread
	fresh.append_array(_auto_clear())

## The first sweep at which the readings alone leave exactly one layout (at
## the base rate, one mark a sweep).
func _unique_wave(mine_: PackedInt32Array, num_: PackedInt32Array, order_: PackedInt32Array) -> int:
	var max_w := int(ceil(float(order_.size() - int(p.start)) / per)) + 1
	var unique_at := func(wv: int) -> bool:
		var f := _probe()
		f._blank(mine_, num_, order_, int(p.start))
		for t in range(1, wv):
			f._reveal_readings(per)
			f._auto_clear()
		var k := f.constraints()
		var r = solve(k.hidden, k.cons, mines, CFG.gen_budget)
		return r != null and r.total == 1.0
	if not unique_at.call(max_w):
		return max_w + 1
	var lo := 1
	var hi := max_w
	while lo < hi:
		var mid := (lo + hi) >> 1
		if unique_at.call(mid):
			hi = mid
		else:
			lo = mid + 1
	return lo

func _probe() -> Sweep:
	var f := Sweep.new()
	f.w = w
	f.h = h
	f.n = n
	f.mines = mines
	f.waves = waves
	f.per = per
	return f

func _best_odds() -> float:
	var pr := probs(CFG.gen_budget)
	var best := 0.0
	for k in pr:
		best = maxf(best, pr[k])
	return best

static func create(seed: int, grade_: int) -> Sweep:
	var s := Sweep.new()
	s.rs = (seed & MASK) if seed != 0 else 1
	s.grade = maxi(1, grade_)
	s.p = SweepCurve.params(s.grade)
	s.w = int(s.p.w)
	s.h = int(s.p.h)
	s.n = s.w * s.h
	s.mines = int(s.p.mines)
	s.target = int(s.p.target)
	s.waves = int(s.p.waves)
	s.per = int(s.p.per)
	s.think = float(s.p.think)
	s.clock = s.think
	s._deal()
	return s

func _deal() -> void:
	var NB := nbrs(w, h)
	var best := {}
	var tries := int(p.tries)
	for a in tries:
		var cells := range(n)
		_shuffle(cells)
		var mi := PackedInt32Array()
		mi.resize(n)
		for i in mines:
			mi[cells[i]] = 1
		var nu := PackedInt32Array()
		nu.resize(n)
		for i in n:
			for j in NB[i]:
				nu[i] += mi[j]
		var od := []
		for i in n:
			if mi[i] == 0:
				od.append(i)
		_shuffle(od)
		var o := PackedInt32Array(od)
		# the opening sweep should say something: at least two readings above zero
		var nz := 0
		for i in int(p.start):
			if nu[o[i]] > 0:
				nz += 1
		if nz < 2:
			continue
		# the first mark is forced, so the opening has to offer a sector worth marking
		var f0 := _probe()
		f0._blank(mi, nu, o, int(p.start))
		var open: float = (1.0 if not f0.plain_sure().is_empty() else 0.0) if float(p.open_odds) >= 1.0 else f0._best_odds()
		var u := _unique_wave(mi, nu, o)
		var miss: float = (u - int(p.solve_by)) * 10.0 if u > int(p.solve_by) else ((int(p.solve_by) - 1 - u) * 3.0 if u < int(p.solve_by) - 1 else 0.0)
		if open + 1e-9 < float(p.open_odds):
			miss += 20.0
		if best.is_empty() or miss < best.miss:
			best = {"mine": mi, "num": nu, "order": o, "u": u, "miss": miss}
		if miss == 0.0:
			break
	var start := int(p.start)
	if int(best.u) > int(p.solve_by):
		var need_count := mini(best.order.size(), start + per * (int(best.u) - 1))
		start = maxi(start, need_count - per * (int(p.solve_by) - 1))
		best.u = int(p.solve_by)
	_blank(best.mine, best.num, best.order, start)
	solve_turn = int(best.u)

# --- play ---------------------------------------------------------------------------
func live() -> bool:
	return state == "play"

func over() -> bool:
	return state == "done"

func last_wave() -> bool:
	return turn >= waves

## Mark or unmark a hidden sector for this sweep. {ok, on, why}
func mark(i: int) -> Dictionary:
	if not live() or i < 0 or i >= n:
		return {"ok": false, "why": ""}
	if flag[i] == 1:
		return {"ok": false, "why": "Locked in"}
	if st[i] != 0:
		return {"ok": false, "why": "fog" if is_fog(i) else "Clear sector" if clue[i] == 1 and num[i] == 0 else ""}
	var at := pending.find(i)
	if at >= 0:
		pending.remove_at(at)
		return {"ok": true, "on": false}
	if pending.size() >= hand():
		return {"ok": false, "why": "No marks left"}
	pending.append(i)
	return {"ok": true, "on": true}

## Lock the marks on the scope. At least one, and on the last sweep every
## mark left. `force` is the clock: it locks what's there, a sweep with none
## loses one contact, and on the last sweep marks still in hand are lost.
## Returns what happened, in order.
func lock(force := false) -> Array:
	var ev := []
	if not live():
		return ev
	var P := pending.duplicate()
	if P.is_empty() and not force:
		return [{"t": "need"}]
	if last_wave() and P.size() < hand() and not force:
		return [{"t": "need_all", "hand": hand() - P.size()}]
	pending = []
	for c in P:
		flag[c] = 1
		locked.append({"i": c, "turn": turn, "worth": worth})
	if force and P.is_empty() and not last_wave():
		locked.append({"i": -1, "turn": turn, "worth": worth})
		lost += 1
		ev.append({"t": "lost", "n": 1})
	fresh = []
	ev.append({"t": "lock", "cells": P, "worth": worth, "hand": hand()})
	if hand() > 0 and not last_wave():
		turn += 1
		worth = waves - turn + 1
		clock = think * (float(p.last_x) if last_wave() else 1.0)
		ev.append({"t": "turn", "turn": turn, "last": last_wave()})
		var extra: int = CFG.bonus * maxi(0, P.size() - 1)
		var r := _reveal_readings(per + extra)
		fresh = r.cells + r.spread
		if not r.cells.is_empty():
			ev.append({"t": "readings", "cells": r.cells, "spread": r.spread, "extra": maxi(0, r.cells.size() - per)})
		var opened := _auto_clear()
		fresh.append_array(opened)
		if not opened.is_empty():
			ev.append({"t": "clear", "cells": opened})
		return ev
	# the reveal: marks still in hand on the last sweep are lost
	while hand() > 0:
		locked.append({"i": -1, "turn": turn, "worth": 0})
		lost += 1
	state = "done"
	right = 0
	rev = {}
	ev.append({"t": "reveal"})
	for k in locked:
		if k.i < 0:
			continue
		if mine[k.i] == 1:
			right += 1
			rev[k.i] = 1
			ev.append({"t": "right", "i": k.i, "worth": k.worth})
		else:
			rev[k.i] = 2
			ev.append({"t": "wrong", "i": k.i, "worth": k.worth})
	missed = []
	for i in n:
		if mine[i] == 1 and flag[i] == 0:
			missed.append(i)
	if not missed.is_empty():
		ev.append({"t": "missed", "cells": missed.duplicate()})
	ev.append({"t": "won" if cleared() else "short", "right": right, "target": target})
	return ev

## Run n fixed steps of the sweep clock. Returns what happened.
func advance(nn: int) -> Array:
	var ev := []
	for i in nn:
		if not live():
			break
		steps += 1
		clock -= STEP
		if clock <= 1e-9:
			ev.append({"t": "timeout"})
			ev.append_array(lock(true))
	return ev

func cleared() -> bool:
	return over() and right >= target

## How much of the job: contacts found against the goal.
func share() -> float:
	return clampf(float(right) / maxf(1, target), 0.0, 1.0)

## How comfortably (for the rating): sweeps to spare and contacts past the
## goal. Two sweeps early with every contact right is clearly cruising.
func spare_share() -> float:
	if not cleared():
		return 0.0
	var early := clampf(float(waves - turn), 0.0, 2.0)
	var extra := float(right - target) / maxf(1, mines - target)
	return clampf(0.2 * early + 0.3 * extra, 0.0, 1.0)

func score() -> int:
	var t := 0
	for k in locked:
		if k.i >= 0 and rev.get(k.i, 0) == 1:
			t += 100 * int(k.worth)
	return t

func clock_share() -> float:
	return clampf(clock / maxf(0.01, think * (float(p.last_x) if last_wave() else 1.0)), 0.0, 1.0)

func clone() -> Sweep:
	var s := Sweep.new()
	for k in ["rs", "grade", "w", "h", "n", "mines", "target", "ptr", "waves", "turn", "worth", "per", "think",
			"clock", "steps", "state", "right", "lost", "solve_turn"]:
		s.set(k, get(k))
	s.p = p
	s.mine = mine
	s.num = num
	s.order = order
	s.st = st.duplicate()
	s.clue = clue.duplicate()
	s.src = src.duplicate()
	s.flag = flag.duplicate()
	s.pending = pending.duplicate()
	s.locked = locked.duplicate(true)
	s.fresh = fresh.duplicate()
	s.rev = rev.duplicate()
	s.missed = missed.duplicate()
	return s
