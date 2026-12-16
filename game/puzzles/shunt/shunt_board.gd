class_name ShuntBoard
extends Control
## Draws a Shunt panel and plays back the engine's events as pixel-stepped
## animation. Drag a row or column to push your module in from the side you
## drag away from (Tim, 13 Dec: touch and drag, no arrows). The line slides
## under your finger and the module in hand follows it in; let go past a
## third of a cell to commit, or short of that to snap back. The board never
## predicts what a push will do (no hinting previews).

signal push_requested(move: Dictionary)
signal playback_done

const SIDE := 3 * 2 + ShuntArt.CELL * 6   # 162, the help book's panel
## Cell pitch and the lip around the cells: the help book's demo panels keep
## ShuntArt's 26 and a 3px lip; the station's board is set wider (set_cell).
var C := ShuntArt.CELL
var I := ShuntArt.INSET
var RIM := 3
const COMMIT := 0.35               # of a cell
const SLOP := 3                    # px before a drag picks its axis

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
var _drag := {}                    # {start, cell, axis, amt}
var _in_from := 0.0                # push playback starts this far through

func _init() -> void:
	custom_minimum_size = Vector2(SIDE, SIDE)
	mouse_filter = Control.MOUSE_FILTER_STOP

## Grow the cells (the parts stay their drawn size, centred in them).
func set_cell(c: int, rim: int) -> void:
	C = c
	I = (c - ShuntArt.COMP) / 2
	RIM = rim
	custom_minimum_size = Vector2(side_w(), side_h())

func bind(engine: Shunt) -> void:
	s = engine
	custom_minimum_size = Vector2(side_w(), side_h())
	_sync()

## The board's size: SIDE for the live 6x6 panel; demo panels can be smaller.
func cols() -> int:
	return s.w if s else 6

func rows_n() -> int:
	return s.h if s else 6

func side_w() -> int:
	return RIM * 2 + C * cols()

func side_h() -> int:
	return RIM * 2 + C * rows_n()

func _sync() -> void:
	dg = []
	for t in s.g:
		dg.append(t.duplicate() if t != null else null)
	ddark = s.dark.duplicate()
	queue_redraw()

func origin() -> Vector2i:
	return Vector2i(floori((size.x - side_w()) / 2.0), floori((size.y - side_h()) / 2.0))

func cell_pos(i: int) -> Vector2i:
	var o := origin()
	return Vector2i(o.x + RIM + (i % cols()) * C, o.y + RIM + (i / cols()) * C)

# --- playback ------------------------------------------------------------------
var _in_tile := {}

## Make a push on the engine and play it back. Returns the events (or null).
func push(m: Dictionary, from := 0.0) -> Variant:
	_in_tile = s.hand.duplicate()
	var ev = s.act(m)
	if ev != null:
		_in_from = from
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
				_t = _in_from * T_PUSH
				_in_from = 0.0
				queue_redraw()
				return
			"fire", "pop", "anchor":
				var cells: Array = e.get("cells", []) + e.get("stones", []) + e.get("swept", [])
				if e.t == "anchor":
					cells = [e.cell]
				_cur = {"t": "flash", "e": e, "cells": cells, "dur": T_FLASH}
			"fall":
				var rows := 1
				for mv in e.moved:
					rows = maxi(rows, (mv[2] - mv[1]) / cols())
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
		if _arc_shown():
			queue_redraw()     # the arc's sparks flicker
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
					var rows: int = (mv[2] - mv[1]) / cols()
					off[mv[1]] = Vector2i(0, floori(k * rows * C))
			"drop":
				for b in _cur.e.born:
					off[b.i] = Vector2i(0, -floori((1.0 - k) * C / 2))
	var drag_in := {}
	if _cur.is_empty() and _drag.get("axis", "") != "":
		var amt := int(_drag.amt)
		var line := _line(_drag)
		var d := Vector2i(amt, 0) if _drag.axis == "r" else Vector2i(0, amt)
		for j in line:
			off[j] = d
		if amt != 0:
			var unit := Vector2i(1, 0) if _drag.axis == "r" else Vector2i(0, 1)
			var entry: int = line[0] if amt > 0 else line[-1]
			drag_in = {"p": cell_pos(entry) + unit * (-C if amt > 0 else C) + d + Vector2i(I, I)}
	for i in cols() * rows_n():
		var p := cell_pos(i)
		# two kinds of cell: needs work (dark) or fine (warm)
		draw_texture(ShuntArt.socket("dark" if ddark[i] else "lit", C - 2), p + Vector2i(1, 1))
	# the arc: once it is live, the dead sockets spark at their edges, where a
	# pop beside them would jump across
	if _arc_shown():
		var tick := Time.get_ticks_msec() / 140
		for i in cols() * rows_n():
			if ddark[i]:
				_sparks(cell_pos(i), i + tick)
	# the line being dragged: a raised track along its edges
	if _cur.is_empty() and _drag.get("axis", "") != "":
		var line := _line(_drag)
		var a := cell_pos(line[0])
		var b := cell_pos(line[-1]) + Vector2i(C, C)
		var col := Pal.CELADON if absf(_drag.amt) >= C * COMMIT else Pal.SEAFOAM
		draw_rect(Rect2(a.x, a.y, b.x - a.x, 1), col)
		draw_rect(Rect2(a.x, b.y - 1, b.x - a.x, 1), col)
		draw_rect(Rect2(a.x, a.y, 1, b.y - a.y), col)
		draw_rect(Rect2(b.x - 1, a.y, 1, b.y - a.y), col)
	for i in cols() * rows_n():
		var t = dg[i]
		if t == null or hide.has(i):
			continue
		var p: Vector2i = cell_pos(i) + off.get(i, Vector2i.ZERO) + Vector2i(I, I)
		if flash.has(i):
			_pop(p, t, int(k * 4.0))
			continue
		_clip(ShuntArt.tile(t.c, t.get("k", ""), t.get("sc", -1), _dark_at(p)), p)
	# the hand tile sliding in during a push
	if not _cur.is_empty() and _cur.t == "push":
		var m: Dictionary = _cur.e.m
		var entry: int = s.line_cells(m)[0]
		var d := Vector2i(m.dir, 0) if m.axis == "r" else Vector2i(0, m.dir)
		var p: Vector2i = cell_pos(entry) - d * C + d * floori(k * C) + Vector2i(I, I)
		var ht = _hand_before()
		if ht != null:
			_clip(ShuntArt.tile(ht.c, ht.get("k", ""), ht.get("sc", -1), _dark_at(p)), p)
	if not drag_in.is_empty() and not s.hand.is_empty():
		var h := s.hand
		_clip(ShuntArt.tile(h.c, h.get("k", ""), h.get("sc", -1), _dark_at(drag_in.p)), drag_in.p)

