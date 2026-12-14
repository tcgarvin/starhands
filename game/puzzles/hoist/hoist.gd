class_name Hoist
extends RefCounted
## Hoist: the Cargo station's puzzle. A port of Tim's Logjam (version 1 with
## pass, docs/cargo/logjam/), reframed as working a ship's hold at the dock
## (docs/cargo/README.md). Pure rules, no nodes, seeded and deterministic in
## fixed steps, so a shift can be replayed from its action log and checked.
##
## The hold, side on: 8 bays wide, 10 tiers deep. Crates lie flat, 1 to 4
## bays long. Slide one crate sideways as far as it will go through open
## floor; it can't pass another. Anything with nothing under it drops. A tier
## full from wall to wall is lashed as one load and the crane takes it; what
## was above drops, and can fill another tier (a chain). After every move the
## lift brings the next tier up from the dock and pushes the stack up one;
## it's shown under the hold before it comes. Wait too long and it comes
## anyway (the lift clock). Push the stack past the hatch and the shift ends.
##
## The job: the gold crates, tagged off the ship's manifest (contract cargo,
## goods to sell, her own stores), in batches. A batch's first crate is in
## the bottom tier, the next in the waiting tier, the rest come up one a
## tier. Each is moved when its tier goes. Move a whole batch and the lift
## clears down: everything above the lowest few tiers goes, and the next
## batch starts coming up (Logjam's jam breaking). Chains:
## the second clear of a move also takes the lowest job crate outright, the
## third two more, the fourth three. Slings (Logjam's kegs) take the tiers
## above and below with them. Ballast (snags) can't be slid.
##
## Differences from Logjam, all deliberate (docs/cargo/README.md):
## - A shift is a few batches (Logjam's levels) at one grade, capped by what's
##   left on her manifest (Codex: the last crates of a turnaround make a short
##   shift that sends her off).
## - Difficulty comes from `grade` (HoistCurve), a long gentle curve.
## - Time moves only in whole fixed steps (STEP). The log is
##   [["s", n], ["m", id, x], ["p"]]: steps, slide crate id to x, pass.
## - Every crate the crane takes counts: those are real crates off the ship's
##   manifest (Tim, 14 Dec 2026: a shift concretely moves cargo).

const MASK := 0xffffffff
const STEP := 1.0 / 60.0
const PAD := 2

const CRATE := 0
const KEY := 1
const SLING := 2
const BALLAST := 3

const STRIKE_FROM := 2
const KEY_LEN_MAX := 3
const SLING_MAX := 2

# --- state -------------------------------------------------------------------
var rs := 1
var grade := 1
var p := {}                    # HoistCurve.params
var w := 8
var h := 10
var bars: Array = []           # {id, x, y, len, k}
var next: Array = []           # the waiting tier: {x, len, k}
var next_id := 1
var keys_total := 0            # gold crates this shift, all batches
var keys_left := 0
var keys_to_come := 0          # of this batch, not up yet
var batch := 0                 # 0-based batch now
var sizes: Array = []          # gold crates in each batch
var batch_left := 0
var moves := 0
var passes := 0
var rows := 0                  # tiers the lift has brought up
var fresh := true              # the clock waits for the first move
var think := 22.0
var clock := 22.0
var steps := 0
var over := false              # pushed past the hatch
var crates := 0                # crates the crane has taken this shift
var tiers := 0                 # tiers cleared
var best_chain := 0
var peak := 0                  # the highest the stack stood, in tiers
var score := 0
var intro := ""                # "sling"/"ballast": the first tier at a grade that brings one
var no_rise := false           # help demos: the lift stays down

## cap: the most gold crates to deal (what's left on her manifest; 0 = no cap).
static func create(seed: int, grade_: int, cap := 0) -> Hoist:
	var s := Hoist.new()
	s.rs = seed & MASK
	s.grade = maxi(1, grade_)
	s.p = HoistCurve.params(s.grade)
	var total: int = int(s.p.keys) * int(s.p.batches)
	if cap > 0:
		total = mini(total, cap)
	while total > 0:
		s.sizes.append(mini(int(s.p.keys), total))
		total -= int(s.p.keys)
	if s.sizes.is_empty():
		s.sizes = [1]
	for n in s.sizes:
		s.keys_total += int(n)
	s.think = float(s.p.think)
	s.clock = s.think
	s.intro = String(s.p.fresh) if String(s.p.fresh) in ["sling", "ballast"] else ""
	s._deal()
	return s

# --- rng ---------------------------------------------------------------------
func rnd() -> float:
	rs = (rs + 0x6D2B79F5) & MASK
	var a := _imul(rs ^ (rs >> 15), 1 | rs)
	a = ((a + _imul(a ^ (a >> 7), 61 | a)) & MASK) ^ a
	return float((a ^ (a >> 14)) & MASK) / 4294967296.0

