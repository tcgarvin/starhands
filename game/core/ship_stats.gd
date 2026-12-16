class_name ShipStats
extends RefCounted
## What hands do for a ship (Tim, 13 Dec 2026; docs/robot-crews-speed.md).
##
## Every station on every ship is worked by the ship's robot, which keeps her
## moving at robot speed (x1). A hand's finished shift adds a boost to that
## station's seat (0..CAP). Above zero, a boost fades exponentially; while
## the ship is docked it holds, so dockside work charges her for departure.
## A stat is a weighted mix of station boosts:
##
##   speed = 1 + RANGE * sum(w_s * boost_s) / sum(w_s)
##
## over the stations the ship has (and that have a puzzle yet, while we
## build). Every station flat out = 1 + RANGE = x80 (Tim, 15 Dec 2026: robots
## fly at half their old pace and the cap went up from 10 to 40 times that old
## pace, so one hand can't quite max a ship alone but a crew can). What's
## left of a boost when she docks carries over to her next crossing
## (World.chain).
##
## A station's boost is all its seats' together, up to CAP: a second hand
## there adds to the first, and an empty second seat costs nothing.
##
## Pure functions of (ship data, departure time, the voyage's shift events),
## so a server replays exactly what the client shows. An event is
## {t, station, seat, gain}. Tuning lives in CFG and WEIGHTS only.

const CFG := {
	"range": 79.0,           # full crew = 1 + range times robot speed
	"cap": 1.0,              # most boost a station can hold
	"gain": 0.17,            # boost from one quality-1.0 shift
	"half_life": 300.0,      # seconds for a boost to halve (in flight)
	"hold_docked": true,     # boosts don't fade until she casts off
	"partial": 0.8,          # an unfinished panel: quality = partial * lit share
	"spare_bonus": 0.2,      # a clear with all charge left adds this much
	"grade_step": 0.08,      # each grade above 1 adds this to quality
	"rested_floor": 0.5,     # a hand with no rest left still does this much
	"only_built": true,      # weigh only stations that have a puzzle yet
}

## stat -> {station: weight}. Cargo will feed other stats later.
const WEIGHTS := {
	"speed": {"helm": 0.35, "engine": 0.35, "electrical": 0.30},
}

static func tau() -> float:
	return CFG.half_life / log(2.0)

## How much one shift is worth, before the cap. rested 0..1.
static func quality(cleared: bool, lit_share: float, spare_share: float, grade: int, rested: float) -> float:
	var perf: float = (1.0 + CFG.spare_bonus * clampf(spare_share, 0.0, 1.0)) if cleared else CFG.partial * clampf(lit_share, 0.0, 1.0)
	var gf: float = 1.0 + CFG.grade_step * (maxi(1, grade) - 1)
	var rf: float = CFG.rested_floor + (1.0 - CFG.rested_floor) * clampf(rested, 0.0, 1.0)
	return perf * gf * rf

static func gain(q: float) -> float:
	return CFG.gain * q

## The stations whose boosts move `stat` on this ship, with their weights.
static func weights(ship: Dictionary, stat := "speed") -> Dictionary:
	var out := {}
	for st in ship.slots:
		if WEIGHTS[stat].has(st) and (not CFG.only_built or World.STATIONS.get(st, {}).get("open", false)):
			out[st] = float(WEIGHTS[stat][st])
	return out

## Seat boosts at time t: {"station:seat": boost}. Events after t ignored.
static func seats_at(events: Array, depart: int, t: int) -> Dictionary:
	var lv := {}
	var last := -1
	for e in _sorted(events):
		if int(e.t) > t:
			break
		if e.get("grip", false):
			continue    # a Helm shift on a field multiplies her mining instead (World.mine_mult)
		_decay(lv, last, int(e.t), depart)
		last = int(e.t)
		var k := "%s:%d" % [e.station, int(e.get("seat", 0))]
		var others := 0.0    # a station never holds more than CAP between its seats
		for q in lv:
			if q != k and str(q).begins_with(str(e.station) + ":"):
				others += float(lv[q])
		lv[k] = clampf(float(lv.get(k, 0.0)) + float(e.gain), 0.0, maxf(0.0, CFG.cap - others))
	_decay(lv, last, t, depart)
	return lv

