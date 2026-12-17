class_name BurnBots
extends RefCounted
## Bots for calibrating Burn's curve (game/tools/burn_sim.gd), for tests and
## for the --demo screen. Ported from Scurry's sim (knowledge/claude).
##   idle     never taps
##   casual   sets one section right every ~0.95 s, looks 4 ahead, sometimes boosts
##   regular  every ~0.6 s, looks 6 ahead, boosts with 6 in hand
##   keen     every ~0.35 s, looks 10 ahead and counts open floor beyond
## They never mis-read a bend; a person thinks more slowly but sees a pocket
## coming better.

static var HOME_W := 0.5
const BOTS := {
	"idle": {"every": 9.0, "idle": true},
	"casual": {"every": 0.95, "depth": 4, "enough": 3, "crumb_w": 1.5, "space_w": 0.05, "cross_w": 0.0, "dash_at": 5, "dash_p": 0.3, "miss": 0.15},
	"regular": {"every": 0.6, "depth": 6, "enough": 6, "crumb_w": 3.0, "space_w": 0.05, "cross_w": 1.0, "dash_at": 6, "dash_p": 0.8, "miss": 0.06},
	"keen": {"every": 0.35, "depth": 10, "enough": 10, "crumb_w": 4.0, "space_w": 0.15, "cross_w": 3.0, "dash_at": 8, "dash_p": 1.0, "miss": 0.02},
}

## The best way on from here, trying every turn at each tile that can still
## be turned. {score, len, crumbs, dead, sets: [{c, r}]} or {}.
static func plan(s: Burn, opt := {}) -> Dictionary:
	var ctx := {"s": s, "depth": int(opt.get("depth", 5)), "crumb_w": float(opt.get("crumb_w", 3.0)),
		"alive_w": float(opt.get("alive_w", 2.0)), "space_w": float(opt.get("space_w", 0.0)),
		"cross_w": float(opt.get("cross_w", 0.0)), "best": {}, "sets": [], "over": {}, "sel": {},
		"home": _home_map(s)}
	_go(ctx, s.run.c, s.run.to, ctx.depth, 0, 0, 0)
	return ctx.best

## Once the port is open: how many sections each cell is from it, going
## round slag and live trail (a cross can still be crossed). {} until then.
static func _home_map(s: Burn) -> Dictionary:
	if s.port < 0 or not s.port_open():
		return {}
	var dist := {s.port: 0}
	var q := [s.port]
	var k := 0
	while k < q.size():
		var a: int = q[k]
		k += 1
		for d in 4:
			var b := s.nb(a, d)
			if b < 0 or dist.has(b):
				continue
			var tile: Dictionary = s.cells[b]
			dist[b] = int(dist[a]) + 1
			if tile.k == "#" or (tile.used and tile.k != "X"):
				continue   # can be stood on (it's where the burn is) but not crossed
			q.append(b)
	return dist

static func _space(ctx: Dictionary, c: int, to: int) -> int:
	var s: Burn = ctx.s
	var n0 := s.nb(c, to)
	if n0 < 0:
		return 0
	var seen := {n0: true}
	var q := [n0]
	var k := 0
	var cnt := 0
	while k < q.size():
		var a: int = q[k]
		k += 1
		var tile: Dictionary = s.cells[a]
		if tile.k == "#" or tile.k == "S" or tile.k == "E":
			continue
		if (int(tile.used) | int(ctx.over.get(a, 0))) and tile.k != "X":
			continue
		cnt += 1
		for d in 4:
			var b := s.nb(a, d)
			if b >= 0 and not seen.has(b):
				seen[b] = true
				q.append(b)
	return cnt

static func _leaf(ctx: Dictionary, c: int, to: int, n: int, crumbs: int, crosses: int, dead: bool) -> void:
	var sc: float = n + crumbs * ctx.crumb_w + crosses * ctx.cross_w + (0.0 if dead else ctx.alive_w)
	if ctx.space_w > 0.0 and not dead:
		sc += ctx.space_w * _space(ctx, c, to)
	if not ctx.home.is_empty():
		# the gauge is full: head for the exhaust port, round what's in the way,
		# and never into a dead end to get there
		sc -= HOME_W * float(ctx.home.get(c, 40)) + (60.0 if dead else 0.0)
	if ctx.best.is_empty() or sc > ctx.best.score:
		ctx.best = {"score": sc, "len": n, "crumbs": crumbs, "dead": dead, "sets": ctx.sets.duplicate(true)}

