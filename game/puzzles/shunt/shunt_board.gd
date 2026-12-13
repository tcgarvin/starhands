class_name ShuntBoard
extends Control
## Draws a Shunt panel and plays back the engine's events as pixel-stepped
## animation. Arrows in the gutters push a row or column; the board never
## predicts what a push will do (Tim: no hinting previews).

signal push_requested(move: Dictionary)
signal playback_done

const C := ShuntArt.CELL
const GUT := 11                    # arrow gutter on every side
const SIDE := GUT * 2 + C * 6      # 154

const T_PUSH := 0.10
const T_FLASH := 0.24
const T_FALL_ROW := 0.05
const T_DROP := 0.12

var s: Shunt                       # engine (truth)
var dg: Array = []                 # displayed tiles
var ddark: Array = []              # displayed dark cells
var busy := false
var enabled := true

var _queue: Array = []
var _cur := {}                     # current animation phase
var _t := 0.0
var _press := Vector2(-1, -1)

func _init() -> void:
	custom_minimum_size = Vector2(SIDE, SIDE)
	mouse_filter = Control.MOUSE_FILTER_STOP

func bind(engine: Shunt) -> void:
	s = engine
	_sync()

func _sync() -> void:
	dg = []
	for t in s.g:
		dg.append(t.duplicate() if t != null else null)
	ddark = s.dark.duplicate()
	queue_redraw()

func origin() -> Vector2i:
	return Vector2i(floori((size.x - SIDE) / 2.0), floori((size.y - SIDE) / 2.0))

func cell_pos(i: int) -> Vector2i:
	var o := origin()
	return Vector2i(o.x + GUT + (i % 6) * C, o.y + GUT + (i / 6) * C)

# --- playback ------------------------------------------------------------------
var _in_tile := {}

## Make a push on the engine and play it back. Returns the events (or null).
func push(m: Dictionary) -> Variant:
	_in_tile = s.hand.duplicate()
	var ev = s.act(m)
	if ev != null:
		play(ev)
	return ev

func play(events: Array) -> void:
	_queue = events.duplicate()
	busy = true
	_next()

func _next() -> void:
	while not _queue.is_empty():
		var e: Dictionary = _queue.pop_front()
		match e.t:
			"push":
				_cur = {"t": "push", "e": e, "dur": T_PUSH}
			"fire", "pop", "anchor":
				var cells: Array = e.get("cells", []) + e.get("stones", [])
				if e.t == "anchor":
					cells = [e.cell]
				_cur = {"t": "flash", "e": e, "cells": cells, "dur": T_FLASH}
			"fall":
				var rows := 1
				for mv in e.moved:
					rows = maxi(rows, (mv[2] - mv[1]) / 6)
				_cur = {"t": "fall", "e": e, "dur": T_FALL_ROW * rows}
			"refill":
				_cur = {"t": "drop", "e": e, "dur": T_DROP}
				for b in e.born:
					dg[b.i] = b.tile.duplicate()
			_:
				continue
		_t = 0.0
		queue_redraw()
		return
	_cur = {}
	busy = false
	_sync()
	playback_done.emit()

func _process(delta: float) -> void:
	if _cur.is_empty():
		return
	_t += delta
	if _t >= _cur.dur:
		_finish(_cur)
		_next()
	queue_redraw()

func _finish(ph: Dictionary) -> void:
	var e: Dictionary = ph.e
	match ph.t:
		"push":
			var cells := s.line_cells(e.m)
			for k in range(cells.size() - 1, 0, -1):
				dg[cells[k]] = dg[cells[k - 1]]
			dg[cells[0]] = _in_tile.duplicate()
		"flash":
			for j in ph.cells:
				dg[j] = null
			for j in e.get("lit", []) + e.get("surge", []):
				ddark[j] = false
		"fall":
			var moved := {}
			for mv in e.moved:
				moved[mv[1]] = dg[mv[1]]
			for mv in e.moved:
				dg[mv[1]] = null
			for mv in e.moved:
				dg[mv[2]] = moved[mv[1]]

