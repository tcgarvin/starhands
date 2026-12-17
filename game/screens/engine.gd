extends Screen
## The Engine station: one Burn floor as a timed shift. The burn runs
## through the drive's conduit and never stops; you turn the sections ahead
## of it (the working pace is the burn itself). Time moves in the engine's
## fixed steps and every step, tap and boost goes into the action log, which
## the game service replays to settle pay, skill and what it did for the ship.

var ctx := {}
var shift := {}
var s: Burn
var board: BurnBoard
var machine: EngineMachine
var room: RoomView
var note: Label
var log := []
var pending := 0          # steps advanced since the last log entry
var acc := 0.0
var started := false
var paused := false
var done := false
var note_t := 0.0
var demo := false
var demo_rng := RandomNumberGenerator.new()
var demo_next := 0.6
var arming := false       # the swap key is pressed: the next two taps pick sections
var pick := -1
## While a swap is armed the burn holds, up to 2 s for each swap held, for
## clumsy thumbs (Tim, 17 Dec 2026). The engine never sees the hold: the
## screen just takes no steps, so the log and its replay are unchanged.
const SWAP_HOLD := 2.0
var swap_hold := SWAP_HOLD

func build() -> void:
	ctx = params.get("context", {"kind": "dockside", "ship": "molly", "station": "engine"})
	ctx["station"] = "engine"
	shift = Game.begin_shift(ctx)
	if not shift.ok:
		var v := column(7, 3)
		v.add_child(label(shift.why, Pal.RED))
		var back := PixelButton.new("BACK")
		back.pressed.connect(func(): Router.go_home())
		v.add_child(back)
		return
	s = Burn.create(int(shift.seed), int(shift.grade))
	var vp := get_viewport_rect().size
	machine = EngineMachine.new()
	machine.max_h = int(vp.y) - MachineFlanks.MIN_ROOM
	machine.has_swap = int(s.p.get("swaps", 0)) > 0
	machine.bind(s)
	var top := int(vp.y) - machine.H

	room = RoomView.new()
	room.position = Vector2.ZERO
	room.size = Vector2(vp.x, top)
	add_child(room)
	room.action = "work"
	if ctx.get("kind", "") == "aboard":
		# her engine room, where the walk aboard ends
		Aboard.board_ship(String(ctx.ship), int(Game.location().get("voyage", 0)))
		room.stack = ["res://art/ships/%s/deck_engine_above.png" % Aboard.decks]
		room.setup_texture(load("res://art/ships/%s/deck_engine.png" % Aboard.decks), Vector2i(Aboard.WORK_X.engine, 91), Game.profile().get("look", {}))
	else:
		room.stack = ["upper_deck", "hull_top"]
		room.setup("workshop", Vector2i(131, 91), Game.profile().get("look", {}))
	room.power = 0.0

	var flanks := MachineFlanks.new()
	flanks.shade = Pal.OCHRE
	flanks.face = Pal.MUSTARD
	flanks.light = Pal.LEMON
	flanks.position = Vector2(0, top)
	flanks.size = Vector2(vp.x, vp.y - top)
	add_child(flanks)
	var bar := DutyBar.new()
	bar.setup(ctx, vp.x, Safe.insets(self).top)
	bar.leave.connect(_leave)
	add_child(bar)
	room.caption_top = bar.size.y - Safe.insets(self).top if ctx.get("kind", "") == "aboard" else 0
	# aboard: the walk to the station, and a tap steps NAV · SHIP · DECK
	ShiftPicture.attach(self, room, ctx, "engine", params.get("teleport", false))
	machine.position = Vector2(floori((vp.x - EngineMachine.W) / 2.0), top)
	machine.grade = int(shift.grade)
	machine.breakers_max = s.breakers
	add_child(machine)
	HelpTap.attach(machine, machine.title, "engine", int(shift.grade))
	board = machine.board
	board.tap_requested.connect(_tap)
	machine.boost_pressed.connect(_boost)
	machine.swap_pressed.connect(_swap_key)

	note = Label.new()
	note.position = machine.position + Vector2(machine.BOARD_POS) + Vector2(3, machine.board.side_h() - 16)
	note.size = Vector2(machine.board.side_w() - 6, 12)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_color", Pal.BONE)
	note.add_theme_color_override("font_shadow_color", Pal.VOID)
	note.add_theme_constant_override("shadow_offset_x", 1)
	note.add_theme_constant_override("shadow_offset_y", 1)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(note)

	demo = "--demo" in OS.get_cmdline_user_args()
	if demo:
		demo_rng.seed = 3
		started = true
	else:
		_show_ready()
	_refresh()

func _show_ready() -> void:
	var lines := []
	if params.get("teleport", false):
		lines.append(["You teleport aboard the %s." % World.SHIPS[ctx.ship].name, Pal.GOLD])
	lines.append(["Join conduit ahead of the burn, fill the drive and run it out the port. %s a dead end." % ("Two breakers forgive" if s.breakers == 2 else "A breaker forgives"), Pal.PALE])
	lines.append(rested_line(shift.rested))
	var book := HelpBook.briefing_for("engine", int(shift.grade), {"head": "DRIVE'S GUTTERING", "lines": lines})
	if book == null:
		started = true   # nothing new to read: straight to work
		return
	book.started.connect(func(): started = true)
	add_child(book)

