class_name HelpDemo
extends Control
## A tiny looping demo for the help book and unlock cards: a real engine on a
## board laid out by hand, drawn by the real board code, played by a script
## of timed beats, with the ghost finger (the white ring from the old JS
## how-to) showing where to tap or drag. A rule change shows up here without
## redrawing anything.
##
## Subclasses (or a `setup` Callable) build the engine and board in reset(),
## and fill `beats` ([time, Callable]) and `path` (finger keyframes
## [time, Vector2, down]). The loop restarts by calling reset() again.

var loop := 5.0
var beats: Array = []
var path: Array = []
var t := 0.0
var setup: Callable          # setup.call(self): builds the scene for one loop
var tick: Callable           # tick.call(self, delta): per frame (engines with clocks)
var stage: Control           # this loop's board and anything else
var _fired := 0
var _finger: Control

func _init(sz := Vector2(136, 136)) -> void:
	size = sz
	custom_minimum_size = sz
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true

func _ready() -> void:
	_finger = Control.new()
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finger.size = size
	_finger.draw.connect(_draw_finger)
	add_child(_finger)
	_restart()

func _restart() -> void:
	t = 0.0
	_fired = 0
	beats = []
	path = []
	if has_meta("say"):
		remove_meta("say")
	if stage:
		stage.queue_free()
	stage = Control.new()
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.size = size
	add_child(stage)
	move_child(stage, 0)
	if setup.is_valid():
		setup.call(self)
	beats.sort_custom(func(a, b): return a[0] < b[0])

## Put a board in the middle of the demo.
func centre(c: Control) -> void:
	stage.add_child(c)
	c.position = ((size - c.size) / 2.0).floor()

func _process(d: float) -> void:
	t += d
	while _fired < beats.size() and t >= beats[_fired][0]:
		beats[_fired][1].call()
		_fired += 1
	if tick.is_valid():
		tick.call(self, d)
	if t >= loop:
		_restart()
	if _finger:
		_finger.queue_redraw()

## Where the finger is now: {p, down, on}.
func finger() -> Dictionary:
	if path.is_empty() or t < path[0][0] or t > path[-1][0] + 0.6:
		return {"on": false}
	var a: Array = path[0]
	var b: Array = path[0]
	for k in path:
		if k[0] <= t:
			a = k
		else:
			b = k
			break
	if a == b or a == path[-1]:
		return {"on": true, "p": a[1], "down": a[2]}
	var q := clampf((t - a[0]) / maxf(0.001, b[0] - a[0]), 0.0, 1.0)
	q = q * q * (3.0 - 2.0 * q)
	return {"on": true, "p": (a[1] as Vector2).lerp(b[1], q), "down": a[2] and b[2]}

func _draw_finger() -> void:
	if has_meta("say"):
		# a caption across the foot of the demo: a dark band, bone letters
		var f0 := PixelFont.get_font()
		var txt := String(get_meta("say"))
		var tw := f0.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		var r := Rect2(floorf((size.x - tw) / 2.0) - 3, size.y - PixelFont.ASCENT - 7, tw + 6, PixelFont.ASCENT + 5)
		_finger.draw_rect(r, Pal.VOID)
		_finger.draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), Pal.BRASS)
		_finger.draw_string(f0, Vector2(r.position.x + 3, r.position.y + 3 + PixelFont.ASCENT), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.CREAM)
	var f := finger()
	if not f.on:
		return
	var p: Vector2 = (f.p as Vector2).floor() + Vector2(0.5, 0.5)
	if f.down:
		_finger.draw_arc(p, 6, 0, TAU, 24, Color(Pal.VOID, 0.5), 3.0, false)
		_finger.draw_arc(p, 6, 0, TAU, 24, Color(Pal.BONE, 0.95), 1.0, false)
		_finger.draw_circle(p, 3, Color(Pal.BONE, 0.55))
	else:
		_finger.draw_arc(p, 8, 0, TAU, 24, Color(Pal.VOID, 0.4), 3.0, false)
		_finger.draw_arc(p, 8, 0, TAU, 24, Color(Pal.BONE, 0.9), 1.0, false)

# --- script helpers ------------------------------------------------------------------

## The finger drifts in from below-right, presses at p at time `at`, lifts.
func tap_at(p: Vector2, at: float, hold := 0.35) -> void:
	var start := Vector2(size.x * 0.85, size.y + 8)
	if path.is_empty():
		path.append([at - 1.1, start, false])
	else:
		path.append([at - 0.7, path[-1][1], false])
	path.append([at - 0.15, p, false])
	path.append([at, p, true])
	path.append([at + hold, p, true])
	path.append([at + hold + 0.15, p, false])

## The finger presses at a, drags to b over `dur`, lifts.
func drag(a: Vector2, b: Vector2, at: float, dur := 0.5) -> void:
	var start := Vector2(size.x * 0.85, size.y + 8)
	path.append([at - 1.1 if path.is_empty() else at - 0.7, start if path.is_empty() else path[-1][1], false])
	path.append([at - 0.15, a, false])
	path.append([at, a, true])
	path.append([at + dur, b, true])
	path.append([at + dur + 0.15, b, false])

## The finger leaves.
func leave(at: float) -> void:
	if not path.is_empty():
		path.append([at, path[-1][1], false])
		path.append([at + 0.8, Vector2(size.x * 0.85, size.y + 8), false])

func at(time: float, fn: Callable) -> void:
	beats.append([time, fn])