static func _imul(a: int, b: int) -> int:
	return ((a & MASK) * (b & MASK)) & MASK

func _pick(weights: Dictionary, mx := 99) -> int:
	var tot := 0.0
	var ks := []
	for k in weights:
		if int(k) <= mx:
			tot += float(weights[k])
			ks.append(int(k))
	var r := rnd() * tot
	for k in ks:
		r -= float(weights[k])
		if r < 0.0:
			return k
	return ks[-1]

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := int(floor(rnd() * (i + 1)))
		var t = a[i]
		a[i] = a[j]
		a[j] = t

# --- queries -----------------------------------------------------------------
func live() -> bool:
	return not over and keys_left > 0

func cleared() -> bool:
	return keys_total > 0 and keys_left <= 0

func freed() -> int:
	return keys_total - keys_left

## Share of the job done, 0..1.
func share() -> float:
	return float(freed()) / maxf(1.0, keys_total)

## How comfortably: the closest the stack came to the hatch. Never above
## four tiers reads 1.0; touching the top row reads 0.
func spare_share() -> float:
	if not cleared():
		return 0.0
	return clampf(float(h - 1 - peak) / float(h - 5), 0.0, 1.0)

## Tiers the stack stands (0 = the hold is empty).
func height() -> int:
	var top := h
	for b in bars:
		top = mini(top, int(b.y))
	return h - top

func bar(id: int) -> Dictionary:
	for b in bars:
		if int(b.id) == id:
			return b
	return {}

## Occupancy with PAD spare tiers above the hatch: cell -> crate id (0 empty).
func grid() -> PackedInt32Array:
	var g := PackedInt32Array()
	g.resize(w * (h + PAD))
	for b in bars:
		var o: int = (int(b.y) + PAD) * w + int(b.x)
		for i in int(b.len):
			g[o + i] = int(b.id)
	return g

func _count(k: int) -> int:
	var n := 0
	for b in bars:
		if int(b.k) == k:
			n += 1
	for u in next:
		if int(u.k) == k:
			n += 1
	return n

## How far a crate can slide: [lowest x, highest x].
func slide_range(b: Dictionary, g := PackedInt32Array()) -> Array:
	if g.is_empty():
		g = grid()
	if int(b.k) == BALLAST:
		return [int(b.x), int(b.x)]
	var o: int = (int(b.y) + PAD) * w
	var lo: int = int(b.x)
	var hi: int = int(b.x)
	while lo - 1 >= 0 and g[o + lo - 1] == 0:
		lo -= 1
	while hi + int(b.len) < w and g[o + hi + int(b.len)] == 0:
		hi += 1
	return [lo, hi]

## Every legal slide: [{id, x}].
func legal() -> Array:
	var g := grid()
	var out := []
	for b in bars:
		if int(b.y) < 0:
			continue
		var r := slide_range(b, g)
		for x in range(r[0], r[1] + 1):
			if x != int(b.x):
				out.append({"id": int(b.id), "x": x})
	return out

# --- dealing ------------------------------------------------------------------
func _gen_row(force := -1, no_key := false) -> Array:
	var cells: int = w - _pick(p.gap_w)
	var units := []
	if force == SLING or (float(p.sling) > 0.0 and rnd() < float(p.sling) and _count(SLING) < SLING_MAX):
		units.append({"len": 1, "k": SLING})
		cells -= 1
	if force == BALLAST or (float(p.ballast) > 0.0 and rnd() < float(p.ballast) and _count(BALLAST) < int(p.ballast_max)):
		units.append({"len": 1, "k": BALLAST})
		cells -= 1
	while cells > 0:
		var l := _pick(p.len_w, mini(4, cells))
		units.append({"len": l, "k": CRATE})
		cells -= l
	var used := 0
	for u in units:
		used += int(u.len)
	for i in range(used, w):
		units.append(null)
	_shuffle(units)
	var row := []
	var x := 0
	for u in units:
		if u == null:
			x += 1
		else:
			row.append({"x": x, "len": int(u.len), "k": int(u.k)})
			x += int(u.len)
	if not no_key:
		_mark_key(row)
	return row

## One of the job's crates that hasn't come up yet goes into this tier.
func _mark_key(row: Array) -> void:
	if keys_to_come <= 0:
		return
	var c := row.filter(func(u): return int(u.k) == CRATE and int(u.len) >= 2 and int(u.len) <= KEY_LEN_MAX)
	if c.is_empty():
		c = row.filter(func(u): return int(u.k) == CRATE)
	if c.is_empty():
		return
	var u: Dictionary = c[int(floor(rnd() * c.size()))]
	u.k = KEY
	keys_to_come -= 1