func _flush() -> void:
	if pending > 0:
		log.append(["s", pending])
		pending = 0

func _tap(c: int) -> void:
	if not started or paused or done or not s.live():
		return
	if arming:
		_pick(c)
		return
	var r := s.rotate(c)
	if r.ok:
		_flush()
		log.append(["r", c])
	else:
		board.refused(c)
		if r.why != "":
			_say(r.why)
	_refresh()

## The swap key: arm the swap held (taps then pick two sections), or put it
## away again. The burn holds while you choose, up to SWAP_HOLD a swap.
func _swap_key() -> void:
	if not started or paused or done or not s.live():
		return
	if arming:
		_disarm()
	elif s.swaps > 0:
		arming = true
		_say("Tap two sections to swap")
	else:
		_say("Run the burn through a swap token")
	_refresh()

func _pick(c: int) -> void:
	if c == pick:
		pick = -1
	elif not Burn.can_swap(s.cells[c]):
		board.refused(c)
		_say(s.no_swap_why(s.cells[c]))
	elif pick < 0:
		pick = c
	else:
		var r := s.swap(pick, c)
		if r.ok:
			_flush()
			log.append(["w", pick, c])
			board.swapped(pick, c)
			_disarm()
		else:
			board.refused(c)
			if r.why != "":
				_say(r.why)
	_refresh()

func _disarm() -> void:
	arming = false
	pick = -1

func _boost() -> void:
	if not started or paused or done or not s.live():
		return
	var r := s.boost(not s.dash)
	match r:
		"go", "on":
			_flush()
			log.append(["d", 1])
		"off":
			_flush()
			log.append(["d", 0])
		"short":
			_say("Join up more conduit first")
	_refresh()

func _say(t: String) -> void:
	note.text = t
	note_t = 1.4

func _process(d: float) -> void:
	if note_t > 0.0:
		note_t -= d
		if note_t <= 0.0:
			note.text = ""
	if not started or paused or done or s == null:
		return
	if arming and swap_hold > 0.0:
		swap_hold -= d
		acc = 0.0
		_refresh()
		return
	acc += minf(d, 0.25)
	var n := int(acc / Burn.STEP)
	if n > 0:
		acc -= n * Burn.STEP
		var before := s.steps
		var ev := s.advance(n)
		pending += s.steps - before   # every step the engine took goes in the log
		board.on_events(ev)
		for e in ev:
			if e.t == "trip":
				_say("Breaker tripped! Aim the socket")
			elif e.t == "full":
				_say("Drive's full! Out the exhaust port")
			elif e.t == "swap_got":
				swap_hold = SWAP_HOLD
				_say("Swap held! Tap the swap key")
		if demo and s.live():
			_demo_step()
	_refresh()
	if s.over():
		_finish()

## Dev: the regular bot plays, through the same log the screen keeps.
func _demo_step() -> void:
	var clock := s.steps * Burn.STEP
	if clock < demo_next:
		return
	var acts := BurnBots.act(s, demo_rng, BurnBots.BOTS.regular)
	if not acts.is_empty():
		_flush()
		log.append_array(acts)
	demo_next = clock + 0.6 * (0.75 + demo_rng.randf() * 0.5)

func _refresh() -> void:
	if s == null:
		return
	machine.drive = s.gauge()
	machine.breakers = s.breakers
	machine.mult = s.mult() if s.dash else 1
	machine.lit = s.port_open()
	if not s.live() or s.swaps <= 0:
		_disarm()
	if pick >= 0 and not Burn.can_swap(s.cells[pick]):
		pick = -1
	machine.swap = "armed" if arming else ("held" if s.swaps > 0 else "none")
	board.arming = arming
	board.pick = pick
	if s.state == "wait" or s.state == "hold":
		machine.bar_mode = "light"
	elif s.dash:
		machine.bar_mode = "boosting"
	elif not s.live():
		machine.bar_mode = "off"
	elif int(s.fate().slack) >= Burn.CFG.dash_need:
		machine.bar_mode = "boost"
	else:
		machine.bar_mode = "short"
	if not is_equal_approx(room.power, s.share()):
		room.power = s.share()

func _finish() -> void:
	if done:
		return
	done = true
	_flush()
	var res := Game.submit_shift(shift.id, log, s.steps * Burn.STEP)
	if s.cleared():
		room.power = 1.0
		_say("The drive's lit!")
	else:
		_say({"wall": "Flame-out at the hull", "stone": "Flame-out on slag", "trail": "Flame-out: ran into its own burn",
			"turned": "Flame-out: a section not turned", "port": "Flame-out: the port's still shut"}.get(s.why, "Flame-out"))
	await get_tree().create_timer(1.4).timeout
	Router.go("report", {"result": res})

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and started and not done and not paused and not demo:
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