# --- drawing ---------------------------------------------------------------------
func _draw() -> void:
	if s == null:
		return
	var o := origin()
	# board well
	_frame(Rect2i(o.x + GUT - 3, o.y + GUT - 3, C * 6 + 6, C * 6 + 6))
	var off := {}       # cell -> pixel offset
	var hide := {}      # cells not drawn this frame
	var flash := {}
	var k := 0.0 if _cur.is_empty() else clampf(_t / _cur.dur, 0.0, 1.0)
	if not _cur.is_empty():
		match _cur.t:
			"push":
				var m: Dictionary = _cur.e.m
				var cells := s.line_cells(m)
				var step := floori(k * C)
				var d := Vector2i(m.dir, 0) if m.axis == "r" else Vector2i(0, m.dir)
				for j in cells:
					off[j] = d * step
			"flash":
				var on := int(k * 6) % 2 == 0
				for j in _cur.cells:
					flash[j] = on
			"fall":
				for mv in _cur.e.moved:
					var rows: int = (mv[2] - mv[1]) / 6
					off[mv[1]] = Vector2i(0, floori(k * rows * C))
			"drop":
				for b in _cur.e.born:
					off[b.i] = Vector2i(0, -floori((1.0 - k) * C / 2))
	for i in 36:
		var p := cell_pos(i)
		draw_texture(ShuntArt.socket(not ddark[i]), p)
	for i in 36:
		var t = dg[i]
		if t == null or hide.has(i):
			continue
		var p: Vector2i = cell_pos(i) + off.get(i, Vector2i.ZERO) + Vector2i(3, 3)
		if flash.has(i):
			if flash[i]:
				_blob(p, Pal.CREAM)
			continue
		draw_texture(ShuntArt.tile(t.c, t.get("k", ""), t.get("sc", -1)), p)
		if ddark[i]:
			draw_texture(ShuntArt.shade(), p)
	# the hand tile sliding in during a push
	if not _cur.is_empty() and _cur.t == "push":
		var m: Dictionary = _cur.e.m
		var entry: int = s.line_cells(m)[0]
		var d := Vector2i(m.dir, 0) if m.axis == "r" else Vector2i(0, m.dir)
		var p: Vector2i = cell_pos(entry) - d * C + d * floori(k * C) + Vector2i(3, 3)
		var ht = _hand_before()
		if ht != null:
			draw_texture(ShuntArt.tile(ht.c, ht.get("k", ""), ht.get("sc", -1)), p)
	_arrows(o)

func _hand_before():
	return _in_tile

func _blob(p: Vector2i, col: Color) -> void:
	draw_rect(Rect2(p.x + 2, p.y + 1, 12, 14), col)
	draw_rect(Rect2(p.x + 1, p.y + 2, 14, 12), col)

## The board's brass bezel: 3px, light top-left, heavy bottom-right.
func _frame(r: Rect2i) -> void:
	draw_rect(Rect2(r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2), Pal.VOID)
	draw_rect(r, Pal.BRASS)
	draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 1), Pal.GOLD)
	draw_rect(Rect2(r.position.x, r.position.y, 1, r.size.y), Pal.GOLD)
	draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), Pal.RUST)
	draw_rect(Rect2(r.end.x - 1, r.position.y, 1, r.size.y), Pal.RUST)
	draw_rect(Rect2(r.position.x + 2, r.position.y + 2, r.size.x - 4, r.size.y - 4), Pal.VOID)
	draw_rect(Rect2(r.position.x + 1, r.position.y + 1, 2, 1), Pal.CREAM)

# --- arrows and input -------------------------------------------------------------
## Every push: its arrow's rect and the move.
func arrows() -> Array:
	var o := origin()
	var out := []
	for i in 6:
		var y := o.y + GUT + i * C
		var x := o.x + GUT + i * C
		out.append([Rect2i(o.x, y, GUT, C), {"axis": "r", "i": i, "dir": 1}, "r"])
		out.append([Rect2i(o.x + GUT + C * 6, y, GUT, C), {"axis": "r", "i": i, "dir": -1}, "l"])
		out.append([Rect2i(x, o.y, C, GUT), {"axis": "c", "i": i, "dir": 1}, "d"])
		out.append([Rect2i(x, o.y + GUT + C * 6, C, GUT), {"axis": "c", "i": i, "dir": -1}, "u"])
	return out

func _arrows(o: Vector2i) -> void:
	for a in arrows():
		var r: Rect2i = a[0]
		var live: bool = enabled and not busy and not s.over and not s.locked(a[1])
		var held := r.has_point(Vector2i(_press))
		var fill := Pal.GOLD if held else (Pal.BRASS if live else Pal.SLATE)
		var edge := Pal.RUST if live else Pal.DUSK
		var c := r.position + r.size / 2
		# a 5px chevron pointing into the board
		for t in 3:
			for w in range(-2 + t, 3 - t):
				var px: Vector2i
				match a[2]:
					"r": px = Vector2i(c.x - 1 + t, c.y + w)
					"l": px = Vector2i(c.x + 1 - t, c.y + w)
					"d": px = Vector2i(c.x + w, c.y - 1 + t)
					"u": px = Vector2i(c.x + w, c.y + 1 - t)
				draw_rect(Rect2(px.x, px.y, 1, 1), fill if t < 2 else edge)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_press = e.position
		else:
			var hit := arrow_at(e.position)
			if not hit.is_empty() and hit == arrow_at(_press):
				request(hit)
			_press = Vector2(-1, -1)
		queue_redraw()
		accept_event()

func arrow_at(pt: Vector2) -> Dictionary:
	for a in arrows():
		var r: Rect2i = a[0]
		if r.grow(1).has_point(Vector2i(pt)):
			return a[1]
	return {}

func request(m: Dictionary) -> void:
	if enabled and not busy and not s.over and not s.locked(m):
		push_requested.emit(m)
