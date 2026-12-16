extends Screen
## The Mining station: the grapple rig, as a timed shift of Hew (Claude's
## Tumble, reframed; docs/mining/README.md). Worked for real aboard a miner
## out on a field: every scoop you cut goes into her hopper, so the robots
## have that much less to cut and she heads home sooner. Anywhere else the
## shift is Working the Face: sample rock from Cinder Cut's face, the same
## puzzle for a nominal wage and the practice (always playable). Time moves
## in the engine's fixed steps; every step, cut and turn goes into the
## action log, which the game service replays to settle pay, skill and the
## scoops.

var ctx := {}
var shift := {}
var s: Hew
var board: HewBoard
var machine: MiningMachine
var room: RoomView
var note: Label
var log := []
var pending := 0
var acc := 0.0
var started := false
var paused := false
var done := false
var note_t := 0.0
var trip_t := 0.0
var voyage := -1
var face := false
var ship := ""
var demo := false
var demo_rng := RandomNumberGenerator.new()
var demo_next := 1.5

const WORK_X := 100

func build() -> void:
	ctx = params.get("context", {"kind": "face", "station": "mining"})
	ctx["station"] = "mining"
	shift = Game.begin_shift(ctx)
	if not shift.ok:
		var v := column(7, 3)
		v.add_child(label(shift.why, Pal.RED))
		var back := PixelButton.new("BACK")
		back.pressed.connect(func(): Router.go_home())
		v.add_child(back)
		return
	s = Hew.create(int(shift.seed), int(shift.grade), int(shift.get("cap", 0)))
	face = bool(shift.get("restow", false))
	ship = str(ctx.get("ship", "")) if not face else ""
	voyage = int(World.ship_at(ship, Game.now()).voyage) if ship != "" else -1
	var vp := get_viewport_rect().size
	machine = MiningMachine.new()
	machine.max_h = int(vp.y) - MachineFlanks.MIN_ROOM
	machine.bind(s)
	var top := int(vp.y) - machine.H

	room = RoomView.new()
	room.position = Vector2.ZERO
	room.size = Vector2(vp.x, top)
	add_child(room)
	_paint_room()

	var flanks := MachineFlanks.new()
	flanks.shade = Pal.MAHOGANY
	flanks.face = Pal.CHESTNUT
	flanks.light = Pal.SIENNA
	flanks.position = Vector2(0, top)
	flanks.size = Vector2(vp.x, vp.y - top)
	add_child(flanks)
	var bar := DutyBar.new()
	bar.setup(ctx, vp.x, Safe.insets(self).top)
	bar.leave.connect(_leave)
	add_child(bar)
	room.caption_top = bar.size.y - Safe.insets(self).top if ctx.get("kind", "") == "aboard" else 0
	# aboard: the walk to the station, and a tap steps NAV · SHIP · DECK
	ShiftPicture.attach(self, room, {} if face else ctx, "mining", params.get("teleport", false))
	machine.position = Vector2(floori((vp.x - MiningMachine.W) / 2.0), top)
	machine.grade = int(shift.grade)
	add_child(machine)
	HelpTap.attach(machine, machine.title, "mining", int(shift.grade))
	machine.face = face
	machine.trip = {} if face else World.mining(ship, voyage, Game.now())
	board = machine.board
	board.cut_requested.connect(_cut)
	board.turn_requested.connect(_turn)
	board.played.connect(_played)
	board.refused.connect(_say)
	machine.turn_pressed.connect(_turn)

	note = Label.new()
	note.position = machine.position + Vector2(machine.BOARD_AT) + Vector2(0, machine.board.side - 13)
	note.size = Vector2(machine.board.side, 12)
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

## The room above. Aboard a miner it's her hold, where the ore comes in; at
## the Face, Cinder Cut's working face (docs/art/cinder).
func _paint_room() -> void:
	var face_art := "res://art/rooms/cinder_face.png"
	if face and ResourceLoader.exists(face_art):
		room.setup_texture(load(face_art), Vector2i(WORK_X, 91), Game.profile().get("look", {}))
	else:
		room.stack = ["res://art/ships/%s/deck_cargo_above.png" % _decks()]
		room.setup_texture(load("res://art/ships/%s/deck_cargo.png" % _decks()), Vector2i(WORK_X, 91), Game.profile().get("look", {}))
	room.action = "work"
	room.set_state("working", true)