static func _go(ctx: Dictionary, c: int, to: int, d: int, n: int, crumbs: int, crosses: int) -> void:
	var s: Burn = ctx.s
	if d == 0:
		_leaf(ctx, c, to, n, crumbs, crosses, false)
		return
	var nx := s.nb(c, to)
	if nx < 0:
		_leaf(ctx, c, to, n, crumbs, crosses, true)
		return
	var tile: Dictionary = s.cells[nx]
	if tile.k == "E":
		if s.port_open():
			_leaf(ctx, nx, to, n + 1 + 100, crumbs, crosses, false)   # home
		else:
			_leaf(ctx, c, to, n, crumbs, crosses, true)
		return
	var side := Burn.opp(to)
	var mask: int = int(tile.used) | int(ctx.over.get(nx, 0))
	var rs := []
	if ctx.sel.has(nx):
		rs = [ctx.sel[nx]]
	elif Burn.can_turn(tile):
		var r0: int = tile.r
		rs = [r0, (r0 + 1) & 3, (r0 + 2) & 3, (r0 + 3) & 3] if tile.k == "L" else [r0 & 1, (r0 + 1) & 1]
	else:
		rs = [tile.r]
	var opts := []
	for r in rs:
		var wv := Burn.way_in(tile, side, mask, r)
		if not wv.is_empty():
			opts.append({"r": r, "ci": wv.ci, "out": wv.out})
	if opts.is_empty():
		_leaf(ctx, c, to, n, crumbs, crosses, true)
		return
	for o in opts:
		var had = ctx.sel.get(nx)
		var had_o: int = int(ctx.over.get(nx, 0))
		ctx.sel[nx] = o.r
		ctx.over[nx] = had_o | (1 << int(o.ci))
		ctx.sets.append({"c": nx, "r": o.r})
		_go(ctx, nx, o.out, d - 1, n + 1, crumbs + (1 if (tile.crumb or tile.get("swap", 0)) and not had_o else 0), crosses + (1 if mask else 0))
		ctx.sets.pop_back()
		ctx.over[nx] = had_o
		if had == null:
			ctx.sel.erase(nx)
		else:
			ctx.sel[nx] = had

## A tile worth a tap now: the first on the best way ahead not yet set right.
static func hint(s: Burn) -> int:
	if not s.live():
		return -1
	var pl := plan(s, {"depth": 6})
	if pl.is_empty():
		return -1
	for st in pl.sets:
		if Burn.taps_to(s.cells[st.c], st.r):
			return st.c
	return -1

## One decision. Returns the actions taken, as log entries.
static func act(s: Burn, rng: RandomNumberGenerator, b: Dictionary) -> Array:
	var out := []
	if b.get("idle", false):
		return out
	var lead := int(s.fate().slack)
	if s.state == "play" and not s.dash and lead >= b.dash_at and rng.randf() < b.dash_p:
		if s.boost(true) == "on":
			out.append(["d", 1])
		return out
	if rng.randf() < b.miss:
		return out
	var pl := plan(s, {"depth": b.depth, "crumb_w": b.crumb_w, "space_w": b.space_w, "cross_w": b.cross_w})
	if pl.is_empty():
		return out
	if lead >= b.enough and pl.len <= lead and (not s.port_open() or s.fate().kind == "home"):
		return out
	for st in pl.sets:
		var k := Burn.taps_to(s.cells[st.c], st.r)
		if k:
			for i in k:
				if s.rotate(st.c).ok:
					out.append(["r", st.c])
			return out
	if s.state == "play" and not s.dash and lead >= maxi(3, b.dash_at - 3) and rng.randf() < b.dash_p * 0.5:
		if s.boost(true) == "on":
			out.append(["d", 1])
	return out

## Play one floor to the end, logging like the screen does. Returns the
## outcome summary and the log.
static func play(kind: String, seed: int, grade: int) -> Dictionary:
	var s := Burn.create(seed, grade)
	var b: Dictionary = BOTS[kind]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 7 + 13
	var log := []
	var next := 0.6
	var clock := 0.0
	var pending := 0
	while not s.over() and clock < 600.0:
		s.advance(2)
		pending += 2
		clock += 2 * Burn.STEP
		if clock >= next and not s.over():
			var acts := act(s, rng, b)
			if not acts.is_empty():
				log.append(["s", pending])
				pending = 0
				log.append_array(acts)
			next = clock + float(b.every) * (0.75 + rng.randf() * 0.5)
	if pending > 0:
		log.append(["s", pending])
	return {"won": s.cleared(), "share": s.share(), "spare": s.spare_share(), "t": s.t, "why": s.why,
		"stats": s.stats, "credit": s.credit, "goal": s.goal, "log": log, "trips": s.tripped}
