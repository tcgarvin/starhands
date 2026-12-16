extends Screen
## The Electrical station: one Shunt panel as a timed shift. Pushes cost
## charge and so does dawdling (the clock takes one every few seconds): duty
## stations move at a working pace (Tim, 13 Dec). The shift's action log goes
## to the game service, which replays it to settle pay and skill.

var ctx := {}
var shift := {}
var s: Shunt
var board: ShuntBoard
var machine: ElectricalMachine
var room: RoomView
var log := []
var started := false
var paused := false
var think_t := 0.0
var elapsed := 0.0
var done := false

func build() -> void:
	ctx = params.get("context", {"kind": "dockside", "ship": "molly"})
	shift = Game.begin_shift(ctx)
	if not shift.ok:
		var v := column(7, 3)
		v.add_child(label(shift.why, Pal.RED))
		var back := PixelButton.new("BACK")
		back.pressed.connect(func(): Router.go_home())
		v.add_child(back)
		return
	s = Shunt.create(int(shift.seed), int(shift.grade))
	var vp := get_viewport_rect().size
	machine = ElectricalMachine.new()
	machine.fit(int(vp.y) - MachineFlanks.MIN_ROOM)
	var top := int(vp.y) - machine.H

	# the room the machine is in, filling whatever height the phone gives us
	room = RoomView.new()
	room.position = Vector2.ZERO
	room.size = Vector2(vp.x, top)
	add_child(room)
	room.stack = ["upper_deck", "hull_top"]
	room.action = "work"
	room.setup("workshop", Vector2i(131, 91), Game.profile().get("look", {}))
	room.power = 0.0

	# the machine is set into a wall of enamel panels that runs off both
	# edges and down under the home indicator
	var flanks := MachineFlanks.new()
	flanks.position = Vector2(0, top)
	flanks.size = Vector2(vp.x, vp.y - top)
	add_child(flanks)
	var bar := DutyBar.new()
	bar.setup(ctx, vp.x, Safe.insets(self).top)
	bar.leave.connect(_leave)
	add_child(bar)
	room.caption_top = bar.size.y - Safe.insets(self).top if ctx.get("kind", "") == "aboard" else 0
	# aboard: the walk to the station, and a tap steps NAV · SHIP · DECK
	ShiftPicture.attach(self, room, ctx, "electrical", params.get("teleport", false))
	machine.position = Vector2(floori((vp.x - ElectricalMachine.W) / 2.0), top)
	machine.grade = int(shift.grade)
	machine.charge_max = Shunt.CFG.max_pushes
	add_child(machine)
	HelpTap.attach(machine, machine.title, "electrical", int(shift.grade))
	board = machine.board
	board.bind(s)
	board.push_requested.connect(_push)
	board.playback_done.connect(_after_playback)
	if "--demo" in OS.get_cmdline_user_args():
		_demo()
	else:
		_show_ready()
	_refresh()

## Dev: play the shift with the greedy bot, for screenshots and recordings.
func _demo() -> void:
	started = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var tm := Timer.new()
	tm.wait_time = 1.0
	tm.autostart = true
	tm.timeout.connect(func():
		if not board.busy and not done and not s.over:
			var m := ShuntBots.choose("greedy", s, rng)
			if not m.is_empty():
				_demo_drag(m))
	add_child(tm)

## Slide the line like a finger would, then let go.
func _demo_drag(m: Dictionary) -> void:
	var cell: int = m.i * 6 + 2 if m.axis == "r" else 2 * 6 + m.i
	board._drag = {"start": Vector2.ZERO, "cell": cell, "axis": m.axis, "amt": 0.0}
	var tw := create_tween()
	tw.tween_method(func(a: float):
		board._drag.amt = a * m.dir
		board.queue_redraw(), 0.0, board.C * 0.6, 0.35)
	tw.tween_callback(func():
		board._drag = {}
		if board.push(m, 0.6) != null:
			log.append(["m", m.axis, m.i, m.dir])
			think_t = 0.0
			_refresh())

func _show_ready() -> void:
	var lines := []
	if params.get("teleport", false):
		lines.append(["You teleport aboard the %s and stand down her robot. Her panel's waiting." % World.SHIPS[ctx.ship].name, Pal.GOLD])
	lines.append(["Light every dark socket before the charge runs out. The clock eats charge while you think.", Pal.PALE])
	lines.append(rested_line(shift.rested))
	var book := HelpBook.briefing_for("electrical", int(shift.grade), {"head": "POWER'S FAILING", "lines": lines})
	if book == null:
		started = true   # nothing new to read: straight to work
		return
	book.started.connect(func(): started = true)
	add_child(book)

func _push(m: Dictionary) -> void:
	if not started or paused or done:
		return
	if board.push(m, board.drag_progress()) != null:
		log.append(["m", m.axis, m.i, m.dir])
		think_t = 0.0
		_refresh()

func _after_playback() -> void:
	_refresh()
	if s.over:
		_finish()

func _process(d: float) -> void:
	if not started or paused or done or s == null:
		return
	elapsed += d
	if board.busy:
		return
	think_t += d
	if think_t >= s.p.think:
		think_t = 0.0
		s.tick()
		log.append(["t"])
		if s.over:
			_finish()
	_refresh()

func _refresh() -> void:
	if s == null:
		return
	machine.charge = s.pushes
	machine.clock = 1.0 - think_t / s.p.think
	var lit: int = s.p.cells - s.left
	machine.lit = lit
	machine.lit_of = s.p.cells
	var h: Dictionary = s.hand if not board.busy else board._in_tile
	if h != machine.hand and not machine.hand.is_empty():
		machine.tray_kick = 0.12
	machine.hand = h
	var pw := float(lit) / maxf(1.0, s.p.cells)
	machine.power = pw
	if not is_equal_approx(room.power, pw):
		room.power = pw
	machine.queue_redraw()

func _finish() -> void:
	if done:
		return
	done = true
	var res := Game.submit_shift(shift.id, log, elapsed)
	if s.cleared:
		# let the room come all the way back on before the report
		room.power = 1.0
		machine.power = 1.0
		machine.queue_redraw()
		await get_tree().create_timer(1.2).timeout
	Router.go("report", {"result": res})

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and started and not done and not paused \
			and not OS.get_cmdline_user_args().has("--demo"):
		_pause.call_deferred()

func _pause() -> void:
	paused = true
	var cover := CenterContainer.new()
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Pal.VOID
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.add_child(bg)
	var b := PixelButton.new("BACK TO WORK", "primary")
	b.custom_minimum_size = Vector2(90, 15)
	b.pressed.connect(func():
		cover.queue_free()
		paused = false)
	cover.add_child(b)
	add_child(cover)

## Leave the duty unfinished and go back to the ship. An unfinished shift
## doesn't settle, so nothing is paid or logged.
func _leave() -> void:
	if done:
		return
	done = true
	Game.abandon_shift(shift.id)
	Router.go_home()