func _deal() -> void:
	bars = []
	next = []
	for r in int(p.start_rows):
		for u in _gen_row(-1, true):
			bars.append({"id": next_id, "x": u.x, "y": h - 1 - r, "len": u.len, "k": u.k})
			next_id += 1
	for guard in 50:
		var f := _full_rows(_settle(null))
		if f.is_empty():
			break
		for y in f.full:
			var c := bars.filter(func(b): return int(b.y) == y)
			var b: Dictionary = c[int(floor(rnd() * c.size()))]
			bars.erase(b)
	next = _gen_row(-1, true)
	keys_left = keys_total
	_start_batch()

## A batch's gold crates: one in the bottom tier, one in the waiting tier,
## the rest to come.
func _start_batch() -> Array:
	batch_left = int(sizes[batch])
	keys_to_come = batch_left
	var ids := []
	var c := bars.filter(func(b): return int(b.k) == CRATE and int(b.y) == h - 1 and int(b.len) >= 2 and int(b.len) <= KEY_LEN_MAX)
	if c.is_empty():
		c = bars.filter(func(b): return int(b.k) == CRATE and int(b.y) == h - 1)
	if not c.is_empty():
		var b: Dictionary = c[int(floor(rnd() * c.size()))]
		b.k = KEY
		ids.append(int(b.id))
		keys_to_come -= 1
	_mark_key(next)
	fresh = true
	return ids

## The batch is moved: the lift clears down to the lowest tiers and the next
## batch starts.
func _clear_down(ev: Array) -> void:
	_settle(ev)
	var cut: int = h - int(p.keep)
	var washed := []
	var keep := []
	for b in bars:
		(washed if int(b.y) < cut else keep).append(b)
	bars = keep
	batch += 1
	var ids := _start_batch()
	clock = think
	ev.append({"t": "batch", "batch": batch, "washed": washed.map(func(b): return int(b.id)), "gone": washed.map(func(b): return b.duplicate()), "key_ids": ids,
		"next": next.map(func(u): return u.duplicate())})

# --- rules --------------------------------------------------------------------
## Drop everything with nothing under it. Returns the grid.
func _settle(ev) -> PackedInt32Array:
	var g := grid()
	var m := []
	var order := bars.duplicate()
	order.sort_custom(func(a, b): return int(a.y) > int(b.y))
	for b in order:
		var y: int = int(b.y)
		while y + 1 < h:
			var o: int = (y + 1 + PAD) * w + int(b.x)
			var free := true
			for i in int(b.len):
				if g[o + i] != 0:
					free = false
					break
			if not free:
				break
			y += 1
		if y != int(b.y):
			var o0: int = (int(b.y) + PAD) * w + int(b.x)
			var o1: int = (y + PAD) * w + int(b.x)
			for i in int(b.len):
				g[o0 + i] = 0
			for i in int(b.len):
				g[o1 + i] = int(b.id)
			m.append([int(b.id), int(b.y), y])
			b.y = y
	if not m.is_empty() and ev != null:
		ev.append({"t": "fall", "m": m})
	return g

## Full tiers and the tiers that go with them (a sling takes its neighbours).
func _full_rows(g: PackedInt32Array) -> Dictionary:
	var full := []
	for y in range(-PAD, h):
		var ok := true
		var o: int = (y + PAD) * w
		for x in w:
			if g[o + x] == 0:
				ok = false
				break
		if ok:
			full.append(y)
	if full.is_empty():
		return {}
	var rows_ := {}
	for y in full:
		rows_[y] = true
	var ch := true
	while ch:
		ch = false
		for b in bars:
			if int(b.k) == SLING and rows_.has(int(b.y)):
				for d in [-1, 1]:
					var y: int = int(b.y) + d
					if y >= -PAD and y < h and not rows_.has(y):
						rows_[y] = true
						ch = true
	return {"full": full, "rows": rows_}

