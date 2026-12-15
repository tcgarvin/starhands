extends Screen
## The Cargo station: the transfer lift between the dock and the hold, as a
## timed shift of Hoist (Tim's Logjam). Worked only while she's docked: in
## from a voyage the job is unloading, then loading for the next (Tim, 14 Dec
## 2026). Every gold crate you move comes off her manifest, so the robots
## have that much less to do and she casts off sooner. Time moves in the
## engine's fixed steps; every step, slide and pass goes into the action log,
## which the game service replays to settle pay, skill and the crates.
## With no manifest to work (she's underway, her turnaround is done, or
## you're in a port's sheds) the shift is restowing: the same puzzle for a
## nominal wage and the practice (Tim, 14 Dec: every puzzle always playable).

var ctx := {}
var shift := {}
var s: Hoist
var board: HoistBoard
var machine: CargoMachine
var room: RoomView
var note: Label
var log := []
var pending := 0
var acc := 0.0
var started := false
var paused := false
var done := false
var note_t := 0.0
var hoist_t := 0.0
var turn_t := 0.0
var voyage := -1
var demo := false
var demo_rng := RandomNumberGenerator.new()
var demo_next := 1.5
var restow := false
var ship := ""

## The tug's cargo hold (Astra's painting); you stand at the lift controls.
const WORK_X := 100

func build() -> void:
	ctx = params.get("context", {"kind": "dockside", "ship": "molly", "station": "cargo"})
	ctx["station"] = "cargo"
	shift = Game.begin_shift(ctx)
	if not shift.ok:
		var v := column(7, 3)
		v.add_child(label(shift.why, Pal.RED))
		var back := PixelButton.new("BACK")
		back.pressed.connect(func(): Router.go_home())
		v.add_child(back)
		return
	s = Hoist.create(int(shift.seed), int(shift.grade), int(shift.get("cap", 0)))
	restow = bool(shift.get("restow", false))
	ship = str(ctx.get("ship", ""))
	voyage = int(World.ship_at(ship, Game.now()).voyage) if ship != "" else -1
	var vp := get_viewport_rect().size
	var top := int(vp.y) - CargoMachine.H

	room = RoomView.new()
	room.position = Vector2.ZERO
	room.size = Vector2(vp.x, top)
	add_child(room)
	room.stack = ["res://art/ships/%s/deck_cargo_above.png" % _decks()]
	room.action = "work"
	room.setup_texture(load("res://art/ships/%s/deck_cargo.png" % _decks()), Vector2i(WORK_X, 91), Game.profile().get("look", {}))
	room.set_state("working", true)

	var flanks := MachineFlanks.new()
	flanks.shade = Pal.BOG
	flanks.face = Pal.OLIVE
	flanks.light = Pal.LICHEN
	flanks.position = Vector2(0, top)
	flanks.size = Vector2(vp.x, vp.y - top)
	add_child(flanks)
	var bar := DutyBar.new()
	bar.setup(ctx, vp.x, Safe.insets(self).top)
	bar.leave.connect(_leave)
	add_child(bar)
	room.caption_top = bar.size.y - Safe.insets(self).top if ctx.get("kind", "") == "aboard" else 0
	# aboard: the walk to the station, and a tap steps NAV · SHIP · DECK
	ShiftPicture.attach(self, room, ctx, "cargo", params.get("teleport", false))
	machine = CargoMachine.new()
	machine.position = Vector2(floori((vp.x - CargoMachine.W) / 2.0), top)
	machine.grade = int(shift.grade)
	add_child(machine)
	HelpTap.attach(machine, machine.title, "cargo", int(shift.grade))
	machine.bind(s)
	machine.restow = restow
	machine.turn = {} if restow else World.turnaround(ship, voyage, Game.now())
	board = machine.board
	board.slide_requested.connect(_slide)
	board.played.connect(_played)
	board.refused.connect(_say)
	machine.pass_held.connect(_pass)
	machine.pass_tapped.connect(func(): _say("Hold to bring the next tier up now"))

	note = Label.new()
	note.position = machine.position + Vector2(CargoMachine.WELL.position) + Vector2(4, 4)
	note.size = Vector2(CargoMachine.WELL.size.x - 8, 12)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_color", Pal.BONE)
	note.add_theme_color_override("font_shadow_color", Pal.VOID)
	note.add_theme_constant_override("shadow_offset_x", 1)
	note.add_theme_constant_override("shadow_offset_y", 1)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(note)

	demo = "--demo" in OS.get_cmdline_user_args()
	if demo:
		demo_rng.seed = 5
		started = true
	else:
		_show_ready()

