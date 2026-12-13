extends Screen
## The Electrical station: one Shunt panel as a timed shift. Pushes cost
## charge and so does dawdling (the clock takes one every few seconds): duty
## stations move at a working pace (Tim, 13 Dec). The shift's action log goes
## to the game service, which replays it to settle pay and skill.

var ctx := {}
var shift := {}
var s: Shunt
var board: ShuntBoard
var charge_label: Label
var charge_bar: PixelBar
var clock_bar: PixelBar
var lit_label: Label
var hand_view: Control
var overlay: Control
var log := []
var started := false
var paused := false
var think_t := 0.0
var elapsed := 0.0
var done := false

func build() -> void:
	ctx = params.get("context", {"kind": "dockside", "ship": "molly"})
	shift = Game.begin_shift(ctx)
	var v := column(7, 3)
	if not shift.ok:
		v.add_child(label(shift.why, Pal.RED))
		var back := PixelButton.new("BACK")
		back.pressed.connect(func(): Router.go_home())
		v.add_child(back)
		return
	s = Shunt.create(int(shift.seed), int(shift.grade))
	var sh: Dictionary = World.SHIPS[ctx.ship]

	var head := HBoxContainer.new()
	var t := label("ELECTRICAL", Pal.GOLD)
	t.autowrap_mode = TextServer.AUTOWRAP_OFF
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var gr := label("GRADE %d" % shift.grade, Pal.HAZE)
	gr.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.add_child(gr)
	v.add_child(head)
	v.add_child(label(("Dockside on the %s" if ctx.kind == "dockside" else "Aboard the %s") % sh.name, Pal.MIST))

	var meters := GridContainer.new()
	meters.columns = 2
	meters.add_theme_constant_override("h_separation", 4)
	meters.add_theme_constant_override("v_separation", 2)
	charge_label = label("", Pal.CYAN)
	charge_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	charge_label.custom_minimum_size = Vector2(46, 0)
	meters.add_child(charge_label)
	charge_bar = PixelBar.new(Pal.PETROL, Pal.CYAN)
	charge_bar.notch_every = 4
	charge_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meters.add_child(charge_bar)
	var cl := label("CLOCK", Pal.HAZE)
	meters.add_child(cl)
	clock_bar = PixelBar.new(Pal.COPPER, Pal.ORANGE)
	clock_bar.custom_minimum_size = Vector2(0, 3)
	clock_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meters.add_child(clock_bar)
	v.add_child(meters)

	board = ShuntBoard.new()
	board.bind(s)
	board.push_requested.connect(_push)
	board.playback_done.connect(_after_playback)
	v.add_child(board)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 4)
	hand_view = Control.new()
	hand_view.custom_minimum_size = Vector2(ShuntArt.CELL, ShuntArt.CELL)
	hand_view.draw.connect(_draw_hand)
	foot.add_child(hand_view)
	var fv := VBoxContainer.new()
	fv.add_child(label("In hand. Drag a row or column to push it in.", Pal.MIST))
	lit_label = label("", Pal.GOLD)
	fv.add_child(lit_label)
	fv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(fv)
	v.add_child(foot)
	v.add_child(spacer())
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
		board.queue_redraw(), 0.0, ShuntArt.CELL * 0.6, 0.35)
	tw.tween_callback(func():
		board._drag = {}
		if board.push(m, 0.6) != null:
			log.append(["m", m.axis, m.i, m.dir])
			think_t = 0.0
			_refresh())

func _show_ready() -> void:
	overlay = CenterContainer.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var p := PixelPanel.new("RESTORE THE PANEL", true)
	p.custom_minimum_size = Vector2(150, 0)
	for line in ["Drag any row or column to push your module in. The one that falls out is your next.",
			"Four alike touching pop and light the sockets under them. Chains give charge back.",
			"Every push costs charge, and so does standing idle."]:
		p.add_child(label(line, Pal.PALE))
	var r: float = shift.rested
	p.add_child(label("You're %s.%s" % [Fmt.rested_word(r), "" if r >= 0.99 else " Less rested bonus this shift."], Pal.HAZE))
	var go := PixelButton.new("START SHIFT", "primary")
	go.custom_minimum_size = Vector2(0, 15)
	go.pressed.connect(func():
		overlay.queue_free()
		started = true)
	p.add_child(go)
	overlay.add_child(p)
	add_child(overlay)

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
	charge_label.text = "CHARGE %d" % s.pushes
	charge_bar.value = float(s.pushes) / Shunt.CFG.max_pushes
	clock_bar.value = 1.0 - think_t / s.p.think
	lit_label.text = "Lit %d of %d" % [s.p.cells - s.left, s.p.cells]
	hand_view.queue_redraw()

func _draw_hand() -> void:
	hand_view.draw_texture(ShuntArt.socket(true), Vector2.ZERO)
	var h := s.hand if not board.busy else board._in_tile
	if not h.is_empty():
		hand_view.draw_texture(ShuntArt.tile(h.c, h.get("k", ""), h.get("sc", -1)), Vector2(ShuntArt.INSET, ShuntArt.INSET))

func _finish() -> void:
	if done:
		return
	done = true
	var res := Game.submit_shift(shift.id, log, elapsed)
	Router.go("report", {"result": res})

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and started and not done:
		_pause()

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