func _hand_before():
	return _in_tile

## Whether the board shows the arc: it is live in the engine and the panel on
## screen has caught up (not mid-playback).
func _arc_shown() -> bool:
	return s != null and _cur.is_empty() and s.arc_live()

## Little arcs on the rim of a dead socket: a short bright mark at the middle
## of each edge, stepping along so the socket looks live with current.
func _sparks(p: Vector2i, phase: int) -> void:
	var n := C - 2
	var m := 1 + n / 2                    # edge middle, in the cell
	var j := (phase % 3) * 3 - 3          # -3, 0, 3: the mark steps along
	var hot := Pal.CREAM if phase % 2 == 0 else Pal.GOLD
	# a charged rim, so the socket reads as live from across the panel
	draw_rect(Rect2(p.x + 1, p.y + 1, n, 1), Pal.OCHRE)
	draw_rect(Rect2(p.x + 1, p.y + n, n, 1), Pal.OCHRE)
	draw_rect(Rect2(p.x + 1, p.y + 1, 1, n), Pal.OCHRE)
	draw_rect(Rect2(p.x + n, p.y + 1, 1, n), Pal.OCHRE)
	draw_rect(Rect2(p.x + m + j - 2, p.y + 1, 5, 1), hot)
	draw_rect(Rect2(p.x + m - j - 2, p.y + n, 5, 1), hot)
	draw_rect(Rect2(p.x + 1, p.y + m - j - 2, 1, 5), hot)
	draw_rect(Rect2(p.x + n, p.y + m + j - 2, 1, 5), hot)

## A part popping: it charges (bright outline), bursts, and sparks out.
func _pop(p: Vector2i, t: Dictionary, stage: int) -> void:
	var c := Vector2i(p.x + 9, p.y + 9)
	match stage:
		0:
			_clip(ShuntArt.tile(t.c, t.get("k", ""), t.get("sc", -1), _dark_at(p)), p)
			draw_rect(Rect2(p.x, p.y, 18, 1), Pal.BONE)
			draw_rect(Rect2(p.x, p.y + 17, 18, 1), Pal.BONE)
			draw_rect(Rect2(p.x, p.y, 1, 18), Pal.BONE)
			draw_rect(Rect2(p.x + 17, p.y, 1, 18), Pal.BONE)
		1:
			draw_rect(Rect2(c.x - 7, c.y - 6, 14, 12), Pal.CREAM)
			draw_rect(Rect2(c.x - 6, c.y - 7, 12, 14), Pal.CREAM)
			draw_rect(Rect2(c.x - 4, c.y - 4, 8, 8), Pal.BONE)
		2:
			draw_rect(Rect2(c.x - 4, c.y - 3, 8, 6), Pal.GOLD)
			draw_rect(Rect2(c.x - 3, c.y - 4, 6, 8), Pal.GOLD)
			draw_rect(Rect2(c.x - 2, c.y - 2, 4, 4), Pal.CREAM)
			for d in [Vector2i(-7, -7), Vector2i(6, -7), Vector2i(-7, 6), Vector2i(6, 6)]:
				draw_rect(Rect2(c.x + d.x, c.y + d.y, 1, 1), Pal.CREAM)
		_:
			draw_rect(Rect2(c.x - 1, c.y - 1, 2, 2), Pal.CREAM)
			for d in [Vector2i(-9, -9), Vector2i(8, -9), Vector2i(-9, 8), Vector2i(8, 8), Vector2i(0, -9), Vector2i(0, 8)]:
				draw_rect(Rect2(c.x + d.x, c.y + d.y, 1, 1), Pal.GOLD)