static func _decay(lv: Dictionary, from: int, to: int, depart: int) -> void:
	if from < 0:
		return
	var a := from
	if CFG.hold_docked:
		a = maxi(from, depart)
	if to <= a:
		return
	var f := exp(-float(to - a) / tau())
	for k in lv:
		lv[k] = lv[k] * f

## Weighted boost 0..1 for a stat from seat levels.
static func boost(ship: Dictionary, seats: Dictionary, stat := "speed") -> float:
	var w := weights(ship, stat)
	var tot := 0.0
	var acc := 0.0
	for st in w:
		var sum := 0.0
		for i in ship.slots.size():
			if ship.slots[i] == st:
				sum += float(seats.get("%s:%d" % [st, i], 0.0))
		tot += w[st]
		acc += w[st] * minf(CFG.cap, sum)
	return acc / tot if tot > 0.0 else 0.0

## Speed multiplier (x1 = robots) at time t.
static func speed(ship: Dictionary, events: Array, depart: int, t: int) -> float:
	return 1.0 + CFG.range * boost(ship, seats_at(events, depart, t))

## Station boost, all its seats together, 0..1 (for "Electrical 12% -> 40%").
static func station_level(ship: Dictionary, events: Array, depart: int, t: int, station: String) -> float:
	var lv := seats_at(events, depart, t)
	var sum := 0.0
	for i in ship.slots.size():
		if ship.slots[i] == station:
			sum += float(lv.get("%s:%d" % [station, i], 0.0))
	return minf(CFG.cap, sum)

## Seconds after `depart` the ship needs to cover `dist` (robot-seconds).
## Between events the boost decays as B*exp(-x/tau), so distance covered is
## x + range*B*tau*(1 - exp(-x/tau)); solved by bisection, no stepping.
static func leg_time(ship: Dictionary, events: Array, depart: int, dist: float) -> int:
	var flight: Array = _sorted(events).filter(func(e): return int(e.t) > depart)
	var t := depart
	var left := dist
	var marks := []
	for e in flight:
		marks.append(int(e.t))
	marks.append(-1)
	for m in marks:
		var b := boost(ship, seats_at(events, depart, t))
		var span := INF if m < 0 else float(m - t)
		var full := _covered(b, span) if span < INF else INF
		if full >= left:
			return t + int(ceil(_solve(b, left))) - depart
		left -= full
		t = m
	return int(dist)   # unreachable

static func _covered(b: float, x: float) -> float:
	var tu := tau()
	return x + CFG.range * b * tu * (1.0 - exp(-x / tu))

static func _solve(b: float, d: float) -> float:
	var lo := 0.0
	var hi := d   # at least x1, so never longer than d
	for i in 48:
		var mid := (lo + hi) / 2.0
		if _covered(b, mid) >= d:
			hi = mid
		else:
			lo = mid
	return hi

## Distance covered (robot-seconds) by time t on a leg that departed at depart.
static func covered_by(ship: Dictionary, events: Array, depart: int, t: int) -> float:
	if t <= depart:
		return 0.0
	var marks := []
	for e in _sorted(events):
		if int(e.t) > depart and int(e.t) < t:
			marks.append(int(e.t))
	marks.append(t)
	var at := depart
	var d := 0.0
	for m in marks:
		d += _covered(boost(ship, seats_at(events, depart, at)), float(m - at))
		at = m
	return d

static func _sorted(events: Array) -> Array:
	var ev := events.duplicate()
	ev.sort_custom(func(a, b): return int(a.t) < int(b.t))
	return ev
