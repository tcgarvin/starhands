extends Screen
## The Helm station: one Sweep scope as a timed shift. The scanner sweeps;
## each sweep you mark contacts and lock them before the arm comes round
## (the working pace is the sweep clock). Time moves in the engine's fixed
## steps and every step, mark and lock goes into the action log, which the
## game service replays to settle pay, skill and what it did for the ship.

var ctx := {}
var prospect := false      # on a mining field: scanning for ore
var shift := {}
var s: Sweep
var board: SweepBoard
var machine: HelmMachine
var room: RoomView
var bridge: BridgeFx
var note: Label
var log := []
var pending := 0
var acc := 0.0
var started := false
var paused := false
var done := false
var note_t := 0.0
var demo := false
var demo_rng := RandomNumberGenerator.new()
var demo_next := 3.0

## The tug's bridge (Astra's painting); you stand at the helm console.
const HELM_X := 122

func build() -> void:
	ctx = params.get("context", {"kind": "dockside", "ship": "molly", "station": "helm"})
	ctx["station"] = "helm"
	shift = Game.begin_shift(ctx)
	if not shift.ok:
		var v := column(7, 3)
		v.add_child(label(shift.why, Pal.RED))
		var back := PixelButton.new("BACK")
		back.pressed.connect(func(): Router.go_home())
		v.add_child(back)
		return
	s = Sweep.create(int(shift.seed), int(shift.grade))
	# Tim (15 Dec 2026): on a miner's field the scanner hunts ore, not a
	# route; what it finds multiplies her mining (World.mine_mult)
	if ctx.get("kind", "") == "aboard":
		var w := World.ship_at(String(ctx.ship), Game.now())
		prospect = w.state == "docked" and World.is_field(w.at) and World.is_miner(String(ctx.ship))
	var vp := get_viewport_rect().size
	machine = HelmMachine.new()
	machine.max_h = int(vp.y) - MachineFlanks.MIN_ROOM
	machine.bind(s)
	var top := int(vp.y) - machine.H

	room = RoomView.new()
	room.position = Vector2.ZERO
	room.size = Vector2(vp.x, top)
	add_child(room)
	room.stack = ["res://art/ships/%s/deck_helm_above.png" % _decks()]
	room.action = "work"
	room.setup_texture(load("res://art/ships/%s/deck_helm.png" % _decks()), Vector2i(HELM_X, 91), Game.profile().get("look", {}))
	bridge = BridgeFx.new()
	bridge.room = room
	bridge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bridge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.add_child(bridge)

	var flanks := MachineFlanks.new()
	flanks.shade = Pal.DEEPSEA
	flanks.face = Pal.GLASS
	flanks.light = Pal.FROST
	flanks.position = Vector2(0, top)
	flanks.size = Vector2(vp.x, vp.y - top)
	add_child(flanks)
	var bar := DutyBar.new()
	bar.setup(ctx, vp.x, Safe.insets(self).top)
	bar.leave.connect(_leave)
	add_child(bar)
	room.caption_top = bar.size.y - Safe.insets(self).top if ctx.get("kind", "") == "aboard" else 0
	# aboard: the walk to the station, and a tap steps NAV · SHIP · DECK
	ShiftPicture.attach(self, room, ctx, "helm", params.get("teleport", false))
	machine.position = Vector2(floori((vp.x - HelmMachine.W) / 2.0), top)
	machine.grade = int(shift.grade)
	machine.ore = prospect
	add_child(machine)
	HelpTap.attach(machine, machine.title, "helm", int(shift.grade))
	board = machine.board
	board.ore = prospect
	board.mark_requested.connect(_mark)
	machine.lock_pressed.connect(_lock)
	bridge.s = s

	note = Label.new()
	note.position = machine.position + Vector2(machine.WELL.position) + Vector2(4, machine.WELL.size.y - 14)
	note.size = Vector2(machine.WELL.size.x - 8, 12)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_color", Pal.BONE)
	note.add_theme_color_override("font_shadow_color", Pal.VOID)
	note.add_theme_constant_override("shadow_offset_x", 1)
	note.add_theme_constant_override("shadow_offset_y", 1)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(note)

	demo = "--demo" in OS.get_cmdline_user_args()
	if "--mock-unlock" in OS.get_cmdline_user_args():
		# MOCK (docs/unlocks): the unlock card over the helm
		var card := UnlockCard.new()
		card.demo = UnlockDemoSweep.new()
		add_child(card)
		return
	if demo:
		demo_rng.seed = 3
		started = true
	else:
		_show_ready()