func _blob(p: Vector2i, col: Color) -> void:
	draw_rect(Rect2(p.x + 2, p.y + 1, 12, 14), col)
	draw_rect(Rect2(p.x + 1, p.y + 2, 14, 12), col)

## The board's brass bezel: 3px, light top-left, heavy bottom-right.
## Draw a 16px tile clipped to the well, so tiles slide in and out under
## the rim instead of over it.
## Whether a part drawn at p sits over an unpowered socket (by its centre,
## so a sliding part dims or brightens as it crosses into a cell).
func _dark_at(p: Vector2i) -> bool:
	var o := origin()
	var cx := floori(float(p.x + ShuntArt.COMP / 2 - o.x - RIM) / C)
	var cy := floori(float(p.y + ShuntArt.COMP / 2 - o.y - RIM) / C)
	if cx < 0 or cx >= cols() or cy < 0 or cy >= rows_n():
		return false
	return ddark[cy * cols() + cx]

func _clip(tex: Texture2D, p: Vector2i) -> void:
	var o := origin()
	var well := Rect2i(o.x + RIM, o.y + RIM, C * cols(), C * rows_n())
	var r := Rect2i(p, Vector2i(ShuntArt.COMP, ShuntArt.COMP)).intersection(well)
	if r.size.x <= 0 or r.size.y <= 0:
		return
	draw_texture_rect_region(tex, Rect2(r), Rect2(r.position - p, r.size))

# --- drag input ----------------------------------------------------------------
func _cell_at(pt: Vector2) -> int:
	var o := origin()
	var x := floori((pt.x - o.x - RIM) / C)
	var y := floori((pt.y - o.y - RIM) / C)
	if x < 0 or y < 0 or x >= cols() or y >= rows_n():
		return -1
	return y * cols() + x

func _line(d: Dictionary) -> Array:
	var i: int = d.cell / cols() if d.axis == "r" else d.cell % cols()
	return s.line_cells({"axis": d.axis, "i": i, "dir": 1})

func _move_for(d: Dictionary) -> Dictionary:
	var i: int = d.cell / cols() if d.axis == "r" else d.cell % cols()
	return {"axis": d.axis, "i": i, "dir": 1 if d.amt > 0 else -1}

func _can_drag() -> bool:
	return enabled and not busy and s != null and not s.over

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			var c := _cell_at(e.position)
			_drag = {} if c < 0 or not _can_drag() else {"start": e.position, "cell": c, "axis": "", "amt": 0.0}
		else:
			_release()
		accept_event()
		queue_redraw()
	elif e is InputEventMouseMotion and not _drag.is_empty():
		if not _can_drag():
			_drag = {}
			return
		var dv: Vector2 = e.position - _drag.start
		if _drag.axis == "":
			if maxf(absf(dv.x), absf(dv.y)) < SLOP:
				return
			_drag.axis = "r" if absf(dv.x) >= absf(dv.y) else "c"
		var amt: float = dv.x if _drag.axis == "r" else dv.y
		amt = clampf(amt, -C, C)
		if amt != 0.0 and s.locked(_move_for({"cell": _drag.cell, "axis": _drag.axis, "amt": amt})):
			amt = clampf(amt, -2, 2)      # anchored: the line only judders
		_drag.amt = amt
		accept_event()
		queue_redraw()

func _release() -> void:
	if _drag.is_empty() or _drag.axis == "":
		_drag = {}
		return
	var d := _drag
	_drag = {}
	if absf(d.amt) >= C * COMMIT and _can_drag():
		var m := _move_for(d)
		if not s.locked(m):
			_from = absf(d.amt) / C
			push_requested.emit(m)
			_from = 0.0

var _from := 0.0
## Fraction of the push already dragged (the screen passes it to push()).
func drag_progress() -> float:
	return _from

## Tests and bots: ask for a push without a drag.
func request(m: Dictionary) -> void:
	if enabled and not busy and not s.over and not s.locked(m):
		push_requested.emit(m)