func _resolve(ev: Array, wave: int) -> int:
	while true:
		var f := _full_rows(_settle(ev))
		if f.is_empty():
			break
		wave += 1
		var gone := []
		var keep := []
		for b in bars:
			(gone if f.rows.has(int(b.y)) else keep).append(b)
		bars = keep
		var key_ids := []
		var sling_ids := []
		for b in gone:
			if int(b.k) == KEY:
				key_ids.append(int(b.id))
			elif int(b.k) == SLING:
				sling_ids.append(int(b.id))
		keys_left -= key_ids.size()
		batch_left -= key_ids.size()
		crates += gone.size()
		tiers += f.rows.size()
		best_chain = maxi(best_chain, wave)
		var pts: int = 100 * f.rows.size() * int(pow(2, wave - 1)) + 150 * key_ids.size()
		score += pts
		var rl: Array = f.rows.keys()
		rl.sort()
		ev.append({"t": "clear", "wave": wave, "rows": rl, "full": f.full, "ids": gone.map(func(b): return int(b.id)),
			"gone": gone.map(func(b): return b.duplicate()),
			"key_ids": key_ids, "sling_ids": sling_ids, "pts": pts})
		if wave >= STRIKE_FROM and keys_total > 0:
			var ids := []
			var struck := []
			for n in range(wave - STRIKE_FROM + 1, 0, -1):
				var k := {}
				for b in bars:
					if int(b.k) == KEY and (k.is_empty() or int(b.y) > int(k.y) or (int(b.y) == int(k.y) and int(b.x) < int(k.x))):
						k = b
				if k.is_empty():
					break
				bars.erase(k)
				keys_left -= 1
				batch_left -= 1
				crates += 1
				ids.append(int(k.id))
				struck.append(k.duplicate())
			if not ids.is_empty():
				score += 150 * ids.size()
				ev.append({"t": "strike", "ids": ids, "wave": wave, "gone": struck})
		if batch_left <= 0:
			break
	return wave

func _rise(ev: Array, wave: int) -> int:
	if no_rise:
		return wave
	for b in bars:
		b.y = int(b.y) - 1
	var add := []
	for u in next:
		add.append({"id": next_id, "x": int(u.x), "y": h - 1, "len": int(u.len), "k": int(u.k)})
		next_id += 1
	bars.append_array(add)
	rows += 1
	peak = maxi(peak, height())
	var force := -1
	if intro == "sling":
		force = SLING
	elif intro == "ballast":
		force = BALLAST
	intro = ""
	next = _gen_row(force)
	clock = think
	ev.append({"t": "rise", "add": add.map(func(b): return b.duplicate()), "next": next.map(func(u): return u.duplicate())})
	return _resolve(ev, wave)

## After anything: the job done, the stack past the hatch, or nothing that
## can slide (then the lift comes up at once, so there's always a move).
func _finish(ev: Array) -> void:
	for guard in 20:
		if cleared():
			_settle(ev)
			ev.append({"t": "done", "empty": h - height()})
			return
		if batch_left <= 0:
			_clear_down(ev)
			_resolve(ev, 0)
			continue
		for b in bars:
			if int(b.y) < 0:
				over = true
				ev.append({"t": "over"})
				return
		if no_rise or not legal().is_empty():
			return
		_rise(ev, 0)

## Slide crate id to x. Returns the events, or null if it's not legal.
func move(id: int, x: int) -> Variant:
	if not live():
		return null
	var b := bar(id)
	if b.is_empty() or int(b.y) < 0:
		return null
	var r := slide_range(b)
	if x == int(b.x) or x < r[0] or x > r[1]:
		return null
	var ev := [{"t": "slide", "id": id, "from": int(b.x), "to": x}]
	b.x = x
	moves += 1
	fresh = false
	var wave := _resolve(ev, 0)
	if batch_left > 0:
		_rise(ev, wave)
	_finish(ev)
	return ev

## Take the next tier now without sliding anything (hold PASS).
func pass_tier() -> Array:
	if not live():
		return []
	fresh = false
	passes += 1
	var ev := []
	_rise(ev, 0)
	_finish(ev)
	return ev

## Run n fixed steps of the lift clock. Returns the events of any tier the
## clock sent up.
func advance(n: int) -> Array:
	var ev := []
	for i in n:
		if not live():
			break
		steps += 1
		if fresh:
			continue
		clock -= STEP
		if clock <= 0.0:
			ev.append({"t": "timeout"})
			_rise(ev, 0)
			_finish(ev)
	return ev

## Where a slide would leave the crate and which tiers would go first (first
## wave only: the chain is for you to see).
func preview(id: int, x: int) -> Dictionary:
	var c := clone()
	var b := c.bar(id)
	if b.is_empty():
		return {}
	b.x = x
	var f := c._full_rows(c._settle(null))
	var rws: Array = [] if f.is_empty() else f.rows.keys()
	var keys := 0
	for q in c.bars:
		if int(q.k) == KEY and rws.has(int(q.y)):
			keys += 1
	return {"y": int(b.y), "rows": rws, "keys": keys}

func clone() -> Hoist:
	var c := Hoist.new()
	for k in ["rs", "grade", "p", "w", "h", "next_id", "keys_total", "keys_left", "keys_to_come", "batch", "batch_left", "moves", "passes",
			"rows", "fresh", "think", "clock", "steps", "over", "crates", "tiers", "best_chain", "peak", "score", "intro"]:
		c.set(k, get(k))
	c.sizes = sizes.duplicate()
	c.bars = bars.map(func(b): return b.duplicate())
	c.next = next.map(func(u): return u.duplicate())
	return c