func _show_ready() -> void:
	var lines := []
	if params.get("teleport", false):
		lines.append(["You teleport aboard the %s and take her helm." % World.SHIPS[ctx.ship].name, Pal.GOLD])
	if prospect:
		lines.append(["The scanner shows %d seams of ore in the rubble. Find %d to hold her over the best of it." % [s.mines, s.target], Pal.PALE])
		lines.append(["Whatever you find multiplies her mining.", Pal.PALE])
	else:
		lines.append(["The scanner has %d contacts. Find %d to plot a clean course." % [s.mines, s.target], Pal.PALE])
	lines.append(rested_line(shift.rested))
	var book := HelpBook.briefing_for("helm", int(shift.grade), {"head": "RICH ROCK BELOW" if prospect else "DRIFT AHEAD", "lines": lines})
	if book == null:
		started = true   # nothing new to read: straight to work
		return
	book.started.connect(func(): started = true)
	add_child(book)

func _flush() -> void:
	if pending > 0:
		log.append(["s", pending])
		pending = 0

func _mark(c: int) -> void:
	if not started or paused or done or not s.live():
		return
	var r := s.mark(c)
	if r.ok:
		_flush()
		log.append(["m", c])
	else:
		board.refused(c)
		match r.why:
			"fog":
				_say("Fog: clear, reading not shown")
			"":
				pass
			_:
				_say(r.why)

func _lock() -> void:
	if not started or paused or done or not s.live():
		return
	var ev := s.lock()
	if not ev.is_empty() and ev[0].t == "need":
		_say("Mark at least one contact")
		return
	if not ev.is_empty() and ev[0].t == "need_all":
		_say("Last sweep: mark %d more" % int(ev[0].hand))
		return
	_flush()
	log.append(["l"])
	_events(ev)

func _events(ev: Array) -> void:
	board.on_events(ev)
	for e in ev:
		match e.t:
			"timeout":
				_say("The sweep came round")
			"lost":
				_say("Nothing marked: a contact lost")
			"turn":
				bridge.ping()
				if e.last:
					_say("Last sweep! Every mark goes down")
			"readings":
				if int(e.extra) > 0:
					_say("+%d readings for the extra marks" % int(e.extra))

func _say(t: String) -> void:
	note.text = t
	note_t = 1.6

func _process(d: float) -> void:
	if note_t > 0.0:
		note_t -= d
		if note_t <= 0.0:
			note.text = ""
	if not started or paused or done or s == null:
		return
	acc += minf(d, 0.25)
	var n := int(acc / Sweep.STEP)
	if n > 0:
		acc -= n * Sweep.STEP
		var before := s.steps
		var ev := s.advance(n)
		pending += s.steps - before
		_events(ev)
		if demo and s.live():
			_demo_step()
	if s.over():
		_finish()

## Dev: the patient bot plays, through the same log the screen keeps.
func _demo_step() -> void:
	var t := s.steps * Sweep.STEP
	if t < demo_next:
		return
	for c in SweepBots.pick(s, SweepBots.BOTS.patient, demo_rng):
		_mark(c)
	_lock()
	demo_next = t + 3.0

func _finish() -> void:
	if done:
		return
	done = true
	_flush()
	board.enabled = false
	var res := Game.submit_shift(shift.id, log, s.steps * Sweep.STEP)
	# the reveal: each locked mark in the order it went down, then what was missed
	machine.reveal_n = 0
	board.reveal_n = 0
	var marks := s.locked.filter(func(k): return int(k.i) >= 0).size()
	_say("Assaying the seams..." if prospect else "Plotting the course...")
	for i in s.locked.size():
		await get_tree().create_timer(0.28 if int(s.locked[i].i) >= 0 else 0.05).timeout
		machine.reveal_n = i + 1
		board.reveal_n = i + 1
	await get_tree().create_timer(0.35).timeout
	board.show_missed = true
	if s.cleared():
		machine.plotted = true
		if not prospect:
			board.course = board.plot_course()
			bridge.plotted = true
		_say(("%d of %d found. Rich ore below!" if prospect else "%d of %d found. Course plotted!") % [s.right, s.mines])
	else:
		_say(("%d of %d found. Some ore missed." if prospect else "%d of %d found. She'll weave.") % [s.right, s.mines])
	bridge.share = s.share()
	await get_tree().create_timer(2.2 if marks > 0 else 1.2).timeout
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

## Her family's DECK paintings (ShipInfo.MODELS decks); the Dray's ashore.
func _decks() -> String:
	var id := str(ctx.get("ship", ""))
	return String(ShipInfo.model(id).decks) if World.SHIPS.has(id) else "dray"