func _show_ready() -> void:
	var lines := []
	var head := "AT THE FACE"
	if face:
		lines.append(["No miner out on a field needs you right now. Cinder Cut's face always has sample rock to cut.", Pal.PALE])
		lines.append(["Nominal pay, and the practice counts toward your grade.", Pal.GOLD])
	else:
		var vt := World.voyage_times(ship, voyage)
		head = "OUT AT %s" % World.port_name(vt.from).to_upper()
		lines.append(["Cut ore for her hold. She heads home to %s when it's full." % World.port_name(vt.to), Pal.PALE])
		lines.append(["%d scoops to cut. Every scoop you cut is one less for the robots." % int(machine.trip.get("left", 0)), Pal.GOLD])
		if float(machine.trip.get("mult", 1.0)) > 1.04:
			lines.append(["Her Helm has found richer rock: every scoop you cut counts x%.1f." % float(machine.trip.mult), Pal.PALE])
	lines.append(rested_line(shift.rested))
	var book := HelpBook.briefing_for("mining", int(shift.grade), {"head": head, "lines": lines})
	if book == null:
		started = true
		return
	book.started.connect(func(): started = true)
	add_child(book)

func _flush() -> void:
	if pending > 0:
		log.append(["s", pending])
		pending = 0

func _cut(cell: int) -> void:
	if not started or paused or done or not s.live() or board.busy():
		return
	var ev = s.cut(cell)
	if ev == null:
		board.shake(cell)
		return
	_flush()
	log.append(["c", cell])
	board.on_events(ev)

func _turn(dir: int) -> void:
	if not started or paused or done or not s.live() or board.busy():
		return
	if s.tips <= 0:
		machine.no_turns()
		_say("No turns left on this rock")
		return
	if dir == s.down:
		_say("That side's low already")
		return
	var ev = s.turn(dir)
	if ev == null:
		_say("Nothing would move")
		return
	_flush()
	log.append(["t", dir])
	board.on_events(ev)

## Notes follow the board's beats.
func _played(e: Dictionary) -> void:
	match String(e.t):
		"cut":
			var n := int(e.n)
			if bool(e.earned):
				_say("%d! +1 TURN" % n)
			elif n >= 5:
				_say("%d %s" % [n, HewBoard.NAMES[int(e.ore) % HewBoard.NAMES.size()]])
		"full":
			_say("Hopper full! %d left in the rock" % int(e.left))
		"stuck":
			_say("Nothing left to cut: %d scoops" % int(e.marks))
		"time":
			_say("The grapple let go: %d scoops" % int(e.marks))
		"rock":
			pass
		"done":
			pass

func _say(t: String) -> void:
	if t == "":
		return
	note.text = t
	note_t = 1.6

func _process(d: float) -> void:
	if s == null:
		return
	if note_t > 0.0:
		note_t -= d
		if note_t <= 0.0:
			note.text = ""
	trip_t -= d
	if trip_t <= 0.0 and not done and not face:
		trip_t = 1.0
		machine.trip = World.mining(ship, voyage, Game.now())
		var w := World.ship_at(ship, Game.now())
		if started and (w.state != "docked" or int(w.voyage) != voyage):
			_say("She's heading home!")
			_finish()
			return
	if not started or paused or done:
		return
	if board.busy():
		# the grapple clock waits while a cut plays out
		return
	if not s.live():
		_finish()
		return
	acc += minf(d, 0.25)
	var n := int(acc / Hew.STEP)
	if n > 0:
		acc -= n * Hew.STEP
		var before := s.steps
		var ev := s.advance(n)
		pending += s.steps - before
		if not ev.is_empty():
			board.on_events(ev)
		if demo and s.live():
			_demo_step()

## Dev: the one-move bot plays, through the same log the screen keeps.
func _demo_step() -> void:
	var t := s.steps * Hew.STEP
	if t < demo_next or board.busy():
		return
	var mv := HewBots.choose(s, "keen", demo_rng)
	if mv.has("cut"):
		_cut(int(mv.cut))
	elif mv.has("turn"):
		_turn(int(mv.turn))
	demo_next = t + 1.6

func _finish() -> void:
	if done:
		return
	done = true
	_flush()
	board.enabled = false
	room.set_state("working", false)
	var res := Game.submit_shift(shift.id, log, s.steps * Hew.STEP)
	await get_tree().create_timer(1.6).timeout
	Router.go("report", {"result": res})

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and started and not done and not paused and not demo:
		_pause.call_deferred()

## Paused: the rock is covered so it can't be studied off the clock.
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

## Leave the duty unfinished: nothing settles, nothing is paid.
func _leave() -> void:
	if done:
		return
	done = true
	Game.abandon_shift(shift.id)
	Router.go_home()

func _decks() -> String:
	var id := str(ship)
	return String(ShipInfo.model(id).decks) if World.SHIPS.has(id) else "dray"