func _show_ready() -> void:
	var ta: Dictionary = machine.turn
	var lines := []
	if restow:
		_show_book("RESTOWING", _restow_lines())
		return
	var vt := World.voyage_times(ship, voyage)
	var unloading := String(ta.get("phase", "unload")) == "unload"
	if unloading:
		lines.append(["In from %s. Unload her, then load her for %s." % [World.port_name(_came_from()), World.port_name(vt.to)], Pal.PALE])
	else:
		lines.append(["Loading for %s: her stores and contract cargo." % World.port_name(vt.to), Pal.PALE])
	lines.append(["%d crates to move. Each gold crate you move is one less for the robots." % int(ta.get("left", 0)), Pal.GOLD])
	_show_book("UNLOADING" if unloading else "LOADING", lines)

## Nothing on a manifest to move: say why, and what the work is.
func _restow_lines() -> Array:
	var lines := []
	if ship == "":
		lines.append(["No ship here needs loading. The port's sheds always want stacks restowed.", Pal.PALE])
	elif World.ship_at(ship, Game.now()).state == "docked":
		lines.append(["Her manifest is done. Restow the hold so it rides well.", Pal.PALE])
	else:
		lines.append(["Underway: restow the hold so nothing shifts in flight.", Pal.PALE])
	lines.append(["Nominal pay, and the practice counts toward your grade.", Pal.GOLD])
	return lines

func _show_book(head: String, lines: Array) -> void:
	lines.append(rested_line(shift.rested))
	var book := HelpBook.briefing_for("cargo", int(shift.grade), {"head": head, "lines": lines})
	if book == null:
		started = true
		return
	book.started.connect(func(): started = true)
	add_child(book)

## The port she came in from (the voyage before this one ended here).
func _came_from() -> String:
	return World.voyage_times(ship, voyage - 1).from

func _flush() -> void:
	if pending > 0:
		log.append(["s", pending])
		pending = 0

func _slide(id: int, x: int) -> void:
	if not started or paused or done or not s.live() or board.busy():
		return
	var ev = s.move(id, x)
	if ev == null:
		board.shake(id)
		return
	_flush()
	log.append(["m", id, x])
	_events(ev)

func _pass() -> void:
	if not started or paused or done or not s.live() or board.busy():
		return
	var ev := s.pass_tier()
	_flush()
	log.append(["p"])
	_events(ev)

func _events(ev: Array) -> void:
	board.on_events(ev)

## Notes and the room follow the board's beats, one link at a time.
func _played(e: Dictionary) -> void:
	# the board calls out each tier, chain link, crane and batch itself
	match e.t:
		"clear":
			_hoisting()
		"timeout":
			_say("The lift came up")
		"over":
			_say("The stack hit the hatch")
		"done":
			_say("All stowed!")

## The room's hoist works for a moment after a tier goes.
func _hoisting() -> void:
	hoist_t = 1.6
	room.set_state("hoisting", true)

func _say(t: String) -> void:
	note.text = t
	note_t = 1.6

func _process(d: float) -> void:
	if s == null:
		return
	if note_t > 0.0:
		note_t -= d
		if note_t <= 0.0:
			note.text = ""
	if hoist_t > 0.0:
		hoist_t -= d
		if hoist_t <= 0.0:
			room.set_state("hoisting", false)
	turn_t -= d
	if turn_t <= 0.0 and not done and not restow:
		turn_t = 1.0
		machine.turn = World.turnaround(ship, voyage, Game.now())
		var w := World.ship_at(ship, Game.now())
		if started and (w.state != "docked" or int(w.voyage) != voyage):
			_say("She's casting off!")
			_finish()
			return
	if not started or paused or done:
		return
	if board.busy():
		# the lift clock waits while a move plays out
		return
	if not s.live():
		_finish()
		return
	acc += minf(d, 0.25)
	var n := int(acc / Hoist.STEP)
	if n > 0:
		acc -= n * Hoist.STEP
		var before := s.steps
		var ev := s.advance(n)
		pending += s.steps - before
		if not ev.is_empty():
			_events(ev)
		if demo and s.live():
			_demo_step()

## Dev: the one-move bot plays, through the same log the screen keeps.
func _demo_step() -> void:
	var t := s.steps * Hoist.STEP
	if t < demo_next or board.busy():
		return
	var mv := HoistBots.choose(s, "one", demo_rng)
	if not mv.is_empty():
		_slide(int(mv.id), int(mv.x))
	demo_next = t + 1.4

func _finish() -> void:
	if done:
		return
	done = true
	_flush()
	board.enabled = false
	room.set_state("working", false)
	var res := Game.submit_shift(shift.id, log, s.steps * Hoist.STEP)
	await get_tree().create_timer(1.6).timeout
	Router.go("report", {"result": res})

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and started and not done and not paused and not demo:
		_pause.call_deferred()

## Paused: the bay is covered so the stack can't be studied off the clock.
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

## Leave the duty unfinished. An unfinished shift doesn't settle, so no
## crates count and nothing is paid.
func _leave() -> void:
	if done:
		return
	done = true
	Game.abandon_shift(shift.id)
	Router.go_home()

## Her family's DECK paintings (ShipInfo.MODELS decks); the Dray's ashore.
func _decks() -> String:
	var id := str(ship)
	return String(ShipInfo.model(id).decks) if World.SHIPS.has(id) else "dray"
