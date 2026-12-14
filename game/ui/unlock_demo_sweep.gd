class_name UnlockDemoSweep
extends Control
## MOCK: the Helm "Ping" unlock demo. A 4x4 scope built by hand from the
## real Sweep rules and drawn by the real SweepBoard; a ghost finger taps a
## fog sector and its reading appears. Loops every 5 s.

var s: Sweep
var board: SweepBoard
var _t := 0.0
var _finger_node: Control
const FOG := 6

func _init() -> void:
	s = Sweep.new()
	s.w = 4
	s.h = 4
	s.n = 16
	s.mines = 3
	s.target = 2
	s.state = "done"   # no sweep arm in the demo
	s.p = SweepCurve.params(6)
	var mi := PackedInt32Array([0, 0, 0, 1,  0, 0, 0, 0,  0, 0, 0, 1,  1, 0, 0, 0])
	s.mine = mi
	var nu := PackedInt32Array()
	nu.resize(16)
	var NB := Sweep.nbrs(4, 4)
	for i in 16:
		for j in NB[i]:
			nu[i] += mi[j]
	s.num = nu
	board = SweepBoard.new()
	_reset()
	board.bind(s)
	board.enabled = false
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(board)
	var finger := Control.new()
	finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	finger.draw.connect(_finger.bind(finger))
	add_child(finger)
	_finger_node = finger
	size = board.size
	custom_minimum_size = size

func _reset() -> void:
	s.st = PackedInt32Array([0, 1, 1, 0,  1, 1, 1, 0,  1, 1, 1, 0,  0, 1, 0, 0])
	s.clue = PackedInt32Array([0, 1, 0, 0,  1, 1, 0, 0,  1, 1, 1, 0,  0, 1, 0, 0])
	s.src = PackedInt32Array()
	s.src.resize(16)
	s.flag = PackedInt32Array()
	s.flag.resize(16)
	s.fresh = []

func _process(d: float) -> void:
	_t += d
	if _t > 5.0:
		_t = 0.0
		_reset()
	if _t > 1.9 and s.clue[FOG] == 0:
		s.clue[FOG] = 1
		board.on_events([{"t": "readings", "cells": [FOG], "spread": []}])
	if _finger_node:
		_finger_node.queue_redraw()

func _finger(c: Control) -> void:
	# the ghost finger: drifts in from below, presses, lifts
	var target := Vector2(board.cell_pos(FOG)) + Vector2(board.cell, board.cell) / 2.0
	var start := Vector2(size.x * 0.8, size.y + 6)
	var k := clampf((_t - 0.3) / 1.2, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	var p := start.lerp(target, k)
	if _t > 3.2:
		p = target.lerp(start, clampf((_t - 3.2) / 1.0, 0.0, 1.0))
	var pressed := _t > 1.6 and _t < 2.3
	var r := 6 if pressed else 8
	c.draw_arc(p, r, 0, TAU, 24, Color(Pal.BONE, 0.9), 1.0, false)
	if pressed:
		c.draw_circle(p, 3, Color(Pal.BONE, 0.5))
